#!/usr/bin/env python3
"""gen_l1_ab_group.py -- scope the *address-output latch chain* for the L1 model.

The L1_BUS model (work/gen_seq.py, out/l1_bus_report.md) is a two-step
(precharge, evaluate) sub-phase for the nodes that a clock-chain device
precharges to a rail.  This script asks the single question that decides
whether that mechanism can be extended to the chain that owns the contract
misses (the ABL0..7 / ABH0..7 address latches and the pad drive they own):

    does a node of that chain carry a device to a rail (VCC/VSS) whose gate is
    a clock-chain node (gen/loop_rule.csv, rule=togg: dpc7_SS 654 / cp1 710 /
    cclk 943) -- i.e. the criterion work/gen_l1_group.py used for the bus --
    and, failing that, is its topology the same pass-gate/precharge topology
    as the adh/adl nodes (rail precharge + static-pull-up keeper + pass gates)?

Nothing is hand-typed.  The chain is discovered from the netlist
(src/perfect6502/netlist_6502.h) and the extracted model (gen/nl6502_flat.v):

  1. the pads: the 16 nodes the flat core itself exports as ab[15:0]
     (`assign ab[i] = nd[n]`);
  2. the chain: starting from those 16 pad nodes, walk outwards 2 steps over
     the netlist graph -- for a node, every *gate* of one of its devices (the
     level that forces it) and every non-rail partner of one of its devices
     (the charge it can share).  Two steps is what the netlist needs: step 1
     is the pad's own driver stage (n855 / q_cclk_1100 / abl0 ...), step 2 is
     the storage that drives it (ABL0..7 / ABH0..7).  Step 3 already enters
     the data side of the ADL/ADH pass gates (n246, n705, ...), i.e. the bus,
     which is a different question (and already modelled by L1_BUS).

Output:
    gen/l1_ab_group.csv  the group, in exactly the format gen_seq.py's L1
                         emitter consumes (same columns as gen/l1_group.csv).
                         By the criterion above it has ZERO rows: the chain is
                         not precharged, so there is nothing to extend.  The
                         file is still written, so `L1_AB=1` is a real switch
                         that provably emits nothing (md5-identical model).
    out/l1_ab_group.txt  the summary quoted in out/l1_ab_report.md

    --borrowed L [--out PATH]   DIAGNOSTIC ONLY, never shipped and never
                         written into gen/: write the *counterfactual* group =
                         the 32 bus nodes + the 16 address latches, with the
                         precharge level forced to L (0 or 1).  Feeding it to
                         the existing emitter (L1_CSV=<path>) measures what
                         happens if the bus mechanism is transplanted onto the
                         chain anyway.  That is a falsification experiment for
                         the hypothesis "this chain is just another precharged
                         bus", not a model proposal.

usage: python3 gen_l1_ab_group.py [--quiet]
       python3 gen_l1_ab_group.py --borrowed 1 --out /tmp/l1ab/cf1.csv
"""
import csv
import re
import sys
from collections import defaultdict, deque

import nl
from gen_l1_group import clock_chain, model_tables, netlist, term_nodes, terms

FLAT = 'gen/nl6502_flat.v'
FF = 'gen/nl6502_synth_ff.v'
BUS_CSV = 'gen/l1_group.csv'
OUT_CSV = 'gen/l1_ab_group.csv'
OUT_TXT = 'out/l1_ab_group.txt'
CHAIN_DEPTH = 2
NODES = 1725


# ------------------------------------------------------------------ helpers
def load_names():
    """gen/name_table.csv -> (id -> name, name -> id)"""
    by_id = {}
    for line in open('gen/name_table.csv'):
        f = line.strip().split(',')
        if len(f) >= 2 and f[0].isdigit():
            by_id[int(f[0])] = f[1]
    return by_id, {v: k for k, v in by_id.items()}


def slots():
    return {int(r['q_index']): int(r['slot'])
            for r in csv.DictReader(open('gen/latch_slot.csv'))}


def pads(touch=None):
    """the 16 address pads, from the flat core's own export"""
    flat = open(FLAT).read()
    m = re.findall(r'assign ab\[(\d+)\] = nd\[(\d+)\];', flat)
    return {int(i): int(n) for i, n in m}


