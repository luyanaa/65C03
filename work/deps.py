"""Phase-partitioned dependency analysis.

Question: can the 6502 be evaluated as an *acyclic* combinational cloud per phase,
once the charge-storage nodes are declared as state?  If yes, an L2-faithful RTL
model needs no over-sampling (unlike aholme's 8 passes per phase) and every cone is
a plain synthesizable expression.

Dependency edges: s -> n for every s in the local support of n (gate inputs of the
transistors around n, plus one-hop pass neighbours), as in learn.py.
State nodes (charge-storage, from the instrumented simulator) are the latch
boundary: they are removed from the combinational graph.
"""
import sys
import collections
import numpy as np
import networkx as nx
import nl
from learn import local_support


def main(prefix):
    p = nl.load_perfect6502()
    names = nl.load_v6502_names()
    sup, gates, chan = local_support(p)
    fl = np.loadtxt(prefix + '.float', dtype=np.int64)
    state = set(int(i) for i in np.nonzero(fl[:, 2])[0])
    vcc, vss = p['vcc'], p['vss']

    def nm(i):
        return '/'.join(sorted(names.get(i, []), key=len)[:1]) or ('n_%d' % i)

    g = nx.DiGraph()
    g.add_nodes_from(range(p['nodes']))
    for n in range(p['nodes']):
        for s in sup[n]:
            if s not in (vcc, vss) and s != n:
                g.add_edge(s, n)
    print('support edges: %d (median support %d, max %d)'
          % (g.number_of_edges(), int(np.median([len(s) for s in sup])), max(len(s) for s in sup)))

    scc = [c for c in nx.strongly_connected_components(g) if len(c) > 1]
    print('SCCs in the combinational graph: %d (largest %d)' % (len(scc), max((len(c) for c in scc), default=0)))

    cut = g.copy()
    cut.remove_nodes_from(state)
    scc2 = [c for c in nx.strongly_connected_components(cut) if len(c) > 1]
    print('after cutting %d state nodes: %d SCCs (largest %d)'
          % (len(state), len(scc2), max((len(c) for c in scc2), default=0)))
    for c in sorted(scc2, key=len, reverse=True)[:8]:
        print('   SCC %2d: %s' % (len(c), [nm(i) for i in sorted(c)][:8]))

    dag = nx.condensation(cut)
    depth = {}
    for c in nx.topological_sort(dag):
        depth[c] = max([depth[m] + 1 for m in dag.predecessors(c)], default=1)
    lvl = {}
    for c in dag.nodes:
        for n in dag.nodes[c]['members']:
            lvl[n] = depth[c]
    hist = collections.Counter(lvl.values())
    print('logic depth after cutting: %d levels' % max(lvl.values()))
    print('nodes per level:', dict(sorted(hist.items())))

    # how many nodes feed each node (fan-in of the cone), a rough PPA proxy
    fans = [g.in_degree(n) for n in g.nodes if n not in (vcc, vss)]
    print('fan-in histogram (excluding supplies):', dict(sorted(collections.Counter(fans).items())))

    extra = set()
    for c in scc2:
        extra |= set(c)
    print('state nodes: %d, additional cross-coupled nodes: %d, union: %d'
          % (len(state), len(extra), len(state | extra)))


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'out/a20k')
