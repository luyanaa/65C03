"""Block-level joint solve: extract the remaining pull-up nodes in dependency order.

The earlier attempt solved each of the 135 ALU/PC nodes in isolation, so the BDD had
to expand through the whole mutually-recursive group and exploded.  Instead we walk
the combinational graph in topological order and treat every already-solved node as
a leaf *value* variable.  Then each node's pulldown network is local again and the
BDD stays tiny -- the same trick as hierarchical synthesis.
"""
import sys
import collections
import numpy as np
import networkx as nx
import nl
from learn import local_support
from path_extract import collect
import sym_extract as S
from bdd import BDD

NODES = 1725


def main(prefix):
    p = nl.load_perfect6502()
    names = nl.load_v6502_names()
    nm = lambda i: names.get(i, ['n_%d' % i])[0]
    vcc, vss = p['vcc'], p['vss']
    touch = collections.defaultdict(list)
    for g, a, b in p['transistors']:
        touch[a].append((g, b))
        touch[b].append((g, a))

    raw = np.fromfile(prefix + '.nodes', dtype=np.uint8)
    X = np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES][0::2].astype(np.uint8)

    X0, done, _ = collect(prefix)          # 883 path-enumerated nodes
    have = {q for q, _ in done}
    # state nodes are leaves too (their value is a signal)
    fl = np.loadtxt(prefix + '.float', dtype=np.int64)
    state = set(int(i) for i in np.nonzero(fl[:, 2])[0])

    sup, gates, chan = local_support(p)
    g = nx.DiGraph()
    g.add_nodes_from(range(NODES))
    for n in range(NODES):
        for s in sup[n]:
            if s not in (vcc, vss) and s != n:
                g.add_edge(s, n)
    # cut the state nodes, then the only cycles left are the latch pairs
    cut = g.copy()
    cut.remove_nodes_from(state)
    latches = set()
    for comp in nx.strongly_connected_components(cut):
        if len(comp) > 1:
            latches |= set(comp)
    state |= latches
    cut.remove_nodes_from(latches)
    dag = nx.condensation(cut)
    order = []
    for comp in nx.topological_sort(dag):
        for n in sorted(dag.nodes[comp]['members']):
            order.append(n)

    leaves = set(have) | state | {vcc, vss}
    new_sym = []
    ok, fail, big = 0, 0, 0
    for q in order:
        if not p['pullup'][q] or q in leaves:
            continue
        b, f = S.local_conduction(p, q, touch, stop=leaves)
        if b is None:
            big += 1
            continue
        sup_q = sorted(b.support(f))
        good = True
        for k in range(0, X.shape[0], max(1, X.shape[0] // 300)):
            vals = {v: int(X[k, v]) for v in sup_q}
            if 1 - S.eval_bdd(b, f, vals) != X[k, q]:
                good = False
                break
        if not good:
            fail += 1
            continue
        ok += 1
        new_sym.append((q, b, f, sup_q))
        leaves.add(q)
    print('newly solved in dependency order: %d (failed %d, overflow %d)' % (ok, fail, big))
    print('total pull-up nodes covered: %d / %d'
          % (len(have) + ok, sum(1 for v in p['pullup'] if v)))
    print('LEAVES used as cut points: %d (state %d + extracted %d)'
          % (len(leaves), len(state), len(have) + ok))

    # report the ALU group specifically
    alu = [q for q, _, _, _ in new_sym if nm(q).startswith(('#(A', '#A.B', '#alu', 'C'))]
    print('ALU-like nodes solved: %d' % len(alu))
    print('sample:', [(nm(q), len(s), b.size(f)) for q, b, f, s in new_sym[:8]])
    return new_sym


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'out/a20k')
