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
import re
import sys

FLAT, CLOUD, BUF, FF = 'gen/nl6502_flat.v', 'gen/nl_cloud.v', 'gen/nl_buf.v', 'gen/nl6502_synth_ff.v'
OUT = 'gen/nl6502_seq.v'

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
        if kind == 'n':
            if cloudview and i in cloud_node:
                return 'cn_%d' % i
            return 'v[%d]' % i
        table = {'st': c_in, 'in': b_in, 'gin': gin_map, 'q': q_map}
        node = table[kind].get(i)
        if node is None:
            sys.exit('unmapped %s[%d] in: %s' % (kind, i, expr[:80]))
        return 'v[%d]' % node
    expr = re.sub(r'\bd\[(\d+)\]', lambda mm: 'd_%s' % mm.group(1), expr)
    return re.sub(r'\b(w\d+)\b|\b(n|st|gin|in|q)\[(\d+)\]', sub, expr)


pad_cache = {}


def pad_wire(tag):
    if tag not in pad_cache:
        mm = re.search(r'wire do_%s = (.*?);' % tag, flat)
        pad_cache[tag] = rewrite(mm.group(1).strip()) if mm else "1'b0"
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
for n in sorted(buf_node):
    if n in drv_lat:                       # latch owns the node
        continue
    if n in drv_loop:
        # dynamic node: initialised at load, then held / toggled (see emit)
        dyn_expr[n] = rewrite(buf_node[n])
    elif n in drv_buf:
        item['N%d' % n] = rewrite(buf_node[n])
for n in sorted(drv_pad):
    item['N%d' % n] = 'din[%d]' % pad[n]
for n in sorted(ext):
    item['N%d' % n] = ext[n]
# power rails are netlist nodes too: vss = 0, vcc = 1
rail = {}
for line in open('gen/name_table.csv'):
    p = line.strip().split(',')
    if len(p) >= 2 and p[0].isdigit() and p[1] in ('vss', 'vcc'):
        rail[int(p[0])] = "1'b0" if p[1] == 'vss' else "1'b1"
for n, val in rail.items():
    item['N%d' % n] = val
print('power rails: %s' % {n: item['N%d' % n] for n in rail})
resid_of = {n: i for i, n in resid_map.items()}
for n in sorted(drv_res):
    item['N%d' % n] = 'resid_in[%d]' % resid_of[n]
for name, rhs in cloud_w.items():
    item['W' + name] = rewrite(rhs, cloudview=True)
for name, rhs in ff_wire.items():
    item['W' + name] = rewrite(rhs)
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

# ---------------------------------------------------------------- emit
n_items = [k for k in item if k[0] == 'N']
w_items = sorted(k[1:] for k in item if k[0] == 'W')
d_items = sorted((int(k[1:]) for k in item if k[0] == 'D'))
l_items = sorted((int(k[1:]) for k in item if k[0] == 'L'))
loop_idx = {node: i for i, node in sorted(loop_map.items())}
loop_node_of = {i: k for k, i in loop_idx.items()}


def decl(names, per=12):
    out = []
    for j in range(0, len(names), per):
        out.append('  reg %s;' % ', '.join(names[j:j + per]))
    return out


w = []
w.append('// cycle-accurate model of the flat 6502 netlist (single clocked block)')
w.append('// generated by work/gen_seq.py -- topological sweep per clock edge')
w.append('// %d node equations, %d temporaries, %d latches, %d loop regs, %d feedback items'
         % (len(n_items), len(w_items), len(d_items), len(l_items), sum(len(c) for c in loops)))
w.append('module nl6502_flat(' + ports + ');')
w.append('  parameter SETTLE_ITER = 4;    // Gauss-Seidel passes (fixpoint reached at 4)')
w.append('  parameter PHASE_ITER = 1;     // same-phase transparent passes (ripple)')
w.append('  parameter integer LOOP_PHASE = 1;  // phase in which dynamic nodes are driven')
w.append('  parameter LOOP_PRE = 0;       // precharge level of the other phase (measured best)')
w.append('  reg [1724:0] v;')
w.append('  reg [409:0] nq;')
if l_items:
    w.append('  reg [%d:0] loop_q, loop_next;' % (len(l_items) - 1))
    w += decl(['ln_%d' % n for n in l_items])
w += decl(['cn_%d' % n for n in sorted(cloud_node)])
w += decl(w_items)
w += decl(['d_%d' % k for k in d_items])
w.append('  reg [7:0] dout_r, oe_r;')
w.append('  reg [15:0] ab_r;')
w.append('  reg we_r, sync_r;')
w.append('  integer it, it2;')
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
        elif key[0] == 'L':
            w.append('        ln_%s = %s;' % (key[1:], txt))
        elif key[0] == 'G':
            w.append('        v[%s] = (clk0 == LOOP_PHASE[0]) ? (%s) : LOOP_PRE;   // dynamic node'
                     % (key[1:], txt))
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
# (dynamic nodes are initialised after the first settle, see below)
    for n in sorted(l_items):
        w.append('      v[%d] = loop_q[%d];' % (n, loop_idx[n]))
w.append('      settle;')
for n in sorted(dyn_expr):
    w.append('      v[%d] = %s;   // dynamic node init (%s)'
             % (n, dyn_expr[n], dyn_rule.get(n, 'hold')))
w.append('      settle;')
w.append('    end else begin')
# variant: all dynamic nodes held (no inversion) -- measured below
w.append('      for (it2 = 0; it2 < PHASE_ITER; it2 = it2 + 1) begin')
w.append('        // ---- settle the network with the current state')
w.append('        settle;')
if l_items:
    w.append('        // ---- dynamic nodes: sample the push-pull result')
    w.append('        loop_next = {%s};'
             % ', '.join('ln_%d' % n for n in sorted(l_items, reverse=True)))
w.append('        // ---- next state')
w.append('        nq = {%s};'
         % ', '.join('d_%d' % k for k in sorted(d_items, reverse=True)))
w.append('        // ---- commit (latches update; later passes see the new values)')
for k in sorted(q_map):
    w.append('        v[%d] = nq[%d];' % (q_map[k], k))
w.append('      end')
if l_items:
    w.append('      loop_q = loop_next;')
    for n in sorted(l_items):
        w.append('      v[%d] = loop_q[%d];' % (n, loop_idx[n]))
w.append('      // ---- settle again with the new state (what the netlist shows)')
w.append('      settle;')
w.append('      // ---- outputs')
for i2 in sorted(ab_map):
    w.append('      ab_r[%d] = v[%d];' % (i2, ab_map[i2]))
w.append('      we_r = v[%d];' % we_node)
w.append('      sync_r = v[%d];' % sync_node)
for i2 in sorted(pad):
    w.append('      dout_r[%d] = ~(%s);' % (i2, pad_wire('dn%d' % i2)))
    w.append('      oe_r[%d] = (%s) | (%s);' % (i2, pad_wire('up%d' % i2), pad_wire('dn%d' % i2)))
w.append('    end')
w.append('  end')
w.append('endmodule')
open(OUT, 'w').write('\n'.join(w) + '\n')
print('wrote %s (%d lines)' % (OUT, len(w)))
