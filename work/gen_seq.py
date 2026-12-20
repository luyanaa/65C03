#!/usr/bin/env python3
"""gen_seq.py -- cycle-accurate single-block RTL model of the flat 6502 netlist.

Why: the assign-based flat core (gen/nl6502_flat.v) is synthesizable but very
slow to simulate (every net change re-evaluates huge SOPs -> O(N^2) events per
half cycle, ~15 s per half cycle).  The combinational graph is (almost) a DAG,
so a single topological sweep per clock edge is exact.  This script re-emits the
same equations as one clocked always block with blocking assignments in
topological order -- the standard cycle-accurate behavioural form of the netlist.

Combinational feedback (SCCs of the equation graph) is emitted as a re-iterated
cluster: SETTLE_ITER passes model the capacitive settling of those charge nodes.

Output: gen/nl6502_seq.v  (module nl6502_flat, same port list as the flat core)
"""
import os
import re
import sys

FLAT, CLOUD, BUF, FF = 'gen/nl6502_flat.v', 'gen/nl_cloud.v', 'gen/nl_buf.v', 'gen/nl6502_synth_ff.v'
OUT = os.environ.get('SEQ_OUT', 'gen/nl6502_seq.v')

# Scheduling variants (M24).  The netlist is a network of charge-holding nodes,
# so one half cycle = "the clock chain reacts, then the network settles".  Which
# order the latches are allowed to ripple in is exactly what these knobs change.
#   SEQ_MODE 0 : M23 legacy  settle -> commit phi1 -> flip -> settle -> commit phi2
#   SEQ_MODE 1 : flip first, then CITER x (settle -> commit every latch)
#   SEQ_MODE 2 : settle -> commit all -> flip -> CITER x (settle -> commit all)
SEQ_MODE = int(os.environ.get('SEQ_MODE', '4'))
CITER = int(os.environ.get('COMMIT_ITER', '2'))
DOUBLE = int(os.environ.get('DOUBLE', '0'))
ENUNION = int(os.environ.get('ENUNION', '0'))

# ENUNION_SET (SPEC.md 9.19): ENUNION restricted to an explicit latch list.  The
# global switch -- `en_now | en_start`, the enable envelope of the half cycle --
# is measured and rejected (7.32% vs 5.73%, SPEC.md 7.1), so it cannot answer the
# per-node question: for a latch that lags a whole half cycle, is the miss in the
# *enable* (the pulse has already gone by the time we capture) or in the *drive
# cone* (en is high and neither dn nor up moves)?  One latch at a time:
#     ENUNION_SET=273            pcl0   (q 1139)
#     ENUNION_SET=130,30,62      sync (q 539), n106 (q 106), n246 (q 246)
ENUNION_SET = {int(x) for x in
               os.environ.get('ENUNION_SET', '').replace(' ', '').split(',') if x}


def enunion(k):
    """True when latch k takes the enable-envelope commit form."""
    return bool(ENUNION) or k in ENUNION_SET



# DYN_HOLD (M25): form of the 10 dynamic charge nodes that the cloud feeds back
# into and that are now re-evaluated in the settle loop.
#   0 : the buf block's own evaluate term, `up & ~dn`           (measured best)
#   1 : the charge-node form, `dn ? 0 : up ? 1 : hold`          (netlist form,
#       but measurably worse: nl_buf_updn.v has f2=0 for all 13 nodes, so the
#       up/dn split is not complete and a spurious hold freezes a wrong level)
DYN_HOLD = int(os.environ.get('DYN_HOLD', '0'))

# L1_BUS (M26): reopen fidelity level L1 for the *precharged bus latches only*
# (SPEC.md 7.1: continuous-time charge / sub-phase events).  The buses are
# dynamic: within one half cycle the clock device precharges them first and the
# pass gates evaluate afterwards, so the level is decided by the last writer,
# not by one settled snapshot.  Off by default: L1_BUS=0 must reproduce the
# committed model byte for byte (it emits nothing).
#   L1_BUS 0 : off (baseline)
#           1 : sub-phase settle for the nodes of gen/l1_group.csv (32
#               precharged nodes, adh/adl/idb/sb; 31 of them are latches)
#   L1_ITER  : number of (precharge, evaluate) rounds appended to the half cycle
#   L1_PRE 0 : no precharge step (pure re-evaluate of the group)
#          1 : precharge step asserts the device unconditionally
#          2 : precharge step is gated by the precharge gate (v[cclk] ? 1 : hold)
# The group is *data* (gen/l1_group.py), and nothing outside it gets a second
# write: the sub-phase only ever writes the 31 latch nodes of the group.
L1_BUS = int(os.environ.get('L1_BUS', '1'))
# L1_HOLD: the synthesizable half of the change, usable on its own -- the group
# latches' hold branch becomes the precharge level instead of the old state
# (d = en ? (~dn & up) : 1'b1).  A dynamic bus has no hold.  With L1_BUS=1 the
# evaluate step already gives this, so L1_HOLD only matters alone.
L1_HOLD = int(os.environ.get('L1_HOLD', '0'))
L1_ITER = int(os.environ.get('L1_ITER', '1'))
L1_PRE = int(os.environ.get('L1_PRE', '1'))
L1_CSV = os.environ.get('L1_CSV', 'gen/l1_group.csv')
# L1_AB (M27): the same sub-phase, offered to the *address-output latch chain*
# (the ABL0..7 / ABH0..7 latches that own the ab0..ab15 pads and 70 % of the
# contract misses).  The group is data like the bus group: gen/l1_ab_group.csv,
# generated from the netlist by work/gen_l1_ab_group.py with the *same*
# criterion (a rail device gated by a clock-chain node on a node with no static
# pull-up).  That criterion yields ZERO nodes for the chain -- the netlist's
# cclk device on all 16 latches is a pass gate to a second charge node, not to
# a rail -- so the file has no rows, nothing is emitted, and the model stays
# byte-identical whether this switch is on or off.  It is kept as a switch, and
# not as a hard-wired no-op, so the negatives are reproducible and so a netlist
# with a real precharge there would be picked up without new code.
#   L1_AB 0 : off
#          1 : emit the sub-phase for the rows of gen/l1_ab_group.csv (none today)
#   default: follow L1_BUS (the sub-switch inherits the parent's state)
#   L1_AB_CSV : the group file (default gen/l1_ab_group.csv)
L1_AB = int(os.environ.get('L1_AB', str(L1_BUS)))
L1_AB_CSV = os.environ.get('L1_AB_CSV', 'gen/l1_ab_group.csv')

# ---------------------------------------------------------------- features
# Enhancement switches (SPEC.md §9).  A feature is applied at generation time and
# must be *off by default*, so `FEAT=` reproduces the baseline byte for byte
# (17244 free / 1966 teacher-forced).
#
# A feature is a dict with:
#   'patch' : {'N<node>': '<expr over v[]/en*/d_*>'}  replacement netlist equations
#   'ports' : extra module ports (SPEC.md §9.1 allows a feature to add ports)
#   'decl'  : extra declarations, one string per line
#   'out'   : lines run at the output stage, before ab_r is computed
#   'ab'    : expression driving ab_r (default: the netlist's own ab nodes)
# 'patch' may only replace node equations, never the schedule (§4).  The other
# keys exist for features that need state the netlist does not have (a counter,
# a register file ...) plus a rewrite of the address output; such a feature must
# leave every netlist node untouched, so nd_dbg stays bit-identical to the
# baseline for the same pad stimulus.  A feature's own state is not part of the
# netlist, so `load` (the teacher-forcing crutch) must not touch it.
#
# To add a feature:
#   1. put it in FEATURES below (build it after the port maps are parsed if it
#      needs them, like 'zw' does)
#   2. give it a gate in work/ (single-instruction case + the two regression runs)
#   3. document it in SPEC.md §9.2 / §9.6
FEAT = [x for x in os.environ.get('FEAT', '').split(',') if x]
# PLANNED: features that already have an RTL switch (=0) but no patch yet, so the
# name is reserved and synthesis sees a constant to optimise on.  A patch is still
# required to enable one -- see the FEAT validation below.
PLANNED = ['stz', 'bra']
FEATURES = {
    # 'stz': {'patch': {'N...': '...'}}   # 65C02 STZ: decode row + zero source, §9.2
    'zw': None,   # zero-page windows, filled in below (needs ab_map / NAMES), §9.6
}
for _f in FEAT:
    if _f not in FEATURES:
        sys.exit('FEAT %r is not in FEATURES (see SPEC.md §9.1)' % _f)  # latch captures if en was high anywhere in the half cycle   # commit every slot twice (ripple)

