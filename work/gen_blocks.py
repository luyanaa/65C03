#!/usr/bin/env python3
"""gen_blocks.py -- structural node -> block partition for the 6502 model.

Names in this netlist do not encode function (427 nodes are `n_*`, 349 `z_*`), so the
split follows the block diagram (PLA / timing / ALU / registers / address drivers /
data bus) by *graph distance to named anchors* instead:

  seeds   : the few families that are unambiguous (adh*/adl*/pcl*/pch*/sb*/idb*/ab*,
            dpc* = PLA + T-state, the 13 dynamic nodes = clock/timing) plus the ALU
            side markers (nodes that read sb* or aluresult*).
  expand  : multi-source BFS over the item dependency graph (edges = "uses"), so a
            node joins the block of the nearest anchor.  Wires (en/dn/up/w*) follow
            their latch; anything unreached stays in `ctrl`.

Output: gen/blocks.csv (node,block,name) -- consumed by the RTL emitter.
"""
import contextlib
import os
import io
import re
import sys
from collections import Counter, defaultdict, deque

with contextlib.redirect_stdout(io.StringIO()):
    import gen_seq as G

nm = {}
for line in open('gen/name_table.csv'):
    p = line.strip().split(',')
    if len(p) > 1 and p[0].isdigit():
        nm[int(p[0])] = p[1]
dyn = {int(r.split(',')[0]) for r in open('gen/loop_rule.csv').read().split()[1:]}
lat = set(G.q_map.values())
RAD = int(os.environ.get('RADIUS', '4'))      # BFS depth limit: further logic falls back to ctrl
SUMMARY = os.environ.get('SUMMARY') == '1'


def node_of(k):
    if k[0] in 'NCLVD' and k[1:].isdigit():
        return int(k[1:])
    return None


def blk_of_key(k):
    n = node_of(k)
    if n is not None:
        return blk.get(n, 'ctrl')
    m = re.match(r'(?:en|dn|up)(\d+)$', k[1:])
    if k[0] == 'W' and m:
        return blk.get(G.q_map[int(m.group(1))], 'ctrl')
    return 'ctrl'


def seed(n):
    s = nm.get(n, '')
    if n in dyn or s in ('cclk', 'cp1', 'dpc7_SS'):
        return 'timing'
    if re.match(r'(adh|ABH)', s):
        return 'reg.adh'
    if re.match(r'(adl|ABL|pcl)', s):
        return 'reg.adl'
    if re.match(r'pch', s):
        return 'reg.pch'
    if re.match(r'sb\d', s):
        return 'bus.sb'
    if re.match(r'(idb|db)\d', s):
        return 'bus.idb'
    if re.match(r'ab\d', s):
        return 'pad.ab'
    if re.match(r'(dpc|pipe)', s):
        return 'decode.pla'
    if re.match(r'[xy]\d', s):
        return 'reg.xy'
    return None


# ---- graph over netlist nodes (wires collapsed into their latch)
adj = defaultdict(set)
for k, ds in G.deps.items():
    a = node_of(k)
    if a is None:
        m = re.match(r'(?:en|dn|up)(\d+)$', k[1:])
        a = G.q_map[int(m.group(1))] if (k[0] == 'W' and m) else None
    if a is None:
        continue
    for d in ds:
        b = node_of(d)
        if b is None:
            m = re.match(r'(?:en|dn|up)(\d+)$', d[1:])
            b = G.q_map[int(m.group(1))] if (d[0] == 'W' and m) else None
        if b is None or b == a:
            continue
        adj[a].add(b)
        adj[b].add(a)

# ---- ALU side: anything that reads sb* or the ALU result latches
alu_seed = set()
for n in range(1725):
    if re.match(r'(aluresult|C3\d|C1\d)', nm.get(n, '')):
        alu_seed.add(n)
    for x in adj.get(n, ()):
        if re.match(r'(sb\d|aluresult)', nm.get(x, '')):
            alu_seed.add(n)
alu_seed -= lat                     # latches are seeded by their own names
for n in sorted(alu_seed):
    if seed(n) is None:
        seed_bak = True

blk, depth = {}, {}
q = deque()
for n in range(1725):
    b = seed(n)
    if b:
        blk[n] = b
        depth[n] = 0
        q.append((n, 0))
for n in sorted(alu_seed):
    if n not in blk and nm.get(n, '').startswith('n_'):
        blk.setdefault(n, 'alu')
        depth[n] = 0
        q.append((n, 0))
while q:                             # multi-source BFS = nearest anchor wins
    a, d = q.popleft()
    if d >= RAD:
        continue
    for b in adj.get(a, ()):
        if b not in blk:
            blk[b] = blk[a]
            depth[b] = d + 1
            q.append((b, d + 1))
for n in range(1725):
    blk.setdefault(n, 'ctrl')

rows = sorted(blk.items())
with open('gen/blocks.csv', 'w') as f:
    f.write('node,block,name,is_latch\n')
    for n, b in rows:
        f.write('%d,%s,%s,%d\n' % (n, b, nm.get(n, ''), 1 if n in lat else 0))

bnd = defaultdict(set)
for k in G.item:
    b = blk_of_key(k)
    for d in G.deps.get(k, ()):
        if blk_of_key(d) != b:
            bnd[b].add(d)
own = Counter(blk_of_key(k) for k in G.item)
if SUMMARY:
    sizes = Counter(blk.values())
    print('RADIUS=%d blocks=%2d maxblock=%4d ctrl=%4d boundary=%5d latches_ok=%3d'
          % (RAD, len(sizes), sizes.most_common(1)[0][1], sizes.get('ctrl', 0),
             sum(len(v) for v in bnd.values()),
             sum(1 for n in lat if blk[n] != 'ctrl')))
    sys.exit(0)
print('%-11s %6s %7s %9s %6s' % ('block', 'nodes', 'items', 'boundary', 'latch'))
for b, c in sorted(Counter(blk.values()).items(), key=lambda x: -x[1]):
    print('%-11s %6d %7d %9d %6d' % (b, c, own.get(b, 0), len(bnd[b]),
                                     sum(1 for n in lat if blk[n] == b)))
print('unreached (ctrl) = %d of 1725 -> gen/blocks.csv' % sum(1 for n in blk if blk[n] == 'ctrl'))
