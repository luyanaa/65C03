#!/usr/bin/env python3
"""Make the 126 cluster nodes synthesisable: pick, for every same-phase cluster
(SCC of the 'settled' reference graph), an *acyclic* orientation.

Inside a cluster, a node may read a partner either
  * settled (the partner's new value)  -> edge  t <- partner  (combinational)
  * from the previous sample (q)       -> cut edge, no combinational path
Only orientations without a cycle are legal (that is exactly what a synthesisable
two-phase / sub-phase schedule means), and among the legal ones we pick the one
with the fewest errors against the dump.

Reports, per cluster, the chosen depth and errors; then the global totals and an
acyclicity check.
"""
import csv
import itertools
import sys
from collections import defaultdict

import numpy as np
import networkx as nx

NODES = 1725
VSS, VCC = 558, 657


def load_dump(path):
    raw = np.fromfile(path, dtype=np.uint8)
    return np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES].astype(bool)


def main():
    dump = sys.argv[1] if len(sys.argv) > 1 else 'out/opvec.nodes'
    paths = defaultdict(list)
    for r in csv.DictReader(open('gen/state_main_paths_settled.csv')):
        g = tuple(int(x) for x in r['gates'].split()) if r['gates'] else ()
        paths[int(r['dst'])].append((g, int(r['sink'])))
    keep = sorted(paths)
    keep_set = set(keep)
    X = load_dump(dump)
    n = X.shape[0] - 1

    refs = {t: set() for t in keep}
    for t in keep:
        for gates, sink in paths[t]:
            refs[t].update(g for g in gates if g in keep_set and g != t)
            if sink in keep_set and sink != t:
                refs[t].add(sink)

    G = nx.DiGraph()
    G.add_nodes_from(keep)
    for t in keep:
        for g in refs[t]:
            G.add_edge(t, g)
    sccs = [c for c in nx.strongly_connected_components(G) if len(c) > 1]
    print('settled clusters: %d, covering %d nodes' % (len(sccs), len(set().union(*sccs))))

    def errors(t, cut):
        en = np.zeros(n, dtype=bool)
        dn = np.zeros(n, dtype=bool)
        up = np.zeros(n, dtype=bool)
        cs = []
        for gates, _ in paths[t]:
            c = np.ones(n, dtype=bool)
            for g in gates:
                c &= X[:-1, g] if g in cut else X[1:, g]
            cs.append(c)
            en |= c
        for (gates, sink), c in zip(paths[t], cs):
            if sink == VSS:
                dn |= c
            elif sink == VCC:
                up |= c
            else:
                v = X[:-1, sink] if sink in cut else X[1:, sink]
                dn |= c & ~v
                up |= c & v
        return int(np.sum(np.where(en, ~dn & up, X[:-1, t]) != X[1:, t]))

    memo = {}

    def errors_m(t, cut):
        key = (t, frozenset(cut & refs[t]))
        if key not in memo:
            memo[key] = errors(t, cut & refs[t])
        return memo[key]

    cut_global = set()
    total_before = 0
    total_after = 0
    rowsout = []
    for scc in sorted(sccs, key=lambda c: -len(c)):
        members = sorted(scc)
        intra = {t: {g for g in refs[t] if g in scc} for t in members}
        before = sum(errors_m(t, set()) for t in members)
        total_before += before
        best = None
        pairs = sorted({(t, g) for t in members for g in intra[t]})
        if len(pairs) <= 14:
            combos = itertools.product([0, 1], repeat=len(pairs))
        else:
            combos = [tuple([0] * len(pairs)), tuple([1] * len(pairs))]
        for combo in combos:
            cut = {g for (t, g), b in zip(pairs, combo) if b}
            # legal? the combinational edges (not cut) must be acyclic
            succ = defaultdict(list)
            for (t, g), b in zip(pairs, combo):
                if not b:
                    succ[t].append(g)
            colour = {}
            ok = True
            for root in members:
                if colour.get(root):
                    continue
                stack = [(root, iter(succ[root]))]
                colour[root] = 1
                while stack and ok:
                    u, it = stack[-1]
                    nxt = next(it, None)
                    if nxt is None:
                        colour[u] = 2
                        stack.pop()
                        continue
                    c = colour.get(nxt, 0)
                    if c == 1:
                        ok = False
                        break
                    if c == 0:
                        colour[nxt] = 1
                        stack.append((nxt, iter(succ[nxt])))
            if not ok:
                continue
            e = sum(errors_m(t, cut) for t in members)
            depth = 0
            if best is None or e < best[0]:
                best = (e, cut, depth)
        if best is None:
            continue
        total_after += best[0]
        cut_global |= best[1]
        rowsout.append((len(members), before, best[0], best[2],
                        [g for g in members]))
        print('  cluster size %d: errors %3d -> %3d, depth %d' % (len(members), before, best[0], best[2]))

    per_node = {t: errors_m(t, cut_global) for t in keep}
    exact = sum(1 for t in keep if per_node[t] == 0)
    print()
    print('cluster nodes only: errors %d -> %d' % (total_before, total_after))
    print('all %d nodes with the chosen cuts: exact %d, total errors %d'
          % (len(keep), exact, sum(per_node.values())))
    bad = sorted(((t, e) for t, e in per_node.items() if e), key=lambda x: -x[1])
    print('worst nodes:', bad[:10])

    H = nx.DiGraph()
    H.add_nodes_from(keep)
    for t in keep:
        for g in refs[t]:
            if g not in cut_global:
                H.add_edge(t, g)
    print('global graph acyclic: %s' % nx.is_directed_acyclic_graph(H))


if __name__ == '__main__':
    main()