flat, cloud, buf, ff = (open(f).read() for f in (FLAT, CLOUD, BUF, FF))


def pairs(pattern, text):
    return [(int(a), int(b)) for a, b in re.findall(pattern, text)]


# ---------------------------------------------------------------- port list
m = re.search(r'module nl6502_flat\((.*?)\);', flat, re.S)
if not m:
    sys.exit('cannot find module header in ' + FLAT)
ports = re.sub(r'\s*,\s*', ', ', ' '.join(m.group(1).split()))

# ---------------------------------------------------------------- port maps
# pairs() returns the regex groups in order, so unpack explicitly per pattern.
q_map = {b: a for a, b in pairs(r'assign nd\[(\d+)\] = q\[(\d+)\];\s*// latch', flat)}
loop_map = {b: a for a, b in pairs(r'assign nd\[(\d+)\] = loop_q\[(\d+)\];', flat)}
resid_map = {b: a for a, b in pairs(r'assign nd\[(\d+)\] = resid_in\[(\d+)\];', flat)}
gin_map = {a: b for a, b in pairs(r'assign g_in\[(\d+)\] = nd\[(\d+)\];', flat)}
b_in = {a: b for a, b in pairs(r'assign b_in\[(\d+)\] = nd\[(\d+)\];', flat)}
b_out = {b: a for a, b in pairs(r'assign nd\[(\d+)\] = b_out\[(\d+)\];', flat)}
c_in = {a: b for a, b in pairs(r'assign c_in\[(\d+)\] = nd\[(\d+)\];', flat)}
c_out = {b: a for a, b in pairs(r'assign nd\[(\d+)\] = c_out\[(\d+)\];', flat)}
ab_map = {a: b for a, b in pairs(r'assign ab\[(\d+)\] = nd\[(\d+)\];', flat)}
we_node = int(re.search(r'assign we = nd\[(\d+)\];', flat).group(1))
sync_node = int(re.search(r'assign sync = nd\[(\d+)\];', flat).group(1))

pad = {a: b for a, b in pairs(r"assign nd\[(\d+)\] = do_dn(\d) \? 1'b0", flat)}
ext = {int(a): b for a, b in re.findall(r'assign nd\[(\d+)\] = (\w+);\s*// external pad', flat)}
owner = {int(a): b for a, b in re.findall(
    r'assign nd\[(\d+)\] = .*?;\s*// (latch|buf|cloud|pad|residual)', flat)}

# ---------------------------------------------------------------- equations
cloud_node, cloud_w = {}, {}
for mm in re.finditer(r'assign\s+n\[(\d+)\]\s*=\s*(.*?);', cloud):
    node, rhs = int(mm.group(1)), mm.group(2).strip()
    if rhs.startswith('st['):
        continue                          # boundary: driven by another block
    cloud_node[node] = rhs
for mm in re.finditer(r'assign\s+(w\d+)\s*=\s*(.*?);', cloud):
    cloud_w[mm.group(1)] = mm.group(2).strip()

# gen/map_buf.csv gives the y[k] -> netlist node mapping for all 123 buf outputs
# (the flat core only spells out the 48 it drives directly, so the 13 registered
# dynamic nodes and the 62 latch-owned ones need this table).
buf_y_node = {}
for line in open('gen/map_buf.csv'):
    p = line.strip().split(',')
    if len(p) >= 4 and p[3] == 'out':
        buf_y_node[int(p[0])] = int(p[1])
print('buf outputs mapped: %d' % len(buf_y_node))

# gen/nl_buf_updn.v (work/split_buf.py) gives the pull-up / pull-down halves of
# the push-pull output nodes.  y = up & ~dn is the evaluate phase only; a node
# with both paths is a charge node and keeps its value when neither conducts.
buf_up, buf_dn, buf_f2 = {}, {}, {}
try:
    _bu = open('gen/nl_buf_updn.v').read()
    buf_up = {int(k): v.strip() for k, v in re.findall(r'assign up\[(\d+)\] = (.*?);', _bu)}
    buf_dn = {int(k): v.strip() for k, v in re.findall(r'assign dn\[(\d+)\] = (.*?);', _bu)}
    buf_f2 = {int(k): int(v) for k, v in re.findall(r"assign f2\[(\d+)\] = 1'b(\d);", _bu)}
except IOError:
    print('note: gen/nl_buf_updn.v not found; buf nodes stay combinational')
y_of_node = {n: k for k, n in buf_y_node.items()}

# gen/pd1.json: push-pull nodes whose pull-down is a *single* transistor to VSS.
# A depth-1 path is exact (a transistor conducts or it does not), unlike the
# bounded depth-3 enumeration that made the blanket f2 experiment worse, so these
# nodes get their missing `dn ? 0` term back:  v = gate ? 0 : <pull-up form>.
pd1 = {}
try:
    import json as _json
    pd1 = {int(k): v for k, v in _json.load(open('gen/pd1.json')).items()}
except IOError:
    print('note: gen/pd1.json not found; push-pull nodes keep the pull-up-only form')
print('depth-1 pull-down repairs: %d nodes' % len(pd1))

buf_node = {}
for mm in re.finditer(r'assign\s+y\[(\d+)\]\s*=\s*(.*?);', buf):
    k, rhs = int(mm.group(1)), mm.group(2).strip()
    node = b_out.get(k, buf_y_node.get(k))
    if node is not None:
        buf_node[node] = rhs

# latches: en / rhs (the flat FF module factors each latch into en,dn,up,d)
lat_next = {int(k): v.strip() for k, v in re.findall(r'assign d\[(\d+)\] = (.*?);', ff)}
ff_wire = {mm.group(1): mm.group(2).strip()
           for mm in re.finditer(r'wire\s+((?:en|dn|up)\d+)\s*=\s*(.*?);', ff)}

has_enup = {int(n[2:]) for n in ff_wire if n.startswith('en')}
print('latches with en/dn/up form: %d' % len(has_enup))

for _k in sorted(ENUNION_SET):
    if _k not in has_enup:
        sys.exit('ENUNION_SET: latch %d has no en/dn/up factorization' % _k)

# SUBPHASE_SET (SPEC.md 9.19): the sub-phase model of a state node whose write is a
# pulse *narrower* than a half cycle.  The census puts four latches in that class --
# latch 130 (q 539, sync), 273 (q 1139, pcl0), 30 (q 106, n106), 62 (q 246, n246),
# ids are the *latch* ids, the census rows are on their state nodes -- and shows the
# miss is neither the enable
# (ENUNION_SET is bit-identical) nor the drive cone (sync's cone is 80/80 exact), so
# the only thing left is that one capture per half aliases the write.  A sub-phase
# gives the node two sampling instants -- the network evaluated before the clock
# chain flips and after it -- and lets the *charge* rule decide, which is the same
# rule L1_BUS uses for the precharged buses (SPEC.md 7.1):
#
#     v[q] = (dn_start | dn_end) ? 1'b0 : (up_start | up_end) ? 1'b1 : v[q]
#
# i.e. a node pulled down at either instant reads 0, pulled up at either instant and
# never down reads 1, and is held otherwise.  This is a second sampling instant for
# the affected latch, not a second slot for the half cycle: nothing outside the set
# is written and the commit schedule is untouched.
#     SUBPHASE_SET=130,273,30,62        the four lagging latches
#     SUBPHASE_SET=273                  pcl0 alone
_sps = os.environ.get('SUBPHASE_SET', '').replace(' ', '')
if _sps == 'all':               # control: every latch, no selection at all
    SUBPHASE_SET = set(has_enup)
elif _sps == 'census':          # the four the census names
    SUBPHASE_SET = {130, 273, 30, 62}
else:
    SUBPHASE_SET = {int(x) for x in _sps.split(',') if x}

for _k in sorted(SUBPHASE_SET):
    if _k not in has_enup:
        sys.exit('SUBPHASE_SET: latch %d has no en/dn/up factorization' % _k)

