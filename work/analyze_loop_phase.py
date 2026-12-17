#!/usr/bin/env python3
"""analyze_loop_phase.py -- per-node phase / precharge level for the 13 dynamic nodes.

For every dynamic node n (buf-owned, read by the cloud) we have its push-pull
expression from nl_buf.v.  Evaluating that expression on a golden record r gives
E(r) = "what the node would be if it were driven in this phase".

Compare against the node's actual value in record r+1:
    driven      v(r+1) == E(r)
    held/0      v(r+1) == 0
    held/1      v(r+1) == 1
and split by record parity, which reveals the phase in which the node is driven
and the level it precharges to in the other phase.

Writes gen/loop_phase.csv  (node,name,phase,pre,driven_even,driven_odd,...)
"""
import csv
import re

DUMP, REC = 'out/m2.nodes', 216
NODES = 1725


def load_records(path):
    data = open(path, 'rb').read()
    out = []
    for r in range(len(data) // REC):
        base = r * REC
        out.append([(data[base + n // 8] >> (n % 8)) & 1 for n in range(NODES)])
    return out


recs = load_records(DUMP)
print('records: %d' % len(recs))

flat = open('gen/nl6502_flat.v').read()
loop_nodes = sorted(int(x) for x in re.findall(r'assign nd\[(\d+)\] = loop_q\[', flat))
b_in = {int(a): int(b) for a, b in re.findall(r'assign b_in\[(\d+)\] = nd\[(\d+)\];', flat)}
buf_y_node = {}
for line in open('gen/map_buf.csv'):
    p = line.strip().split(',')
    if len(p) >= 4 and p[3] == 'out':
        buf_y_node[int(p[0])] = int(p[1])
names = {}
for line in open('gen/name_table.csv'):
    p = line.strip().split(',')
    if len(p) >= 2 and p[0].isdigit():
        names[int(p[0])] = p[1]

# y[k] expression for the 13 dynamic nodes
exprs = {}
for mm in re.finditer(r'assign\s+y\[(\d+)\]\s*=\s*(.*?);', open('gen/nl_buf.v').read()):
    k, rhs = int(mm.group(1)), mm.group(2)
    node = buf_y_node.get(k)
    if node in loop_nodes:
        exprs[node] = rhs


def evaluate(rhs, rec):
    py = rhs
    py = re.sub(r'\bin\[(\d+)\]', lambda m: str(rec[b_in[int(m.group(1))]]), py)
    py = py.replace('~', ' not ').replace('|', ' or ').replace('&', ' and ')
    return int(bool(eval(py, {'__builtins__': {}}, {})))


print('dynamic nodes with an expression: %d / %d' % (len(exprs), len(loop_nodes)))
rows = []
for node in loop_nodes:
    if node not in exprs:
        continue
    drv = [0, 0]
    tot = [0, 0]
    zero = [0, 0]
    one = [0, 1]
    one = [0, 0]
    for r in range(len(recs) - 1):
        e = evaluate(exprs[node], recs[r])
        nxt = recs[r + 1][node]
        par = r & 1
        tot[par] += 1
        if nxt == e:
            drv[par] += 1
        if nxt == 0:
            zero[par] += 1
        else:
            one[par] += 1
    # phase where the node mostly follows its push-pull expression
    rate = [drv[p] / tot[p] if tot[p] else 0 for p in (0, 1)]
    phase = 0 if rate[0] >= rate[1] else 1
    # in the *other* phase, which level does it sit at?
    other = 1 - phase
    pre = 0 if zero[other] >= one[other] else 1
    rows.append((node, names.get(node, ''), phase, pre,
                 round(rate[0], 3), round(rate[1], 3), drv, tot))
    print('  node %4d %-14s phase=%d pre=%d  driven even/odd = %.2f / %.2f'
          % (node, names.get(node, ''), phase, pre, rate[0], rate[1]))

with open('gen/loop_phase.csv', 'w', newline='') as f:
    f.write('node,name,phase,pre,driven_even,driven_odd\n')
    for node, nm, ph, pre, r0, r1, d, t in rows:
        f.write('%d,%s,%d,%d,%.3f,%.3f\n' % (node, nm, ph, pre, r0, r1))
print('wrote gen/loop_phase.csv (%d nodes)' % len(rows))
