#!/usr/bin/env python3
"""Independent Python model of gen/nl_state_main.v (topological evaluation of
the emitted equations) so the Verilog testbench can be cross-checked.

    nx(t) = en ? (~down & up) : q(t)          q = sample k-1
    references: 'nx' edge -> that latch's new value (sample k)
                'q'  edge -> that latch's previous value (sample k-1)
                everything else -> the dump's settled value at sample k
"""
import csv
import sys
from collections import defaultdict

import numpy as np

NODES = 1725


def load_dump(path):
    raw = np.fromfile(path, dtype=np.uint8)
    return np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES].astype(bool)


def main():
    prefix = sys.argv[1] if len(sys.argv) > 1 else 'out/opvec.nodes'
    out = sys.argv[2] if len(sys.argv) > 2 else 'gen/state_main_paths.csv'
    edgefile = sys.argv[3] if len(sys.argv) > 3 else 'gen/state_main_edges.csv'

    paths = defaultdict(list)
    for r in csv.DictReader(open(out)):
        gates = tuple(int(x) for x in r['gates'].split()) if r['gates'] else ()
        paths[int(r['dst'])].append((gates, int(r['sink'])))
    kind = {}
    for r in csv.DictReader(open(edgefile)):
        kind[(int(r['dst']), int(r['src']))] = r['kind']
    nodes = sorted(paths)

    # topological order over the 'nx' edges
    deps = defaultdict(set)
    for (dst, src), k in kind.items():
        if k == 'nx':
            deps[dst].add(src)
    order, state = [], {}

    def visit(u):
        st = state.get(u, 0)
        if st == 1:
            raise SystemExit('cycle through node %d' % u)
        if st == 2:
            return
        state[u] = 1
        for v in sorted(deps[u]):
            visit(v)
        state[u] = 2
        order.append(u)

    for n in nodes:
        visit(n)

    X = load_dump(prefix)
    ns = X.shape[0] - 1
    errs = defaultdict(int)
    first = {}
    for k in range(ns):
        cur = dict()          # new value of each latch (sample k)
        for t in order:
            en = False
            down = False
            up = False
            for gates, sink in paths[t]:
                c = True
                for g in gates:
                    if g in cur:
                        c = c and cur[g]
                    elif kind.get((t, g)) == 'q':
                        c = c and bool(X[k, g])
                    else:
                        c = c and bool(X[k + 1, g])
                    if not c:
                        break
                if not c:
                    continue
                en = True
                if sink == 558:
                    down = True
                elif sink == 657:
                    up = True
                else:
                    if sink in cur:
                        v = cur[sink]
                    elif kind.get((t, sink)) == 'q':
                        v = bool(X[k, sink])
                    else:
                        v = bool(X[k + 1, sink])
                    if not v:
                        down = True
                    else:
                        up = True
            cur[t] = (not down and up) if en else bool(X[k, t])
            if cur[t] != bool(X[k + 1, t]):
                errs[t] += 1
                if t not in first:
                    first[t] = k + 1
    bad = sorted(errs)
    print('python cross-check: samples=%d latches=%d nodes_bad=%d errors=%d'
          % (ns, len(nodes), len(bad), sum(errs.values())))
    for t in bad[:12]:
        print('   node %-5d errs=%-4d first_sample=%d' % (t, errs[t], first[t]))


if __name__ == '__main__':
    main()
