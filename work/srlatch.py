#!/usr/bin/env python3
"""Check the 3 cross-coupled pairs as SR latches.

For a pair (u, v) whose pull-down networks are
    u = ~(v | A)      v = ~(u | B)
the L2 model is a latch

    A == 0  ->  (u,v) <= (0,1)
    B == 0  ->  (u,v) <= (1,0)
    A == B == 1 ->  hold

i.e. `en = ~A | ~B` and a set/reset next-state.  This script verifies that
against a per-half-cycle node dump, using the real A/B expressions taken from
the netlist.
"""
import sys

import numpy as np

import nl

NODES = 1725
PAIRS = [(297, 1032), (330, 807), (854, 975)]


def load_dump(path):
    raw = np.fromfile(path, dtype=np.uint8)
    X = np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES]
    return X.astype(np.int8)


def main():
    p = nl.load_perfect6502()
    vss, vcc = p['vss'], p['vcc']
    names = nl.load_v6502_names()
    nm = lambda i: names.get(i, ['n_%d' % i])[0]
    touch = {}
    for (g, c1, c2) in p['transistors']:
        touch.setdefault(c1, []).append((g, c2))
        touch.setdefault(c2, []).append((g, c1))

    dumps = sys.argv[1:] or ['out/opvec.nodes', 'out/a20k.nodes']
    for u, v in PAIRS:
        # A = the pull-down conditions of u other than the pass from v
        A_vss = [(g, o) for g, o in touch[u] if o == vss]
        B_vss = [(g, o) for g, o in touch[v] if o == vss]
        print('== pair (%d %s, %d %s)' % (u, nm(u), v, nm(v)))
        print('   u pull-downs:', [(nm(g)) for g, _ in A_vss])
        print('   v pull-downs:', [(nm(g)) for g, _ in B_vss])
        tot = bad = 0
        for path in dumps:
            X = load_dump(path)
            n = X.shape[0] - 1
            A = np.ones(n, dtype=bool)
            for g, _ in A_vss:
                A &= ~X[:n, g].astype(bool)
            B = np.ones(n, dtype=bool)
            for g, _ in B_vss:
                B &= ~X[:n, g].astype(bool)
            un = X[1:n + 1, u].astype(bool)
            vn = X[1:n + 1, v].astype(bool)
            hold = A & B
            pred_u = np.where(~A, False, np.where(~B, True, un))
            pred_v = np.where(~A, True, np.where(~B, False, vn))
            bad += int(np.sum(un != pred_u)) + int(np.sum(vn != pred_v))
            tot += 2 * n
            print('   %-18s samples=%d  hold=%d  setA=%d  setB=%d'
                  % (path, n, int(hold.sum()), int((~A).sum()), int((~B).sum())))
        print('   mismatches: %d / %d sample-bits' % (bad, tot))


if __name__ == '__main__':
    main()
