#!/usr/bin/env python3
"""Derive a sub-phase level for every residual node from the *event order*.

For each half cycle in which a residual node changes we replay the event block
and look for the instant at which a conducting path (gate high) has a source
that already holds the value the node ends up with.  The source that changed
last before that instant is the causal one, so

    edge  t  <-  source            (t must be evaluated after `source` settled)

and the level is the longest path over those edges.  Gates that are themselves
residual nodes give edges too (the enable must be ready before the write).

Output: gen/residual_levels.csv  {node,name,level,parents}
"""
import csv
import struct
import sys
from collections import defaultdict

import numpy as np

import nl

NODES = 1725
VSS, VCC = 558, 657


def load_nodes(path):
    raw = np.fromfile(path, dtype=np.uint8)
    return np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES].astype(bool)


def main():
    pre = sys.argv[1] if len(sys.argv) > 1 else 'out/m1'
    p = nl.load_perfect6502()
    names = nl.load_v6502_names()
    nm = lambda i: names.get(i, ['n_%d' % i])[0]
    touch = defaultdict(list)
    for (g, c1, c2) in p['transistors']:
        touch[c1].append((g, c2))
        touch[c2].append((g, c1))

    resid = [int(r['node']) for r in csv.DictReader(open('gen/flat_residual.csv'))
             if r['owner'] == 'resid' and int(r['node']) not in (VSS, VCC)]
    rset = set(resid)
    watch = set(resid)
    for t in resid:
        for g, o in touch.get(t, []):
            watch.add(g)
            if o not in (VSS, VCC):
                watch.add(o)

    X = load_nodes(pre + '.nodes')
    n = X.shape[0] - 1
    blob = open(pre + '.ev', 'rb').read()
    print('%s: %d samples, %d residual nodes' % (pre, n, len(resid)))

    edges = defaultdict(set)          # t -> {parent}
    causal = defaultdict(lambda: defaultdict(int))
    off = 0
    val = {}
    for h in range(n):
        if off + 4 > len(blob):
            break
        (nev,) = struct.unpack_from('<I', blob, off)
        off += 4
        evs = []
        for _ in range(nev):
            node, v = struct.unpack_from('<HB', blob, off)
            off += 3
            if node in watch:
                evs.append((node, v))
        for nd in watch:
            val[nd] = X[h, nd]
        last_change = {nd: -1 for nd in watch}
        changed = [t for t in resid if X[h + 1, t] != X[h, t]]
        if not changed:
            continue
        pending = set(changed)
        for i, (node, v) in enumerate(evs):
            if node is not None:
                val[node] = bool(v)
                last_change[node] = i
            for t in list(pending):
                new = X[h + 1, t]
                best = None
                for g, o in touch.get(t, []):
                    if g == VSS or not val.get(g, False):
                        continue
                    sv = True if o == VCC else False if o == VSS else bool(val.get(o, False))
                    if sv != bool(new):
                        continue
                    if best is None or last_change[g] > best[0]:
                        best = (last_change[g], g, o)
                if best is not None:
                    _, g, o = best
                    for src in (g, o):
                        if src in rset and src != t:
                            edges[t].add(src)
                            causal[t][src] += 1
                    pending.discard(t)
    print('derived edges: %d over %d nodes' % (sum(len(v) for v in edges.values()), len(edges)))

    # longest-path levels, cycle-tolerant (a cycle is broken by dropping the
    # weakest causal edge back)
    level = {t: 0 for t in resid}
    for _ in range(len(resid)):
        changed = False
        for t in resid:
            for s in edges[t]:
                if level[s] + 1 > level[t]:
                    level[t] = level[s] + 1
                    changed = True
        if not changed:
            break
    else:
        print('  !! levels did not converge, breaking weak edges')
        for t in resid:
            for s in list(edges[t]):
                if level[s] >= level[t]:
                    edges[t].discard(s)

    hist = defaultdict(int)
    for t in resid:
        hist[level[t]] += 1
    print('  level histogram: %s' % dict(sorted(hist.items())))
    print('  deepest nodes: %s' % [(nm(t), level[t]) for t in sorted(resid, key=lambda x: -level[x])[:6]])

    with open('gen/residual_levels.csv', 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['node', 'name', 'level', 'parents'])
        for t in sorted(resid, key=lambda x: (level[x], x)):
            w.writerow([t, nm(t), level[t], ' '.join(nm(s) for s in sorted(edges[t]))])
    print('wrote gen/residual_levels.csv')


if __name__ == '__main__':
    main()
