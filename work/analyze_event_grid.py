#!/usr/bin/env python3
"""Event-resolution check: within a half cycle, is there an instant at which a
path conducts *and* its source already holds the value the node ends up with?

Uses the per-half-cycle event blocks (`*.ev`) to rebuild the node values flip by
flip (only for the nodes that touch a residual node, so it is cheap).

If this reports ~100% explained, then the residual set is reproducible by an
ordered (sub-phase) evaluation and an L1 island is *not* needed.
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

    watch = set(resid)
    for t in resid:
        for g, o in touch.get(t, []):
            watch.add(g)
            if o not in (VSS, VCC):
                watch.add(o)

    X = load_nodes(pre + '.nodes')
    n = X.shape[0] - 1
    blob = open(pre + '.ev', 'rb').read()
    print('%s: %d samples, %d residual nodes, watching %d nodes'
          % (pre, n, len(resid), len(watch)))

    off = 0
    val = {}
    stats = defaultdict(int)
    per = defaultdict(lambda: defaultdict(int))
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
        changed = [t for t in resid if X[h + 1, t] != X[h, t]]
        if not changed:
            continue
        pending = set(changed)
        done = set()
        # replay the events of this half cycle
        for i, (node, v) in enumerate(evs + [(None, None)]):
            val[node] = bool(v) if node is not None else None
            for t in list(pending):
                new = X[h + 1, t]
                ok = False
                for g, o in touch.get(t, []):
                    if g == VSS or not val.get(g, False):
                        continue
                    sv = True if o == VCC else False if o == VSS else bool(val.get(o, False))
                    if sv == bool(new):
                        ok = True
                        break
                if ok:
                    stats['explained'] += 1
                    per[t]['explained'] += 1
                    pending.discard(t)
                    done.add(t)
        for t in pending:
            stats['unexplained'] += 1
            per[t]['unexplained'] += 1
    tot = stats['explained'] + stats['unexplained']
    print('  events classified: explained %d (%.2f%%), unexplained %d (%.2f%%)'
          % (stats['explained'], 100.0 * stats['explained'] / max(tot, 1),
             stats['unexplained'], 100.0 * stats['unexplained'] / max(tot, 1)))
    worst = sorted(per.items(), key=lambda kv: -kv[1]['unexplained'])[:8]
    print('  worst: %s' % [(nm(t), d['unexplained'], d['explained']) for t, d in worst])


if __name__ == '__main__':
    main()