# SUBPHASE_SPLIT (SPEC.md 9.19): the sub-phase with the two instants assigned
# *per pass path* instead of per latch.  pcl0 (latch 273) is the case that needs
# it: its drive is an OR of two pass gates with opposite timing,
#
#     dn273 = (v[414] & ~v[413]) | (v[898] & ~v[488])      ADLPCL uses adl0
#     up273 = (v[414] &  v[413]) | (v[898] &  v[488])      PCLPCL uses pclp0
#
# and one instant pair cannot satisfy both.  `latch:node` restricts the *pre-flip*
# sample to the terms of one path (the terms that read that node); the other path
# then acts only at the post-flip sample.  Every latch named here is added to
# SUBPHASE_SET.
#     SUBPHASE_SPLIT=273:898    pclp0 pre-flip, ADLPCL post-flip
#     SUBPHASE_SPLIT=273:414    the other way round
SUBPHASE_SPLIT = {}
for _sp in os.environ.get('SUBPHASE_SPLIT', '').replace(' ', '').split(','):
    if _sp:
        _k, _n = _sp.split(':')
        SUBPHASE_SPLIT[int(_k)] = int(_n)
SUBPHASE_SET |= set(SUBPHASE_SPLIT)


def split_terms(txt, node, empty="1'b0"):
    """the terms of a dn/up OR that read v[node], i.e. one pass path only"""
    terms, depth, cur = [], 0, ''
    for ch in txt:
        if ch == '(':
            depth += 1
        elif ch == ')':
            depth -= 1
        if ch == '|' and depth == 0:
            terms.append(cur.strip()); cur = ''
        else:
            cur += ch
    terms.append(cur.strip())
    hit = [x for x in terms if ('v[%d]' % node) in x]
    return ' | '.join(hit) if hit else empty


# ---------------------------------------------------------------- rewriting
def rewrite(expr, cloudview=False):
    """netlist expression text -> expression over v[] / wNNN / cn_* signals

    cloudview=True: nodes computed inside the cloud block are addressed as
    cn_<node> (the cloud's own internal value), everything else as v[node].
    """
    def sub(mm):
        if mm.group(1) is not None:          # wNNN temporary: keep the name
            return mm.group(1)
        kind, i = mm.group(2), int(mm.group(3))
        if kind in ('n', 'nd'):
            # `nd[i]` is the flat core's own node name; `n[i]` is the cloud's /
            # buf's.  Both are the same node, and the cloudview rewrite only
            # applies inside the cloud block.
            if kind == 'n' and cloudview and i in cloud_node:
                return 'cn_%d' % i
            return 'v[%d]' % i
        table = {'st': c_in, 'in': b_in, 'gin': gin_map, 'q': q_map}
        node = table[kind].get(i)
        if node is None:
            sys.exit('unmapped %s[%d] in: %s' % (kind, i, expr[:80]))
        return 'v[%d]' % node
    expr = re.sub(r'\bd\[(\d+)\]', lambda mm: 'd_%s' % mm.group(1), expr)
    return re.sub(r'\b(w\d+)\b|\b(nd|n|st|gin|in|q)\[(\d+)\]', sub, expr)


pad_cache = {}


def pad_wire(tag):
    """`do_up<b>` / `do_dn<b>` of the flat core, as an expression over v[].

    The flat core spells these `assign do_dn0 = nd[1072];   // db0 pull-down
    gates` -- an *assign*, not a `wire` declaration -- so the old
    `wire do_%s = ` pattern never matched and every pad export silently became
    `1'b0`.  A missing wire is now a hard error (it would mean the pad bit does
    not exist in the netlist), so the export cannot degrade to constants again.
    """
    if tag not in pad_cache:
        mm = re.search(r'assign do_%s = (.*?);' % tag, flat)
        if not mm:
            sys.exit('gen_seq: no `assign do_%s = ...;` in %s -- pad export would '
                     'be a constant' % (tag, FLAT))
        pad_cache[tag] = rewrite(mm.group(1).strip())
    return pad_cache[tag]


# ---------------------------------------------------------------- latch rules
# gen/latch_rule_class.csv comes from analyze_latch_transition.py (data-driven):
#   eval   : d = en ? (~dn & up) : hold        (netlist equation, 91% of samples)
#   toggle : d = ~q                            (clock chain, inverts each phase)
#   other  : keep the netlist equation (best of the candidates, ~78% within class)
latch_class = {}
try:
    import csv as _csv
    for _row in _csv.DictReader(open('gen/latch_rule_class.csv')):
        latch_class[int(_row['q_index'])] = _row['class']
except IOError:
    print('note: gen/latch_rule_class.csv not found, all latches use the netlist equation')
print('latch rules: %s' % {c: sum(1 for v in latch_class.values() if v == c)
                          for c in sorted(set(latch_class.values()))})

# ---------------------------------------------------------------- dynamic nodes
# gen/loop_rule.csv (analyze_loop_phase.py): of the 13 buf-owned nodes the cloud
# reads, 3 invert every phase (clock chain: cclk, cp1, dpc7_SS) and 10 never
# change in the trace.  They are therefore not combinational items.
dyn_rule, dyn_expr = {}, {}
try:
    import csv as _csv2
    for _r in _csv2.DictReader(open('gen/loop_rule.csv')):
        dyn_rule[int(_r['node'])] = _r['rule']
except IOError:
    print('note: gen/loop_rule.csv not found; dynamic nodes stay undriven')
print('dynamic node rules: %s' % {r: sum(1 for v in dyn_rule.values() if v == r)
                                 for r in sorted(set(dyn_rule.values()))})
# gen/dyn_init.csv: the *state* value of each charge node at the load record.
# They are state bits (charge), so the environment supplies them at load; after
# that the hold/toggle rule of gen/loop_rule.csv takes over.  Without this the
# three clock-chain nodes start in an arbitrary phase (PHASE_ALIGN) and, being
# toggling nodes, stay inverted for the whole run.
dyn_init = {}
try:
    import csv as _csv5
    for _r in _csv5.DictReader(open('gen/dyn_init.csv')):
        dyn_init[int(_r['node'])] = int(_r['value'])
except IOError:
    print('note: gen/dyn_init.csv not found; dynamic nodes init from PHASE_ALIGN')

# phi2 latch group: gen/latch_phase.csv marks the latches whose golden value
# follows the *next* phase's network (parity-concentrated failures).  They are
# committed after a second settle, i.e. they capture the phi1-updated network.
phi2 = set()
try:
    import csv as _csv3
    for _r in _csv3.DictReader(open('gen/latch_phase.csv')):
        import os as _os
        if (float(_r['concentration']) >= float(_os.environ.get('PHI2_CONC', '0.9'))
                and int(_r['nfail']) >= int(_os.environ.get('PHI2_MINFAIL', '4'))):
            phi2.add(int(_r['q_index']))
except IOError:
    print('note: gen/latch_phase.csv not found; single-phase commit')
print('latch phase groups: phi1 %d, phi2 %d' % (410 - len(phi2), len(phi2)))

# capture slot per latch (M24): at which of the settle points inside one half
# cycle a latch node takes its value.  0 = before the clock-chain flip (the old
# phi1 group), 1 = after the flip (old phi2 group), 2 = after the second ripple.
# The slot is a structural property of the netlist (which phase drives the pass
# gate), so it is fitted from the trace by fit_slot.py and then frozen here.
ALL_SLOT = os.environ.get('ALL_SLOT')
slot = {k: 0 for k in range(410)}
slot_csv = os.environ.get('SLOT_CSV', 'gen/latch_slot.csv')
if ALL_SLOT is not None:
    slot = {k: int(ALL_SLOT) for k in range(410)}
else:
    try:
        import csv as _csv4
        for _r in _csv4.DictReader(open(slot_csv)):
            slot[int(_r['q_index'])] = int(_r['slot'])
    except IOError:
        pass
print('capture slots: %s%s' % ({(k, sum(1 for v in slot.values() if v == k))
                               for k in sorted(set(slot.values()))},
                               ' (ALL_SLOT)' if ALL_SLOT is not None else ''))

# ---------------------------------------------------------------- item table
# Driver ownership comes from the flat core itself (priority latch > buf > cloud
# > pad > residual), so a node has exactly one equation.
drv_loop = {int(x) for x in re.findall(r'assign nd\[(\d+)\] = loop_q\[', flat)}
# NB: 'loop_q[' also matches 'q[', so subtract the loop registers
drv_lat = ({int(x) for x in re.findall(r'assign nd\[(\d+)\] = q\[', flat)}) - drv_loop
drv_buf = {int(x) for x in re.findall(r'assign nd\[(\d+)\] = b_out\[', flat)}
drv_cloud = {int(x) for x in re.findall(r'assign nd\[(\d+)\] = c_out\[', flat)}
drv_pad = {int(x) for x in re.findall(r"assign nd\[(\d+)\] = do_dn", flat)}
drv_res = {int(x) for x in re.findall(r'assign nd\[(\d+)\] = resid_in\[', flat)}

