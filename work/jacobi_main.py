#!/usr/bin/env python3
"""Jacobi relaxation of the main state block: within one phase the network
settles to a fixed point of

    v(t) = en ? (~down & up) : q(t)

with en/down/up computed from the *current iterate* (v) and the settled
combinational inputs (gin).  Starting point: the previous sample (charge hold).

Prints, per iteration count, how many latches match the next sample.  That
number is also the "phase settling budget" in gate delays.
"""
import csv
import re
import sys
from collections import defaultdict

import numpy as np

NODES = 1725
VSS, VCC = 558, 657


def load_dump(path):
    raw = np.fromfile(path, dtype=np.uint8)
    return np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES].astype(bool)


def main():
    ns = int(sys.argv[1]) if len(sys.argv) > 1 else 400
    dump = sys.argv[2] if len(sys.argv) > 2 else 'out/opvec.nodes'

    paths = defaultdict(list)
    for r in csv.DictReader(open('gen/state_main_paths.csv')):
        g = tuple(int(x) for x in r['gates'].split()) if r['gates'] else ()
        paths[int(r['dst'])].append((g, int(r['sink'])))
    ins = {int(r['index']): int(r['node'])
           for r in csv.DictReader(open('gen/map_state_main.csv')) if r['dir'] == 'in'}
    outs = {int(r['index']): int(r['node'])
            for r in csv.DictReader(open('gen/map_state_main.csv')) if r['dir'] == 'out'}
    qidx = {nd: i for i, nd in outs.items()}          # node -> latch index
    idx2node = dict(outs)

    X = load_dump(dump)
    n = min(ns, X.shape[0] - 1)
    gin = {nd: X[1:n + 1, nd] for nd in set(ins.values())}
    qv = [X[0:n, idx2node[i]] for i in range(len(outs))]     # previous sample

    def step(order, passes, warm):
        v = [a.copy() for a in qv]
        for _ in range(passes):
            nxt = [a.copy() for a in v] if warm else [a.copy() for a in qv]
            for i in order:
                en = np.zeros(n, dtype=bool)
                down = np.zeros(n, dtype=bool)
                up = np.zeros(n, dtype=bool)
                for gates, sink in paths[idx2node[i]]:
                    c = np.ones(n, dtype=bool)
                    for g in gates:
                        c &= v[qidx[g]] if g in qidx else gin[g]
                    en |= c
                    if sink == VSS:
                        down |= c
                    elif sink == VCC:
                        up |= c
                    else:
                        d = v[qidx[sink]] if sink in qidx else gin[sink]
                        down |= c & ~d
                        up |= c & d
                nxt[i] = np.where(en, ~down & up, qv[i])
                v[i] = nxt[i]          # Gauss-Seidel: later nodes see it
            v = nxt
        return v

    ids = list(range(len(outs)))
    plans = [('GS id order, 1 pass', ids, 1, False),
             ('GS id order, 2 passes', ids, 2, False),
             ('GS id order, 2 passes warm', ids, 2, True),
             ('GS reverse id, 1 pass', ids[::-1], 1, False),
             ('GS node-id order, 1 pass', sorted(ids, key=lambda i: idx2node[i]), 1, False),
             ('GS node-id order, 2 passes', sorted(ids, key=lambda i: idx2node[i]), 2, False)]
    for label, order, passes, warm in plans:
        v = step(order, passes, warm)
        exact = 0
        errs = 0
        bad = []
        for i in range(len(outs)):
            e = int(np.sum(v[i] != X[1:n + 1, idx2node[i]]))
            errs += e
            exact += (e == 0)
            if e:
                bad.append((idx2node[i], e))
        print('%-28s exact %3d/%d  errors %d  worst %s'
              % (label, exact, len(outs), errs, sorted(bad, key=lambda x: -x[1])[:4]))


if __name__ == '__main__':
    main()
