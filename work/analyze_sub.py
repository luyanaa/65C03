#!/usr/bin/env python3
"""Sub-phase grid (D dumps per half cycle): does the pulse class disappear?

Compares, on the same stimulus:

    out/m1.nodes   one record per half cycle   (the old grid)
    out/d4.nodes   D=4 sub-records + settled    (the sub-phase grid)

For every value change of a residual node, asks whether a conducting path at
*that* grid boundary explains the new value.  The PULSE class of the half-cycle
grid should become "explained" once the grid is fine enough.
"""
import csv
import sys
from collections import defaultdict

import numpy as np

import nl

NODES = 1725
VSS, VCC = 558, 657


def load(path):
    raw = np.fromfile(path, dtype=np.uint8)
    return np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES].astype(bool)


def explain(X, t, k, new, touch):
    for g, o in touch.get(t, []):
        if g == VSS:
            continue
        for kk in (k, k + 1):
            if not X[kk, g]:
                continue
            v = True if o == VCC else False if o == VSS else X[kk, o]
            if v == new:
                return True
    return False


def main():
    D = int(sys.argv[1]) if len(sys.argv) > 1 else 4
    coarse = load('out/m1.nodes')
    fine = load('out/d4.nodes')
    step = D + 1
    ncyc = (fine.shape[0] - 1) // step
    print('coarse %d records, fine %d records, D=%d -> %d half cycles'
          % (coarse.shape[0], fine.shape[0], D, ncyc))

    # sanity: the last sub-record of each half cycle must equal the coarse grid
    ok = all(np.array_equal(fine[step * (h + 1)], coarse[h + 1]) for h in range(min(ncyc, coarse.shape[0] - 1)))
    print('settled sub-record == coarse record for all half cycles: %s' % ok)

    p = nl.load_perfect6502()
    names = nl.load_v6502_names()
    nm = lambda i: names.get(i, ['n_%d' % i])[0]
    touch = defaultdict(list)
    for (g, c1, c2) in p['transistors']:
        touch[c1].append((g, c2))
        touch[c2].append((g, c1))
    resid = [int(r['node']) for r in csv.DictReader(open('gen/flat_residual.csv'))
             if r['owner'] == 'resid' and int(r['node']) not in (VSS, VCC)]

    for label, X, stride in (('coarse (1/half cycle)', coarse, 1),
                             ('fine   (%d+1/half cycle)' % D, fine, step)):
        expl = unexpl = 0
        for t in resid:
            m = min(ncyc * stride, X.shape[0] - 1)
            lo = 0 if stride == 1 else stride          # skip the reset record
            ch = [k for k in range(lo, m - 1) if X[k + 1, t] != X[k, t]]
            for k in ch:
                if explain(X, t, k, X[k + 1, t], touch):
                    expl += 1
                else:
                    unexpl += 1
        tot = expl + unexpl
        print('  %-24s explained %6d (%5.1f%%)  unexplained %5d (%.1f%%)'
              % (label, expl, 100.0 * expl / max(tot, 1), unexpl, 100.0 * unexpl / max(tot, 1)))


if __name__ == '__main__':
    main()