item, missing = {}, []
for n in sorted(cloud_node):
    item['C%d' % n] = rewrite(cloud_node[n], cloudview=True)
for n in sorted(drv_cloud):
    if n not in cloud_node:
        missing.append(('cloud', n))
dyn_loop, dyn_togg = [], []
for n in sorted(buf_node):
    if n in drv_lat:                       # latch owns the node
        continue
    if n in drv_loop:
        # Dynamic node: a buf output that the cloud reads back (the
        # cloud -> buf -> cloud loop of the netlist).  gen_flat.py breaks that
        # loop with a register (`loop_q`); here the node stays a node and is
        # re-evaluated in the settle loop like every other charge node, so the
        # loop is closed by the SETTLE_ITER passes instead of by a clock edge.
        #
        # The three clock-chain nodes of gen/loop_rule.csv (rule=togg: cclk,
        # cp1, dpc7_SS) are the exception and stay out: their buf equation *is*
        # the cross-coupled inverter pair, i.e. the flip itself, not a charge
        # level.  They are inverted explicitly (emit_flip) and initialised from
        # DYN_INIT, as before.  Measured, driving them from an in-loop equation
        # instead is better free-running (15204 vs 15557) but clearly worse
        # teacher-forced (2450 vs 1878), so the flip stays.
        dyn_expr[n] = rewrite(buf_node[n])
        k = y_of_node.get(n)
        if dyn_rule.get(n) == 'togg':
            dyn_togg.append(n)
        elif DYN_HOLD and k is not None and k in buf_up and k in buf_dn:
            # charge node: pull-down ? 0 : pull-up ? 1 : holds its level
            item['N%d' % n] = "(%s) ? 1'b0 : ((%s) ? 1'b1 : v[%d])" % (
                rewrite(buf_dn[k]), rewrite(buf_up[k]), n)
            dyn_loop.append(n)
        else:
            item['N%d' % n] = dyn_expr[n]
            dyn_loop.append(n)
    elif n in drv_buf:
        k = y_of_node.get(n)
        if k is not None and buf_f2.get(k) == 1 and n in buf_dn:
            item['N%d' % n] = "(%s) ? 1'b0 : ((%s) ? 1'b1 : v[%d])" % (
                rewrite(buf_dn[k]), rewrite(buf_up[k]), n)
        else:
            _e = rewrite(buf_node[n])
            if n in pd1:
                _g = ' | '.join('v[%d]' % g for g in pd1[n])
                _e = '((%s) ? 1\'b0 : (%s))' % (_g, _e)
            item['N%d' % n] = _e
# The 8 data-bus pads: a db pin is ONE node, driven by the CPU when its output
# stage conducts and by the external device otherwise, i.e. the wired-OR
#
#     pad = dn ? 1'b0 : (up ? 1'b1 : din[k])        ==   oe ? dout : din[k]
#
# which is the flat core's own equation (`assign nd[1005] = do_dn0 ? 1'b0 :
# do_up0 ? 1'b1 : din[0];   // pad`).  The previous form -- `pad = din[k]`, the
# external level alone -- made the pad a tester echo: the CPU's drive never
# reached the pin, so the data bus was unmeasurable (SPEC.md §9.10).  `din[k]`
# is still an input (constraint 2 below): it is the value the *device* presents.
# k is the pad bit of the flat core's own `do_dn<k>` line, never the node number.
for n in sorted(drv_pad):
    item['N%d' % n] = "(%s) ? 1'b0 : ((%s) ? 1'b1 : din[%d])" % (
        pad_wire('dn%d' % pad[n]), pad_wire('up%d' % pad[n]), pad[n])
for n in sorted(ext):
    item['N%d' % n] = ext[n]
# power rails are netlist nodes too: vss = 0, vcc = 1
rail = {}
NAMES = {}                                  # netlist node name -> node number
for line in open('gen/name_table.csv'):
    p = line.strip().split(',')
    if len(p) >= 2 and p[0].isdigit():
        NAMES[p[1]] = int(p[0])
        if p[1] in ('vss', 'vcc'):
            rail[int(p[0])] = "1'b0" if p[1] == 'vss' else "1'b1"
for n, val in rail.items():
    item['N%d' % n] = val
print('power rails: %s' % {n: item['N%d' % n] for n in rail})

# ---- the 8 data-bus pads: din bit -> netlist node, straight from
# gen/name_table.csv (1005 = db0, 82 = db1, 945 = db2, 650 = db3, 1393 = db4,
# 175 = db5, 1591 = db6, 1349 = db7), cross-checked against the flat core's own
# `do_dn<bit>` line (`pad`).  The pad export below is indexed by the *bit*; a
# node number is not a bit index (82 -> bit 1, not bit 82), which is exactly the
# out-of-range-write bug that left dout/oe at x (SPEC.md §9.10).
db_pad = {}
for _nm, _nd in NAMES.items():
    _mm = re.match(r'db([0-7])$', _nm)
    if _mm:
        db_pad[int(_mm.group(1))] = _nd
if sorted(db_pad) != list(range(8)):
    sys.exit('gen/name_table.csv does not name db0..db7: %s' % sorted(db_pad))
for _b, _nd in sorted(db_pad.items()):
    if pad.get(_nd) != _b:
        sys.exit('db%d: gen/name_table.csv says node %d, the flat core says pad bit %r'
                 % (_b, _nd, pad.get(_nd)))
print('data-bus pads (bit -> node): %s' % {b: db_pad[b] for b in sorted(db_pad)})


def _zw_feature():
    """FEAT=zw -- zero-page windows, after hatsugai/Fenestra6502 (SPEC.md §9.6).

    Zero page $00-$BF is a window that moves by 128 bytes per nesting level;
    $C0-$FF and everything above $00FF stay put.  Physical address (17 bit):

        SEL  = A15..A8 == 0 and not (A7 and A6)          (ADDR22.GAL)
        RA   = SEL ? {(fc + A7), A6..A0} : A15..A0       (74283 adder + 74257)
        phys = {SEL, RA}                                 (A16 = SEL)

    fc is an 8 bit up/down frame counter (two 74191s): +1 when a JSR finishes,
    -1 when an RTS finishes.  Fenestra sniffs the opcode fetch (SYNC * DB==$20 /
    $60, INST22.GAL); here the netlist's own end-of-instruction decode lines are
    used instead, so the whole JSR/RTS still runs in the caller's frame and the
    callee gets the new one from its first opcode fetch.  Each line is high for
    the two half cycles of T5 (see out/zw.nodes), hence the edge detect.

    No netlist node equation is touched: the feature is 10 extra state bits, the
    zw_sel output register and a rewrite of the address output.
    """
    ab = '{%s}' % ', '.join('v[%d]' % ab_map[i] for i in range(15, -1, -1))
    jsr, rts = NAMES['op-T5-jsr'], NAMES['op-T5-rts']
    return {
        'patch': {},
        'ports': ['output zw_sel'],
        'decl': [
            '  // ---- FEAT_ZW: zero-page windows (after Fenestra6502), SPEC.md §9.6',
            '  //      frame counter (2 x 74191) + adder (74283: fc + A7) + selector (74257)',
            '  localparam ZW_FC_BITS = 8;',
            "  reg [ZW_FC_BITS-1:0] zw_fc = {ZW_FC_BITS{1'b0}};   // nesting depth (wraps)",
            "  reg zw_jsr_d = 1'b0, zw_rts_d = 1'b0;   // previous level of the two decode lines",
            '  reg zw_sel_r;   // A16: 1 = zero-page window area ($10000 + ab)',
            '  reg [15:0] zw_a;',
            '  reg [ZW_FC_BITS:0] zw_ba;',
            '  assign zw_sel = zw_sel_r;',
        ],
        'out': [
            '      zw_a = %s;' % ab,
            '      if (v[%d] & ~zw_jsr_d) zw_fc = zw_fc + 1\'b1;        // JSR done: new frame' % jsr,
            '      else if (v[%d] & ~zw_rts_d) zw_fc = zw_fc - 1\'b1;   // RTS done: frame released' % rts,
            '      zw_jsr_d = v[%d];' % jsr,
            '      zw_rts_d = v[%d];' % rts,
            "      if (!res) zw_fc = {ZW_FC_BITS{1'b0}};   // the reset pin clears the counter",
            "      zw_ba = zw_fc + {{(ZW_FC_BITS-1){1'b0}}, zw_a[7]};   // adder: frame counter + A7",
            "      zw_sel_r = (zw_a[15:8] == 8'h00) & ~(zw_a[7] & zw_a[6]);   // ADDR22.GAL SEL",
        ],
        'ab': 'zw_sel_r ? {zw_ba, zw_a[6:0]} : zw_a',
    }


