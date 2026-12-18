#!/usr/bin/env python3
"""Check the golden post-reset record against the extracted combinational model.

    python3 soc/por_fixpoint.py            # from work/

Two questions, both answered by evaluating the model's own equations at record 0
of out/m2.nodes (no simulator, so the two 0-delay rings in nl_buf/nl_cloud cannot
bite):

1.  Is the record a *combinational fixed point*?  Every `assign n[...]` of
    gen/nl_cloud.v and every `assign y[...]` of gen/nl_buf.v that lands on an nd
    node is evaluated with the record's own values and compared with the record.
    -> 1534/1534 cloud outputs and 48/48 buffered outputs agree, i.e. the state
    the POR loads is a real state of this model, not an arbitrary bit pattern.

2.  Are the 13 `loop_q` registers of gen/nl6502_flat.v (the ones `load` cannot
    reach) self-holding at that state?  A register whose next value does not
    depend on its own current value converges in one clock; one that does hold
    would be a bit the POR provably cannot set.  Only two of them are read by
    the buffer at all (node 710 -> in[85], node 943 -> in[106]).
"""
import re

rec = open('out/m2.nodes', 'rb').read(216)
def bit(n): return (rec[n >> 3] >> (n & 7)) & 1

src = open('gen/nl6502_flat.v').read()
c_in_map = {int(k): int(v) for k, v in re.findall(r'assign c_in\[(\d+)\] = nd\[(\d+)\];', src)}
b_in_map = {int(k): int(v) for k, v in re.findall(r'assign b_in\[(\d+)\] = nd\[(\d+)\];', src)}
b_out_map = {int(b): int(n) for n, b in re.findall(r'assign nd\[(\d+)\] = b_out\[(\d+)\];', src)}

n_expr, w_expr, y_expr = {}, {}, {}
for line in open('gen/nl_cloud.v'):
    line = line.split('//')[0].strip()
    m = re.match(r"assign n\[(\d+)\] = (.*);", line)
    if m:
        n_expr[int(m.group(1))] = m.group(2)
        continue
    m = re.match(r"assign (w\d+) = (.*);", line)
    if m:
        w_expr[m.group(1)] = m.group(2)
for line in open('gen/nl_buf.v'):
    m = re.match(r"\s*assign y\[(\d+)\] = (.*);", line.split('//')[0])
    if m:
        y_expr[int(m.group(1))] = m.group(2).strip()

TOK = re.compile(r"\s*(~|&|\||\(|\)|\?|:|1'b[01]|[a-z_]+\[\d+\]|w\d+)")

def ev(text, sub):
    """tiny evaluator for the ~ & | ? : subset the two generated files use"""
    s = text.strip()
    i = [0]

    def peek():
        if i[0] >= len(s):
            return None
        return TOK.match(s, i[0]).group(1)

    def nxt():
        m = TOK.match(s, i[0])
        i[0] = m.end()
        return m.group(1)

    def orx():
        v = andx()
        while peek() == '|':
            nxt(); v = v | andx()
        return v

    def andx():
        v = cond()
        while peek() == '&':
            nxt(); v = v & cond()
        return v

    def cond():
        c = notx()
        if peek() == '?':
            nxt(); a = orx(); assert nxt() == ':'; b = cond()
            return a if c else b
        return c

    def notx():
        if peek() == '~':
            nxt(); return 1 - notx()
        if peek() == '(':
            nxt(); v = orx(); assert nxt() == ')'
            return v
        t = nxt()
        if t.endswith("'b1"):
            return 1
        if t.endswith("'b0"):
            return 0
        if t[0] == 'w':
            return ev(w_expr[t], sub)
        m = re.match(r'([a-z_]+)\[(\d+)\]', t)
        return sub[(m.group(1), int(m.group(2)))]

    return orx()

sub = {('n', n): bit(n) for n in range(1725)}
for k, v in c_in_map.items():
    sub[('st', k)] = bit(v)
for k, v in b_in_map.items():
    sub[('in', k)] = bit(v)

bad = [(n, ev(e, sub), bit(n)) for n, e in n_expr.items() if ev(e, sub) != bit(n)]
print('cloud: %d outputs evaluated, %d disagree with record 0' % (len(n_expr), len(bad)))
if bad:
    print('   ', bad[:10])
badb = [(y, ev(y_expr[y], sub), bit(n)) for y, n in b_out_map.items() if ev(y_expr[y], sub) != bit(n)]
print('buf  : %d outputs evaluated, %d disagree with record 0' % (len(b_out_map), len(badb)))
if badb:
    print('   ', badb[:10])

print()
print('loop_q (node, its buffer output, next value with the bit forced 0 / 1):')
LOOP = [248, 534, 654, 710, 741, 801, 898, 943, 1068, 1201, 1263, 1331, 1698]
BOUT = [121, 104, 101, 96, 85, 77, 75, 66, 63, 61, 57, 47, 24]
hold = 0
for j, (node, yk) in enumerate(zip(LOOP, BOUT)):
    vals = []
    for x in (0, 1):
        s2 = dict(sub)
        s2[('n', node)] = x
        for k, v in b_in_map.items():          # the two wires the node drives
            if v == node:
                s2[('in', k)] = x
        for k, v in c_in_map.items():
            if v == node:
                s2[('st', k)] = x
        vals.append(ev(y_expr[yk], s2))
    dep = vals[0] != vals[1]
    hold += dep
    print('  %2d  node %4d  y[%3d]  next=%d/%d  self-dependent=%s  record=%d'
          % (j, node, yk, vals[0], vals[1], 'YES' if dep else 'no ', bit(node)))
print('%d of 13 loop_q registers hold their own value at this state; the rest converge in one clock'
      % hold)
lost = [(n, y) for (n, y) in zip(LOOP, BOUT) if ev(y_expr[y], {**sub, ('n', n): bit(n)}) != bit(n)]
print('and %d of the 13 evaluate to the complement of the record there (pre-existing dynamic-node'
      ' defect): %s' % (len(lost), [n for n, _ in lost]))
