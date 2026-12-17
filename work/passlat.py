#!/usr/bin/env python3
"""Does the L2 latch formulation hold for the pass-connected pull-up nodes?

For every pull-up node that has a pass transistor to another node, the switch
model says

    value = AND over its connections ( VSS: ~gate | VCC: gate | node: ~gate|other )

and, crucially, the node only takes that value while at least one gate is on;
otherwise it keeps the previous value (charge retention).  That is a latch:

    q <= en ? pred : q            en = OR of the gate signals

This script tests the hypothesis directly on a per-half-cycle node dump:
  (a) when en == 0 at sample k, the node must be unchanged at k+1
  (b) when en == 1 at sample k, the node at k+1 must equal `pred` computed from k
"""
import sys

import numpy as np

import nl

NODES = 1725


def load_dump(path):
    raw = np.fromfile(path, dtype=np.uint8)
    X = np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES]
    return X.astype(np.int8)


def connections(p):
    vss, vcc = p['vss'], p['vcc']
    touch = {}
    for (g, c1, c2) in p['transistors']:
        touch.setdefault(c1, []).append((g, c2))
        touch.setdefault(c2, []).append((g, c1))
    out = {}
    for t in range(len(p['pullup'])):
        if not p['pullup'][t]:
            continue
        cons = []
        for g, other in touch.get(t, []):
            if g in (vss, vcc) or g == t:
                continue
            if other == vss:
                cons.append(('vss', g, None))
            elif other == vcc:
                cons.append(('vcc', g, None))
            else:
                cons.append(('node', g, other))
        if any(k != 'vss' for k, _, _ in cons):
            out[t] = cons
    return out


def main():
    dumps = sys.argv[1:] or ['out/opvec.nodes', 'out/a20k.nodes']
    p = nl.load_perfect6502()
    names = nl.load_v6502_names()
    nm = lambda i: names.get(i, ['n_%d' % i])[0]
    cons = connections(p)

    stats = {}
    for path in dumps:
        X = load_dump(path)
        n = X.shape[0] - 1
        for t, cs in cons.items():
            en = np.zeros(n, dtype=bool)
            pred = np.ones(n, dtype=bool)
            for kind, g, other in cs:
                gv = X[:n, g].astype(bool)
                en |= gv
                if kind == 'vss':
                    pred &= ~gv
                elif kind == 'vcc':
                    pred &= gv
                else:
                    pred &= (~gv | X[:n, other].astype(bool))
            nxt = X[1:n + 1, t].astype(bool)
            hold = ~en
            bad_hold = int(np.sum(hold & (nxt != X[:n, t].astype(bool))))
            bad_drive = int(np.sum(en & (nxt != pred)))
            s = stats.setdefault(t, [0, 0, 0, 0])
            s[0] += n
            s[1] += int(en.sum())
            s[2] += bad_hold
            s[3] += bad_drive

    print('pass-connected pull-up nodes: %d, samples checked: %d'
          % (len(stats), stats[next(iter(stats))][0]))
    ok = [t for t, s in stats.items() if s[2] == 0 and s[3] == 0]
    print('nodes where the latch formulation is exact: %d / %d' % (len(ok), len(stats)))
    print()
    print('%-6s %-14s %8s %8s %8s %8s' % ('node', 'name', 'samples', 'en-high',
                                          'bad_hold', 'bad_drive'))
    bad = sorted((t for t in stats if stats[t][2] or stats[t][3]),
                 key=lambda t: -(stats[t][2] + stats[t][3]))
    for t in bad[:25]:
        s = stats[t]
        print('%-6d %-14s %8d %8d %8d %8d' % (t, nm(t), s[1], s[1], s[2], s[3]))


if __name__ == '__main__':
    main()