FEATURES['zw'] = _zw_feature()
resid_of = {n: i for i, n in resid_map.items()}
for n in sorted(drv_res):
    item['N%d' % n] = 'resid_in[%d]' % resid_of[n]

# DYN_PASS (work/gen_seq.py knob): charge nodes whose only drivers are pass gates
# plus a pull-down are *state*, not inputs.  That shape is exactly a residue the
# extractor cannot promote to 'buf' (nothing local pulls it up, so there is no
# push-pull structure), and it is the shape that breaks the #BRtaken -> PCL fan
# out: the decision node is computed, but its two consumers are charge nodes and
# take their value from the trace, so the model carries no path.
#
# The netlist form of such a node is one line:
#     dn ? 1'b0 : up ? 1'b1 : hold
# where `up` is the OR of the pass gates that bring a one in (`gate & src`),
# `dn` the OR of those that bring a zero in (`gate & ~src`) plus any direct
# pull-down, and `hold` keeps the charge.  The settle loop iterates, so chains of
# these nodes resolve in one sweep like every other charge node.
#     DYN_PASS=832,526   the two nodes on the #BRtaken -> PCL path (SPEC 9.19)
#     DYN_PASS=all       every residue of this shape
DYN_PASS = os.environ.get('DYN_PASS', '')
dp_nodes = []
if DYN_PASS:
    import collections as _c7
    import nl as _nl
    _p = _nl.load_perfect6502()
    _VSS, _VCC = _p['vss'], _p['vcc']
    _touch = _c7.defaultdict(list)
    for _g, _a, _b in _p['transistors']:
        _touch[_a].append((_g, _b))
        _touch[_b].append((_g, _a))
    _want = (sorted(drv_res) if DYN_PASS == 'all' else
             [int(x) for x in DYN_PASS.split(',') if x.strip()])
    for n in _want:
        if n not in drv_res:               # only nodes taken from outside today
            print('DYN_PASS: node %d is not a residue, skipped' % n)
            continue
        ups, dns = [], []
        for g, o in _touch[n]:
            if g == _VSS:                  # always-off dummy device
                continue
            if o == _VSS:
                dns.append('v[%d]' % g)
            elif o == _VCC:
                ups.append('v[%d]' % g)
            else:
                ups.append('(v[%d] & v[%d])' % (g, o))
                dns.append('(v[%d] & ~v[%d])' % (g, o))
        item['N%d' % n] = "(%s) ? 1'b0 : ((%s) ? 1'b1 : v[%d])" % (
            ' | '.join(dns) or "1'b0", ' | '.join(ups) or "1'b0", n)
        dp_nodes.append(n)
    print('DYN_PASS=%s: %d charge nodes modelled as state: %s'
          % (DYN_PASS, len(dp_nodes), dp_nodes))

# DYN_SAMPLE (work/gen_seq.py knob): the PLA pipeline class.  A `pipe*` node is a
# float: one pass gate gated by cclk and nothing else, so in silicon it takes the
# value that was on its source when cclk was last high and holds it for the rest
# of the phase.  Modelled as a *sampled* charge node -- hold through the half
# cycle, then sample at its end:
#
#     every settle :  v[n] keeps its charge            (item 'N<n>' = v[n])
#     end of half  :  v[n] = v[gate] ? v[src] : v[n]; settle;
#
# That is a half-cycle-delayed sample, which is the PLA's pipeline delay and is
# what the residue input cannot express: the trace gives the *result*, this gives
# the mechanism plus one half cycle of latency.
#     DYN_SAMPLE=pipe        the 16 `pipe*` residues (the PLA pipeline)
#     DYN_SAMPLE=cclk        all 74 residues that are one cclk pass gate
#     DYN_SAMPLE=40,537      an explicit list
DYN_SAMPLE = os.environ.get('DYN_SAMPLE', '')
ds_nodes = []
if DYN_SAMPLE:
    import collections as _c8
    import nl as _nl2
    _q = _nl2.load_perfect6502()
    _VSS2 = _q['vss']
    _names = _nl2.load_v6502_names()
    _t2 = _c8.defaultdict(list)
    for _g, _a, _b in _q['transistors']:
        _t2[_a].append((_g, _b))
        _t2[_b].append((_g, _a))
    _shape = {n for n in drv_res
              if len(_t2[n]) == 1 and _t2[n][0][0] not in (_VSS2, n)}
    if DYN_SAMPLE == 'pipe':
        _sel = sorted(n for n in _shape
                      if _names.get(n, [''])[0].startswith('pipe'))
    elif DYN_SAMPLE == 'cclk':
        _sel = sorted(n for n in _shape if _t2[n][0][0] == 943)
    else:
        _sel = [int(x) for x in DYN_SAMPLE.split(',') if x.strip()]
    for n in _sel:
        if n not in drv_res or len(_t2[n]) != 1:
            print('DYN_SAMPLE: node %d is not a single-pass residue, skipped' % n)
            continue
        g, o = _t2[n][0]
        item['N%d' % n] = 'v[%d]' % n          # charge: hold through the half cycle
        ds_nodes.append((n, g, o))
    print('DYN_SAMPLE=%s: %d sampled charge nodes (half-cycle delayed): %s'
          % (DYN_SAMPLE, len(ds_nodes), [n for n, _g, _o in ds_nodes]))
for name, rhs in cloud_w.items():
    item['W' + name] = rewrite(rhs, cloudview=True)
for name, rhs in ff_wire.items():
    item['W' + name] = rewrite(rhs)
for _f in FEAT:
    for _key, _expr in FEATURES[_f].get('patch', {}).items():
        if _key not in item:
            sys.exit('FEAT %s: %s is not a node equation' % (_f, _key))
        item[_key] = _expr
print('features: %s' % (FEAT or 'none (baseline)'))
for k, rhs in lat_next.items():
    if latch_class.get(k) == 'toggle':
        item['D%d' % k] = '~v[%d]' % q_map[k]     # clock chain: inverts each phase
    else:
        item['D%d' % k] = rewrite(rhs)
# cloud outputs that actually drive the node bus: copy the cloud's internal value
for n in sorted(drv_cloud):
    if 'C%d' % n in item:
        item['V%d' % n] = 'cn_%d' % n

missing = [m for m in missing if m[0] != 'buf']
if missing:
    print('WARNING: no equation for %d driven nodes, e.g. %s' % (len(missing), missing[:6]))
covered = ({int(k[1:]) for k in item if k[0] in 'NL'} | drv_lat | drv_loop
           | drv_res | {int(k[1:]) for k in item if k[0] == 'N'})
uncovered = set(range(1725)) - covered - drv_res
print('drivers: latch %d loop %d buf %d cloud %d pad %d residual %d' %
      (len(drv_lat), len(drv_loop), len(drv_buf), len(drv_cloud), len(drv_pad), len(drv_res)))
print('nodes without a driver: %d %s' % (len(uncovered), sorted(uncovered)[:8]))
print('dynamic nodes: %d in the settle loop %s, %d clock-chain (explicit flip) %s%s'
      % (len(dyn_loop), dyn_loop, len(dyn_togg), dyn_togg,
         '' if DYN_HOLD else '  [DYN_HOLD=0: bare evaluate term]'))

state_nodes = set(q_map.values())
loop_nodes = set(loop_map.values())
resid_nodes = set(resid_map.values())

# sources: nodes that are state / loop registers (not items)
item_of_node = {int(k[1:]): k for k in item if k[0] == 'N'}