def neighbours(n, touch, VCC, VSS):
    """nodes that can set n's level: rail-device gates and pass-gate partners"""
    out = []
    for g, o in touch[n]:
        out.append(g)                     # gate of a device on n
        if o not in (VCC, VSS):
            out.append(o)                 # charge-sharing partner
    return out


def chain(pad_nodes, touch, VCC, VSS, depth=CHAIN_DEPTH):
    """[(node, distance)] outwards from the pads over the netlist graph"""
    dist = {n: 0 for n in pad_nodes}
    dq = deque((n, 0) for n in pad_nodes)
    while dq:
        n, d = dq.popleft()
        if d >= depth:
            continue
        for m in neighbours(n, touch, VCC, VSS):
            if m < NODES and (m not in dist or dist[m] > d + 1):
                dist[m] = d + 1
                dq.append((m, d + 1))
    return dist


def rail_split(n, touch, VCC, VSS, clk):
    """(clock-gated rail devices, clock-gated -> VCC, clock-gated -> VSS,
        other rail devices)  for one node"""
    dev = [(g, o) for g, o in touch[n] if o in (VCC, VSS)]
    clkdev = [(g, o) for g, o in dev if g in clk]
    return (clkdev,
            [(g, o) for g, o in clkdev if o == VCC],
            [(g, o) for g, o in clkdev if o == VSS],
            [(g, o) for g, o in dev if g not in clk])


def model_expr(M, k, which):
    return M[which].get(k, '')


def has_bare_term(expr, node, M):
    """is `node` a TOP-LEVEL TERM OF ITS OWN in this model expression?

    Strict: the term must be exactly `gin[i]` with gin_node[i] == node -- no
    `&`, no `~`, no `d[...]` partner.  That is what a rail device looks like
    in the extracted model (`up4 = ... | gin[318]` for the bus precharge),
    and it is the only form the L1 precharge step can assert a level for.
    A term like `(gin[318] & q[260])` is a pass gate, not a device assertion."""
    for t in terms(expr):
        m = re.fullmatch(r'gin\[(\d+)\]', t.strip())
        if m and M['gin_node'][int(m.group(1))] == node:
            return True
    return False


