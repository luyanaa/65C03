#!/usr/bin/env python3
"""Why do residual nodes change with no conducting path at either sample boundary?

Uses the C harness' per-half-cycle event blocks (`*.ev`: uint32 count then
(uint16 node, uint8 value) records, one block per step, block k describes the
transition sample k -> sample k+1).

For every such "NONE" change we ask whether one of the node's *gate* signals
changed inside that half cycle:

    PULSE      a gate had at least one event in the block -> it was high for part
               of the phase only; a finer (sub-phase) schedule can reproduce it
    NO-EVENT   not even a gate event -> charge / coupling only, needs L1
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


def load_events(path, blocks, nmax):
    """returns list of dicts {node: n_events} per block (only blocks we need)"""
    out = []
    buf = open(path, 'rb').read()
    off = 0
    for _ in range(blocks):
        if off + 4 > len(buf):
            break
        (nev,) = struct.unpack_from('<I', buf, off)
        off += 4
        d = defaultdict(int)
        for _ in range(nev):
            node, val = struct.unpack_from('<HB', buf, off)
            off += 3
            if node < nmax:
                d[node] += 1
        out.append(d)
    return out


def main():
    pre = sys.argv[1] if len(sys.argv) > 1 else 'out/m1'
    p = nl.load_perfect6502()
    names = nl.load_v6502_names()
    nm = lambda i: names.get(i, ['n_%d' % i])[0]
    TOUCH = defaultdict(list)
    for (g, c1, c2) in p['transistors']:
        TOUCH[c1].append((g, c2))
        TOUCH[c2].append((g, c1))

    resid = [int(r['node']) for r in csv.DictReader(open('gen/flat_residual.csv'))
             if r['owner'] == 'resid' and int(r['node']) not in (VSS, VCC)]
    X = load_nodes(pre + '.nodes')
    n = X.shape[0] - 1
    print('%s.nodes: %d samples, %d residual nodes' % (pre, n, len(resid)))
    ev = load_events(pre + '.ev', n, NODES)
    print('%s.ev: %d blocks' % (pre, len(ev)))

    stat = defaultdict(int)
    per = defaultdict(lambda: defaultdict(int))
    for t in resid:
        ch = np.nonzero(X[1:, t] != X[:-1, t])[0]
        for k in ch:
            if k >= len(ev):
                continue
            new = X[k + 1, t]
            pre_ok = set_ok = False
            for g, o in TOUCH.get(t, []):
                if g == VSS:
                    continue
                for kk in (k, k + 1):
                    if not X[kk, g]:
                        continue
                    v = True if o == VCC else False if o == VSS else X[kk, o]
                    if v == new:
                        if kk == k:
                            pre_ok = True
                        else:
                            set_ok = True
            if pre_ok or set_ok:
                stat['explained'] += 1
                per[t]['explained'] += 1
                continue
            gates = {g for g, _o in TOUCH.get(t, []) if g != VSS}
            pulsed = any(ev[k].get(g, 0) >= 1 for g in gates)
            if pulsed:
                stat['PULSE'] += 1
                per[t]['PULSE'] += 1
            else:
                stat['NO-EVENT'] += 1
                per[t]['NO-EVENT'] += 1
    tot = sum(stat.values())
    print()
    for k in ('explained', 'PULSE', 'NO-EVENT'):
        print('  %-10s %6d  (%.1f%%)' % (k, stat[k], 100.0 * stat[k] / max(tot, 1)))
    print('  total change events: %d' % tot)
    print()
    worst = sorted(per.items(), key=lambda kv: -kv[1]['NO-EVENT'])[:10]
    print('  worst NO-EVENT nodes: %s' % [(nm(t), d['NO-EVENT'], d['PULSE'], d['explained'])
                                          for t, d in worst])
    with open('gen/residual_none.csv', 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['node', 'name', 'explained', 'pulse', 'no_event'])
        for t, d in sorted(per.items()):
            w.writerow([t, nm(t), d['explained'], d['PULSE'], d['NO-EVENT']])
    print('  wrote gen/residual_none.csv')


if __name__ == '__main__':
    main()