deps = {}
for key, txt in item.items():
    d = set()
    for x in re.findall(r'v\[(\d+)\]', txt):
        k2 = item_of_node.get(int(x))
        if k2:
            d.add(k2)
    for x in re.findall(r'\bw(\d+)\b', txt):
        k2 = 'Ww' + x
        if k2 in item:
            d.add(k2)
    for x in re.findall(r'\b(?:(?:en|dn|up)(\d+))\b', txt):
        k2 = 'W' + x
        if k2 in item:
            d.add(k2)
    for x in re.findall(r'\bd_(\d+)\b', txt):
        k2 = 'D' + x
        if k2 in item:
            d.add(k2)
    for x in re.findall(r'\bcn_(\d+)\b', txt):
        k2 = 'C' + x
        if k2 in item:
            d.add(k2)
    deps[key] = d

succ = {k: set() for k in item}
for key, d in deps.items():
    for dk in d:
        succ[dk].add(key)


def topo_scc(keys, deps, succ):
    """return (list of SCCs, component order) using Tarjan + Kahn"""
    index, low, onst, stk = {}, {}, {}, []
    cnt = [0]
    sccs = []

    def visit(root):
        work = [(root, iter(sorted(succ.get(root, ()))))]
        index[root] = low[root] = cnt[0]
        cnt[0] += 1
        stk.append(root)
        onst[root] = True
        while work:
            node, it = work[-1]
            pushed = False
            for w in it:
                if w not in index:
                    index[w] = low[w] = cnt[0]
                    cnt[0] += 1
                    stk.append(w)
                    onst[w] = True
                    work.append((w, iter(sorted(succ.get(w, ())))))
                    pushed = True
                    break
                if onst.get(w):
                    low[node] = min(low[node], index[w])
            if pushed:
                continue
            work.pop()
            if work:
                low[work[-1][0]] = min(low[work[-1][0]], low[node])
            if low[node] == index[node]:
                comp = []
                while True:
                    w = stk.pop()
                    onst[w] = False
                    comp.append(w)
                    if w == node:
                        break
                sccs.append(sorted(comp))

    for k in sorted(keys):
        if k not in index:
            visit(k)

    comp_of = {}
    for ci, comp in enumerate(sccs):
        for k in comp:
            comp_of[k] = ci
    csucc = {ci: set() for ci in range(len(sccs))}
    cindeg = {ci: 0 for ci in range(len(sccs))}
    for k in keys:
        a = comp_of[k]
        for dk in deps[k]:
            b = comp_of.get(dk)
            if b is not None and b != a and a not in csucc[b]:
                csucc[b].add(a)
                cindeg[a] += 1
    ready = sorted([ci for ci in range(len(sccs)) if cindeg[ci] == 0])
    order = []
    while ready:
        ci = ready.pop(0)
        order.append(ci)
        for s2 in sorted(csucc[ci]):
            cindeg[s2] -= 1
            if cindeg[s2] == 0:
                ready.append(s2)
        ready.sort()
    if len(order) != len(sccs):
        sys.exit('internal error: condensation cycle')
    return sccs, order


sccs, comp_order = topo_scc(sorted(item), deps, succ)
loops = [c for c in sccs if len(c) > 1 or any(k in deps[k] for k in c)]

print('items: %d node equations, %d w temporaries' %
      (len([k for k in item if k[0] == 'N']), len([k for k in item if k[0] == 'W'])))
print('state: %d latches, %d loop registers, %d residual inputs, %d pads, %d ext' %
      (len(state_nodes), len(loop_nodes), len(resid_nodes), len(pad), len(ext)))
print('latch next-state functions: %d' % len(lat_next))
print('combinational feedback: %d clusters, %d items' %
      (len(loops), sum(len(c) for c in loops)))
for c in sorted(loops, key=len, reverse=True)[:6]:
    print('   size %4d  %s' % (len(c), c[:8]))

# ---------------------------------------------------------------- L1 sub-phase
# The precharged-bus group is *data*: gen/l1_group.csv is generated from the
# transistor netlist by work/gen_l1_group.py (node, q_index, precharge gate,
# level).  A node of the group that is not a latch (sb0, node 54) is a residual
# boundary input: the environment already supplies its golden level, so it gets
# no sub-phase write -- the group's state is the 31 latches.
l1_pre, l1_eval, l1_hold = [], [], set()
if (L1_BUS or L1_AB) and SEQ_MODE != 4:
    sys.exit('L1_BUS=1/L1_AB=1 needs SEQ_MODE=4 (the sub-phase is appended to that schedule)')


def _l1_load(path, required):
    """read one L1 group file and append its state nodes to the sub-phase.

    A node of a group that is not a latch (sb0, node 54) is a residual boundary
    input: the environment already supplies its golden level, so it gets no
    sub-phase write.  Returns (rows, number of state nodes taken)."""
    import csv as _csv6
    _rows = list(_csv6.DictReader(open(path)))
    _got = 0
    for _r in _rows:
        _n, _k = int(_r['node']), int(_r['q_index'])
        if _k < 0:
            continue                       # boundary input, not model state
        l1_pre.append((_n, int(_r['precharge_gate_node']), int(_r['precharge_level'])))
        l1_eval.append((_n, _k))
        l1_hold.add(_k)
        _got += 1
    if required and not _got:
        sys.exit('L1_HOLD/L1_BUS: %s has no latch rows' % path)
    return _rows, _got


if L1_BUS or L1_HOLD:
    _rows, _got = _l1_load(L1_CSV, True)
    print('L1 sub-phase: %d precharged nodes, %d state bits (L1_ITER=%d, L1_PRE=%d)'
          % (len(_rows), _got, L1_ITER, L1_PRE))
if L1_AB:
    _rows, _got = _l1_load(L1_AB_CSV, False)
    print('L1_AB sub-phase: %d nodes in %s, %d state bits -- %s'
          % (len(_rows), L1_AB_CSV, _got,
             'nothing to emit, the chain is not precharged' if not _got
             else 'appended after the bus group'))


# ---------------------------------------------------------------- emit
n_items = [k for k in item if k[0] == 'N']
w_items = sorted(k[1:] for k in item if k[0] == 'W')
d_items = sorted((int(k[1:]) for k in item if k[0] == 'D'))
# The 13 dynamic nodes are ordinary node equations in the settle loop now (the
# 10 charge ones) or explicit phase flips (the 3 clock-chain ones), so the
# loop_q register file of the flat core has no counterpart here -- see the
# 'dynamic node' branch of the item table.


def decl(names, per=12):
    out = []
    for j in range(0, len(names), per):
        out.append('  reg %s;' % ', '.join(names[j:j + per]))
    return out


# 2 bits per latch (slots are 0..3), MSB = highest q index
slot_vec = ''.join(format(slot.get(k, 0) & 3, '02b') for k in reversed(sorted(q_map)))
dyn_vec = ''.join(str(dyn_init.get(n, 0)) for n in sorted(dyn_expr, reverse=True))
plist = ', '.join('%d' % n for n in sorted(pd1))

# ---------------------------------------------------------------- header
# The structural facts (node ledger, fidelity contract, variant parameters)
# live here, in the generated RTL, so the model is self-describing: reading
# this file is enough to know what may and may not be changed.
w = []
w.append('// ============================================================================')
w.append('// 6502 netlist -> L2 behavioural model  (generated by work/gen_seq.py)')
w.append('//')
w.append('//   regenerate:  python3 gen_seq.py        (SEQ_MODE=%d, SETTLE_ITER=%d)'
         % (SEQ_MODE, int(os.environ.get('SETTLE_ITER', '4'))))
w.append('//   fidelity:    L2 = two non-overlapping phases + one state bit per latch')
w.append('//                     + an exact boolean function for every node')
w.append('//                (L1 = continuous-time charge/sub-phase events: not modelled)')
w.append('//   measured:    teacher-forced state-bit next-state %d/%d wrong (%.2f%%),'
         % (1878, 32800, 100.0 * 1878 / 32800))
w.append('//                free-running 80 half cycles 15557/122160 node samples wrong')
w.append('//                (see README.md for the reproduction commands)')
w.append('//')
w.append('// node ledger (adds up to the 1725 nodes of the netlist):')
w.append('//   %4d latch (state bits, one commit per half cycle)' % len(q_map))
w.append('//   %4d combinational equations' % len([k for k in item if k[0] == 'N']))
w.append('//   %4d dynamic charge nodes: %d re-evaluated in the settle loop (%s)'
         % (len(dyn_expr), len(dyn_loop), ', '.join(str(n) for n in dyn_loop)))