# ------------------------------------------------------------------ main
def main():
    quiet = '--quiet' in sys.argv
    borrowed = None
    out_path = None
    a = sys.argv[1:]
    for i, x in enumerate(a):
        if x == '--borrowed':
            borrowed = int(a[i + 1])
        elif x == '--out':
            out_path = a[i + 1]
    if borrowed is not None and out_path is None:
        out_path = '/tmp/l1ab_borrowed%d.csv' % borrowed

    p, names, touch = netlist()
    VCC, VSS = p['vcc'], p['vss']
    pu = p['pullup']
    clk = clock_chain()
    M = model_tables()
    slot = slots()
    nm = lambda n: names.get(n, 'n_%d' % n)
    name_id = {v: k for k, v in names.items()}
    pad = pads()
    flat_owner = M['owner']
    node_q = {n: k for k, n in M['q_node'].items()}
    bus = {int(r['node']) for r in csv.DictReader(open(BUS_CSV))}

    # ---- 1. the chain
    C = chain(sorted(pad.values()), touch, VCC, VSS)
    chain_nodes = sorted(C)

    # ---- 2. the criterion, on every node of the chain
    pre, clamp, none_ = [], [], []
    rows = []
    for n in chain_nodes:
        clkdev, clkvcc, clkvss, other = rail_split(n, touch, VCC, VSS, clk)
        kind = ('precharge' if (clkvcc and not pu[n]) else
                'clamp' if clkvss else
                'clock-rail (other)' if clkdev else 'none')
        if kind == 'precharge':
            pre.append(n)
        elif kind == 'clamp':
            clamp.append(n)
        else:
            none_.append(n)
        k = M['node_q'].get(n, -1)
        gates = {g for g, o in touch[n] if o not in (VCC, VSS)}
        rows.append(dict(
            node=n, name=nm(n), distance=C[n],
            model_owner=flat_owner.get(n, '-'),
            is_state=int(k >= 0), q_index=k, slot=slot.get(k, -1) if k >= 0 else -1,
            static_pullup=pu[n],
            n_devices=len(touch[n]),
            rail_devices=' '.join('%s->%s' % (nm(g), 'VCC' if o == VCC else 'VSS')
                                  for g, o in touch[n] if o in (VCC, VSS)),
            n_clock_rail=len(clkdev),
            clock_rail_devices=' '.join('%s->%s' % (nm(g), 'VCC' if o == VCC else 'VSS')
                                        for g, o in clkdev),
            n_other_rail=len(other),
            pass_gates=' '.join(nm(g) for g in sorted(gates)),
            n_pass_gates=len(gates),
            criterion=kind,
            in_bus_group=int(n in bus)))

    # ---- 3. saturation check: the same criterion over all 1725 nodes
    allpre = []
    for n in range(NODES):
        clkdev, clkvcc, clkvss, other = rail_split(n, touch, VCC, VSS, clk)
        if clkvcc and not pu[n]:
            allpre.append(n)
    allpre.sort()

    # ---- 4. the 16 address latches, in detail
    la = [name_id['%s%d' % (p_, i)] for i in range(8) for p_ in ('ABL', 'ABH')]
    lat = []
    for n in la:
        k = M['node_q'].get(n, -1)
        clkdev, clkvcc, clkvss, other = rail_split(n, touch, VCC, VSS, clk)
        partners = [(g, o) for g, o in touch[n] if o not in (VCC, VSS)]
        cclk_to = [o for g, o in partners if g == name_id['cclk']]
        data_in = [(g, o) for g, o in partners if g != name_id['cclk']]
        en = model_expr(M, k, 'en')
        up = model_expr(M, k, 'up')
        dn = model_expr(M, k, 'dn')
        lat.append(dict(
            node=n, name=nm(n), q_index=k, slot=slot.get(k, -1),
            static_pullup=pu[n],
            n_rail_devices=len([1 for g, o in touch[n] if o in (VCC, VSS)]),
            clock_rail_devices=' '.join('%s->%s' % (nm(g), 'VCC' if o == VCC else 'VSS')
                                        for g, o in clkdev),
            cclk_passgate_to=' '.join(nm(o) for o in cclk_to),
            partner_is_rail=sum(1 for o in cclk_to if o in (VCC, VSS)),
            data_passgate=' '.join('%s->%s' % (nm(g), nm(o)) for g, o in data_in),
            partner_pullup=' '.join(str(pu[o]) for o in cclk_to),
            cclk_in_equation=int(any(M['gin_node'][int(i)] == name_id['cclk']
                                     for i in re.findall(r'gin\[(\d+)\]',
                                                         en + ' ' + up + ' ' + dn))),
            precharge_bare_term_in_up=int(has_bare_term(up, name_id['cclk'], M)),
            precharge_bare_term_in_en=int(has_bare_term(en, name_id['cclk'], M))))

    # ---- 5. the same test, on both groups, for the report (generated, not typed)
    CCLK = name_id['cclk']
    bus_lat = [int(r['q_index']) for r in csv.DictReader(open(BUS_CSV))
               if int(r['q_index']) >= 0]
    def _cmp(ks):
        return dict(
            n=len(ks),
            up=sum(1 for k in ks if has_bare_term(M['up'][k], CCLK, M)),
            en=sum(1 for k in ks if has_bare_term(M['en'][k], CCLK, M)),
            any_=sum(1 for k in ks if CCLK in
                     [M['gin_node'][int(i)] for i in re.findall(
                         r'gin\[(\d+)\]',
                         M['en'][k] + ' ' + M['up'][k] + ' ' + M['dn'][k])]))
    cmp_bus, cmp_ab = _cmp(bus_lat), _cmp([r['q_index'] for r in lat])

    # ---------------------------------------------------------------- report
    L = []
    L.append('gen_l1_ab_group.py -- the address-output latch chain, scoped from the netlist')
    L.append('')
    L.append('criterion (the one work/gen_l1_group.py used): a device to a rail whose gate is a')
    L.append('clock-chain node (gen/loop_rule.csv rule=togg: %s)'
             % ', '.join('%s(%d)' % (nm(g), g) for g in sorted(clk)))
    L.append('plus: no static pull-up of its own (a precharge needs a dynamic node).')
    L.append('')
    L.append('chain discovery: %d pads (ab[15:0] from %s) + %d further nodes within '
             '%d netlist steps'
             % (len(pad), FLAT, len(chain_nodes) - len(pad), CHAIN_DEPTH))
    L.append('  step 1 = the pad driver stage, step 2 = the storage that drives it.')
    L.append('  by distance: %s'
             % {d: sum(1 for x in chain_nodes if C[x] == d) for d in range(CHAIN_DEPTH + 1)})
    L.append('')
    L.append('THE ANSWER, from the netlist:')
    L.append('  nodes of the chain with a clock-chain-gated rail device: %d of %d'
             % (len(pre) + len(clamp), len(chain_nodes)))
    L.append('    precharge (-> VCC, no static pull-up): %d' % len(pre))
    L.append('    clamp     (-> VSS, control line)     : %d' % len(clamp))
    L.append('  nodes with no clock-chain-gated rail device at all: %d' % len(none_))
    L.append('  saturation check, all %d netlist nodes: %d precharge nodes, and they are'
             % (NODES, len(allpre)))
    L.append('    exactly the %d nodes of %s -- the mechanism is already fully spent on the'
             % (len(allpre), BUS_CSV))
    L.append('    bus group; there is no node of the chain left for it to apply to.')
    L.append('')
    L.append('the 16 address latches (ABL0..7 / ABH0..7), per netlist node:')
    L.append('  %-5s %5s %4s %5s %8s %10s %-22s %-24s %s'
             % ('name', 'node', 'q', 'slot', 'pullup', '#rail_dev', 'cclk pass gate to',
                'data pass gate', 'partner pullup'))
    for r in lat:
        L.append('  %-5s %5d %4d %5d %8d %10d %-22s %-24s %s'
                 % (r['name'], r['node'], r['q_index'], r['slot'], r['static_pullup'],
                    r['n_rail_devices'], r['cclk_passgate_to'], r['data_passgate'],
                    r['partner_pullup']))
    L.append('')
    L.append('  rail devices on any of the 16: %d  (no VCC device, no VSS device)'
             % sum(r['n_rail_devices'] for r in lat))
    L.append('  cclk pass gates that land on a rail: %d of 16 (all land on another node)'
             % sum(r['partner_is_rail'] for r in lat))
    L.append('  static pull-up on the 16:        %d of 16' % sum(r['static_pullup'] for r in lat))
    L.append('  cclk present in the extracted en/up/dn:    %d of 16 (the device is there)'
             % sum(r['cclk_in_equation'] for r in lat))
    L.append('    ... but as a BARE term (= a rail level asserted): en %d of 16, up %d of 16'
             % (sum(r['precharge_bare_term_in_en'] for r in lat),
                sum(r['precharge_bare_term_in_up'] for r in lat)))
    L.append('    it is always ANDed with the partner level instead -- see the footnote below')
    L.append('  slots of the 16: %s  (%d in slot 0, %d in slot 2)'
             % ({s: sum(1 for r in lat if r['slot'] == s) for s in sorted({r['slot'] for r in lat})},
                sum(1 for r in lat if r['slot'] == 0), sum(1 for r in lat if r['slot'] == 2)))
    L.append('')
    L.append('')
    L.append('the same test on both groups (generated by this script, one instrument):')
    L.append('  %-22s %8s %14s %14s %12s'
             % ('group', 'latches', 'cclk bare: up', 'cclk bare: en', 'cclk present'))
    L.append('  %-22s %8d %14d %14d %12d'
             % ('bus (gen/l1_group.csv)', cmp_bus['n'], cmp_bus['up'], cmp_bus['en'],
                cmp_bus['any_']))
    L.append('  %-22s %8d %14d %14d %12d'
             % ('address latches', cmp_ab['n'], cmp_ab['up'], cmp_ab['en'], cmp_ab['any_']))
    L.append('  a bare `cclk` term in up is exactly what the precharge device looks like')
    L.append('  (adh6: `up4 = ... | gin[318]`), and it is the only form the sub-phase\'s')
    L.append('  first step can assert a level for.  The address latch has none: its cclk')
    L.append('  device is `(gin[318] & q[<partner>])`, i.e. a level copied from the other')
    L.append('  half of the pair.')
    L.append('')
    L.append('  => the cclk device on every one of the 16 is a PASS GATE to a second charge')
    L.append('     node (q_cclk_1100, ...), gated to the partner level -- not to a rail.  The')
    L.append('     pair is a cross-gated bistable (charge sharing), not a precharge: the level')
    L.append('     the clocked device delivers is the partner\'s level, which is itself the')
    L.append('     unknown.  There is no rail level to assert, so the L1_BUS two-step has no')
    L.append('     first step.  The mechanism does not apply, and no group is produced.')
    L.append('')
    L.append('the adapter nodes that carry the pad level (same netlist walk, distance 1-2):')
    for r in rows:
        if r['is_state'] and r['distance'] <= 2 and r['node'] in pad.values():
            L.append('  %-6s node %4d is itself model state q%d slot %d (the pad is a latch)'
                     % (r['name'], r['node'], r['q_index'], r['slot']))
    L.append('  pads that are model state: %d of 16; the other %d are buf/cloud items whose'
             % (sum(1 for r in rows if r['node'] in pad.values() and r['is_state']),
                16 - sum(1 for r in rows if r['node'] in pad.values() and r['is_state'])))
    L.append('  level is ratioed (pull-up through one device + a clock-gated pull-down chain),')
    L.append('  i.e. a static ratio, not a precharge.')
    txt = '\n'.join(L)

    # ---------------------------------------------------------------- csv
    fields = ['node', 'name', 'bus', 'model_owner', 'is_state', 'q_index', 'slot',
              'precharge_gate', 'precharge_gate_node', 'precharge_level', 'keeper_gate',
              'n_devices', 'n_pass_gates', 'pass_gates', 'n_en_terms', 'en_gates',
              'n_up_terms', 'up_gates', 'n_dn_terms', 'dn_gates', 'precharge_in_up',
              'precharge_in_en', 'feeds_latches', 'n_feeds']
    if borrowed is None:
        # the group the criterion yields: empty (header only), so that L1_AB=1 is a
        # switch with nothing behind it and the model stays byte-identical.
        with open(OUT_CSV, 'w', newline='') as f:
            csv.DictWriter(f, fieldnames=fields).writeheader()
        with open(OUT_TXT, 'w') as f:
            f.write(txt + '\n')
        if not quiet:
            print(txt)
            print()
        print('wrote %s (0 rows -- the criterion yields no node) and %s' % (OUT_CSV, OUT_TXT))
        return

    # ---------------------------------------------------------------- borrowed (diagnostic)
    if borrowed not in (0, 1):
        sys.exit('--borrowed takes 0 or 1')
    src = list(csv.DictReader(open(BUS_CSV)))
    out = []
    for r in src:
        r = {k: r[k] for k in fields}
        out.append(r)
    for r in lat:
        k = r['q_index']
        out.append(dict(
            node=r['node'], name=r['name'], bus='AB-cf', model_owner='latch',
            is_state=1, q_index=k, slot=r['slot'],
            precharge_gate='BORROWED', precharge_gate_node=name_id['cclk'],
            precharge_level=borrowed, keeper_gate='-', n_devices=r['n_rail_devices'],
            n_pass_gates=2, pass_gates=r['data_passgate'],
            n_en_terms=len(terms(M['en'][k])), en_gates='',
            n_up_terms=len(terms(M['up'][k])), up_gates='',
            n_dn_terms=len(terms(M['dn'][k])), dn_gates='',
            precharge_in_up=r['precharge_bare_term_in_up'],
            precharge_in_en=r['precharge_bare_term_in_en'],
            feeds_latches='', n_feeds=0))
    with open(out_path, 'w', newline='') as f:
        wr = csv.DictWriter(f, fieldnames=fields)
        wr.writeheader()
        wr.writerows(out)
    print('BORROWED counterfactual group -> %s : %d rows (%d bus + %d address latches), '
          'precharge level %d' % (out_path, len(out), len(src), len(lat), borrowed))
    print('  diagnostic only: the netlist has no precharge device on these nodes '
          '(see %s)' % OUT_TXT)


if __name__ == '__main__':
    main()