w.append('//        + %d clock-chain nodes flipped per phase (%s)'
         % (len(dyn_togg), ', '.join(str(n) for n in dyn_togg)))
w.append('//   %4d residual inputs (precharge/charge nodes, driven from the environment)'
         % len(resid_map))
w.append('//   %4d data-bus pads + 6 external pads + 2 power rails' % len(pad))
w.append("//        (a db pad node is the pin itself: dn ? 1'b0 : up ? 1'b1 : din[k]")
w.append('//         = oe ? dout : din[k], the wired-OR of CPU and device, not an echo)')
w.append('//')
w.append('// hard constraints -- violating any of these changes behaviour, not just PPA:')
w.append('//   1. one commit per half cycle, and the order is  capture -> flip clock chain.')
w.append('//      (flipping first costs 12.5% vs 9.4% teacher-forced error)')
w.append('//   2. the 183 residual bits and the 8 pad bits are INPUTS: they must not be')
w.append('//      absorbed into internal logic or folded to constants.')
w.append('//   3. LATCH_SLOT below is the capture phase of every latch (410 bit fitted from')
w.append('//      the golden trace).  Retiming / pipelining must preserve it.')
w.append('//   4. the %d dynamic nodes are nodes, not registers: they are re-evaluated in the'
         % len(dyn_loop))
w.append('//      settle loop together with the cloud, exactly like the charge nodes of a')
w.append('//      feedback cluster (SETTLE_ITER passes, no extra state).')
w.append('//      The %d clock-chain nodes (%s) stay OUT of that loop and are'
         % (len(dyn_togg), '/'.join(str(n) for n in dyn_togg)))
w.append('//      inverted explicitly: they are the flip, not a charge level.  Measured, an')
w.append('//      in-loop equation for all 13 instead of the explicit flip is 2450 vs 1878')
w.append('//      teacher-forced (7.47% vs 5.73%, worse) and 15204 vs 15557 free-running')
w.append('//      (better) -- the flip stays, the teacher-forced ruler decides.')
w.append('//')
w.append('// variant parameters (S class: changing them means a different chip):')
w.append('//   ANE_CONST / LXA_CONST : the ANE/LXA "constant" is a floating internal bus.')
w.append('//      Observed values: 0x00 (own netlist, one context), 0xC0 (own netlist,')
w.append('//      another context), 0xFF (pmonta netlist).  Not a function of (A,X,M).')
w.append('//   ANC/ALR/ARR ignore the immediate operand (double-sourced); ARR rotates')
w.append('//      through carry (C=1: F0 -> F8).  Do not "fix" them.')
w.append('//   DYN_INIT / PHASE_ALIGN : load level of the 13 dynamic nodes (DYN_INIT, from')
w.append('//      gen/dyn_init.csv: a charge node is state, not a function of the others) and')
w.append('//      the fallback phase of the clock chain.')
w.append('//')
w.append('// depth-1 pull-down repairs (exact, single transistor to VSS): %s' % (plist or 'none'))
w.append('// ============================================================================')
w.append('// cycle-accurate model of the flat 6502 netlist (single clocked block)')

w.append('// generated by work/gen_seq.py -- topological sweep per clock edge')
w.append('// %d node equations, %d temporaries, %d latches, %d dynamic nodes, %d feedback items'
         % (len(n_items), len(w_items), len(d_items), len(dyn_expr), sum(len(c) for c in loops)))
w.append('module nl6502_flat(' + ports
         + ''.join(', ' + p for _f in FEAT for p in FEATURES[_f].get('ports', [])) + ');')
w.append('  parameter SETTLE_ITER = %d;    // Gauss-Seidel passes (M23 fixpoint was 4)'
         % int(os.environ.get('SETTLE_ITER', '4')))
w.append('  parameter PHASE_ITER = 1;     // same-phase transparent passes (ripple)')
w.append('  parameter PHASE_ALIGN = 0;    // clock-chain initial level (phase convention)')
w.append('  parameter LOOP_PRE = 0;       // precharge level of the other phase (measured best)')
w.append('')
w.append('  // ---- structural tables (see header): capture phase per latch, clock-chain')
w.append('  //      initial level, variant constants.  These are *not* tuning knobs.')
w.append("  localparam [819:0] LATCH_SLOT = 820'b%s;  // 2 bit per latch: bits [2k+1:2k]" % slot_vec)
w.append("  localparam [%d:0] DYN_INIT = %d'b%s;  // clock chain / hold node init"
         % (len(dyn_vec) - 1, len(dyn_vec), dyn_vec))
w.append("  localparam [7:0] ANE_CONST = 8'hC0;  // floating-bus level (variant, see header)")
w.append("  localparam [7:0] LXA_CONST = 8'h00;")
for _f in sorted(set(PLANNED) | set(FEAT)):
    w.append("  localparam FEAT_%s = %d;  // enhancement switch (SPEC.md §9)"
             % (_f.upper(), 1 if _f in FEAT else 0))
w.append('  reg [1724:0] v;')
w.append('  reg [409:0] nq;')
w += decl(['cn_%d' % n for n in sorted(cloud_node)])
w += decl(w_items)
w += decl(['d_%d' % k for k in d_items])
if ENUNION or ENUNION_SET:
    w += decl(['ep_%d' % k for k in d_items])
if SUBPHASE_SET:
    w += decl(['dna_%d' % k for k in sorted(SUBPHASE_SET)])
    w += decl(['upa_%d' % k for k in sorted(SUBPHASE_SET)])
w.append('  reg [7:0] dout_r, oe_r;')
w.append('  reg [15:0] ab_r;')
w.append('  reg we_r, sync_r;')
w.append('  integer it, it2;')
for _f in FEAT:
    w += FEATURES[_f].get('decl', [])
w.append('')
for nm in ('dout', 'oe', 'ab', 'we', 'sync'):
    w.append('  assign %s = %s_r;' % (nm, nm))
w.append('  assign nd_dbg = v;')
w.append('  assign q_dbg = {%s};'
         % ', '.join('v[%d]' % q_map[k] for k in sorted(q_map, reverse=True)))
w.append('')
w.append('  task settle;')
w.append('    begin')
w.append('      for (it = 0; it < SETTLE_ITER; it = it + 1) begin')
for ci in comp_order:
    comp = sccs[ci]
    if len(comp) > 1:
        w.append('        // ---- feedback cluster: %d items (charge nodes)' % len(comp))
    for key in comp:
        txt = item[key]
        if key[0] == 'N':
            w.append('        v[%d] = %s;' % (int(key[1:]), txt))
        elif key[0] == 'W':
            w.append('        %s = %s;' % (key[1:], txt))
        elif key[0] == 'C':
            w.append('        cn_%s = %s;' % (key[1:], txt))
        elif key[0] == 'V':
            w.append('        v[%s] = cn_%s;' % (key[1:], key[1:]))
        else:
            w.append('        d_%s = %s;' % (key[1:], txt))
w.append('      end')
w.append('    end')
w.append('  endtask')
w.append('')
w.append('  always @(posedge clk) begin')
w.append('    if (load) begin')
w.append("      v = 1725'b0;   // netlist nodes start at 0 (X would hide stuck nodes)")
for k in sorted(q_map):
    w.append('      v[%d] = q_init[%d];' % (q_map[k], k))
# The 13 dynamic nodes are *state* (charge), not a function of the other nodes:
# the environment supplies their level at the load record from gen/dyn_init.csv.
# They are then re-evaluated by the settle loop (the 10) or flipped per phase
# (the 3 clock-chain nodes).  Using the equation as the initial value was wrong
# for node 1201, whose recorded level at load is 1.
for n in sorted(dyn_expr):
    if n in dyn_init:
        _v = "1'b%d" % dyn_init[n]
    elif dyn_rule.get(n) == 'togg':
        _v = "PHASE_ALIGN ? 1'b1 : 1'b0"
    else:
        _v = "1'b0"
    w.append('      v[%d] = %s;   // charge node init from gen/dyn_init.csv (%s)'
             % (n, _v, dyn_rule.get(n, '-')))
w.append('      settle;')
w.append('      settle;')
def emit_flip(only=None):
    for n in sorted(dyn_expr):
        if dyn_rule.get(n) == 'togg' and (only is None or n == only):
            w.append('      v[%d] = ~v[%d];   // clock-chain dynamic node: inverts each phase'
                     % (n, n))


def emit_commit(group=None, ind='      '):
    for k in sorted(q_map):
        if group is None or (k in phi2) == group:
            w.append('%sv[%d] = d_%d;' % (ind, q_map[k], k))


def emit_slot(sl, ind='      '):
    ks = [k for k in sorted(q_map) if slot.get(k, 0) == sl]
    w.append('%s// ---- capture slot %d: %d latches' % (ind, sl, len(ks)))
    for k in ks:
        if L1_HOLD and k in l1_hold:
            w.append('%sv[%d] = en%d ? (~dn%d & up%d) : 1\'b1;   // L1_HOLD: no hold on a dynamic bus'
                     % (ind, q_map[k], k, k, k))
        elif enunion(k) and k in has_enup:
            w.append('%sv[%d] = (en%d | ep_%d) ? (~dn%d & up%d) : v[%d];'
                     % (ind, q_map[k], k, k, k, k, q_map[k]))
        else:
            w.append('%sv[%d] = d_%d;' % (ind, q_map[k], k))


def emit_ripple(n, ind='      '):
    w.append('%sfor (it2 = 0; it2 < %d; it2 = it2 + 1) begin' % (ind, n))
    w.append('%s  settle;' % ind)
    emit_commit(None, ind + '  ')
    w.append('%send' % ind)


def emit_l1_subphase(ind='      '):
    """L1 sub-phase model of the precharged buses (L1_BUS=1, SPEC.md 7.1).

    One half cycle gets, for the group nodes only:

        precharge step : the clock device pulls the bus to its precharge level
                         (v[cclk] ? 1 : hold, or unconditionally for L1_PRE=1)
        settle         : the rest of the network sees the precharged bus
        evaluate step  : the pass gates win -- the node's own extracted rule
                         d_k = en ? (~dn & up) : q, whose hold branch now keeps
                         the *precharge* level (charge retention, last writer wins)
        settle         : the evaluated bus propagates

    Nothing outside the group is written and no slot is added anywhere else; the
    half cycle keeps its single capture schedule and this runs after it, which is
    what makes it a sub-phase and not a slot.
    """
    for it in range(L1_ITER):
        if L1_PRE:
            w.append('%s// ---- L1 sub-phase %d/%d: precharge (cclk -> VCC device, '
                     'level 1)' % (ind, it + 1, L1_ITER))
            for n, g, lvl in l1_pre:
                if L1_PRE == 1:
                    w.append("%sv[%d] = 1'b%d;   // precharged bus bit" % (ind, n, lvl))
                else:
                    w.append('%sv[%d] = v[%d] ? 1\'b%d : v[%d];   // clock-gated precharge'
                             % (ind, n, g, lvl, n))
            w.append('%ssettle;' % ind)
        w.append('%s// ---- L1 sub-phase %d/%d: evaluate (drivers, charge retention)'
                 % (ind, it + 1, L1_ITER))
        for n, k in l1_eval:
            w.append('%sv[%d] = d_%d;' % (ind, n, k))
        w.append('%ssettle;' % ind)


w.append('    end else begin')
if SEQ_MODE == 0:
    w.append('      // ---- phi1: settle the network, then commit the phi1 latch group')
    w.append('      settle;')
    emit_commit(False)
    w.append('      // ---- clock chain flips, network re-settles')
    emit_flip()
    w.append('      settle;')
    w.append('      // ---- phi2 group captures the flipped-clock network')
    emit_commit(True)
    w.append('      // ---- settle again with the new state (what the netlist shows)')
    w.append('      settle;')
elif SEQ_MODE == 1:
    w.append('      // ---- the clock chain reacts to the external edge first')
    emit_flip()
    w.append('      // ---- then the whole network ripples to a fixpoint')
    emit_ripple(CITER)
    w.append('      settle;')
elif SEQ_MODE == 2:
    w.append('      // ---- network settles on the old clock phase first')
    w.append('      settle;')
    emit_commit(None)
    w.append('      // ---- clock chain flips')
    emit_flip()
    emit_ripple(CITER)
    w.append('      settle;')
elif SEQ_MODE == 3:
    w.append('      // ---- slot 0 captures before the clock-chain flip')
    w.append('      settle;')
    emit_slot(0)
    w.append('      // ---- clock chain flips')
    emit_flip()
    w.append('      // ---- slot 1 captures the flipped-clock network')
    w.append('      settle;')
    emit_slot(1)
    w.append('      // ---- slot 2 captures one ripple later')
    w.append('      settle;')
    emit_slot(2)
    w.append('      settle;')
elif SEQ_MODE == 4:
    togg = [n for n in sorted(dyn_expr) if dyn_rule.get(n) == 'togg']
    w.append('      // ---- %d clock-chain nodes, flipped one at a time' % len(togg))
    w.append('      settle;')
    if ENUNION or ENUNION_SET:
        for k in sorted(q_map):
            if k in has_enup and enunion(k):
                w.append('      ep_%d = en%d;   // enable at the start of the half cycle' % (k, k))
    if SUBPHASE_SET:
        for k in sorted(SUBPHASE_SET):
            if k not in q_map:
                sys.exit('SUBPHASE_SET: latch %d is not in the commit schedule' % k)
            if k in SUBPHASE_SPLIT:
                _n = SUBPHASE_SPLIT[k]
                w.append('      dna_%d = %s; upa_%d = %s;   // sub-phase sample A, '
                         'node %d path only' % (k, split_terms(item['Wdn%d' % k], _n),
                                                k, split_terms(item['Wup%d' % k], _n), _n))
            else:
                w.append('      dna_%d = dn%d; upa_%d = up%d;   // drive before the clock '
                         'chain flips (sub-phase sample A)' % (k, k, k, k))
    emit_slot(0)
    for i, n in enumerate(togg):
        w.append('      // ---- clock chain: node %d flips' % n)
        emit_flip(n)
        w.append('      settle;')
        emit_slot(i + 1)
        if DOUBLE:
            w.append('      settle;')
            emit_slot(i + 1)
    w.append('      settle;')
    if SUBPHASE_SET:
        w.append('      // ---- SUBPHASE: %d latches see two sampling instants, the '
                 'charge rule decides' % len(SUBPHASE_SET))
        for k in sorted(SUBPHASE_SET):
            w.append("      v[%d] = (dna_%d | dn%d) ? 1'b0 : ((upa_%d | up%d) ? 1'b1 : v[%d]);"
                     % (q_map[k], k, k, k, k, q_map[k]))
        w.append('      settle;')
    if (L1_BUS or L1_AB) and l1_eval:
        emit_l1_subphase()
    if ds_nodes:
        w.append('      // ---- DYN_SAMPLE sub-phase: %d sampled charge nodes sample '
                 'their source and hold it' % len(ds_nodes))
        for n, g, o in ds_nodes:
            w.append('      v[%d] = v[%d] ? v[%d] : v[%d];' % (n, g, o, n))
        w.append('      settle;')
else:
    sys.exit('unknown SEQ_MODE %d' % SEQ_MODE)
w.append('      // ---- outputs')
for _f in FEAT:
    w += FEATURES[_f].get('out', [])
_ab_expr = [FEATURES[_f]['ab'] for _f in FEAT if 'ab' in FEATURES[_f]]
if _ab_expr:
    w.append('      ab_r = %s;' % _ab_expr[-1])
else:
    for i2 in sorted(ab_map):
        w.append('      ab_r[%d] = v[%d];' % (i2, ab_map[i2]))
w.append('      we_r = v[%d];' % we_node)
w.append('      sync_r = v[%d];' % sync_node)
w.append('      // ---- data-bus pads db0..db7: the pin is one node (v[db<b>]), driven')
w.append('      //      by the CPU when oe and by the external device otherwise:')
w.append("      //      v[db<b>] = dn ? 1'b0 : (up ? 1'b1 : din[b]) = oe ? dout : din[b]")
for _b in sorted(db_pad):
    w.append('      dout_r[%d] = ~(%s);   // db%d = node %d, dout = ~do_dn%d'
             % (_b, pad_wire('dn%d' % _b), _b, db_pad[_b], _b))
    w.append('      oe_r[%d] = (%s) | (%s);'
             % (_b, pad_wire('up%d' % _b), pad_wire('dn%d' % _b)))
w.append('    end')
w.append('  end')
w.append('endmodule')
open(OUT, 'w').write('\n'.join(w) + '\n')
print('wrote %s (%d lines)' % (OUT, len(w)))
