"""The complete next-state model, one equation per node.

For every node q the switch-level semantics reduces to

    A(q) = a conducting path q -> vss exists          (strongest driver: 0)
    G(q) = a conducting path q -> vcc or a pull-up node exists
    q_next = A ? 0 : (G ? 1 : q)                       (otherwise charge storage)

A and G are reachability functions over the conducting transistors, computed with
BDDs in dependency order (leaves = nodes already solved + the 566 state bits, used as
value variables).  This single formula covers static gates, pass transistors,
ratio nodes and latches alike.
"""
import sys
import collections
import numpy as np
import networkx as nx
import nl
from learn import local_support
from bdd import BDD

NODES = 1725
MAX_BDD = 200000


def reach(p, q, touch, leaves, vcc, vss, pullup):
    """Return (A, G) BDDs for node q.  Leaves contribute their own potential."""
    nodes = set()
    stack = [(q, 0)]
    while stack:
        n, d = stack.pop()
        if n in nodes or d > 12:
            continue
        nodes.add(n)
        if n in leaves and n != q:
            continue
        for g, other in touch[n]:
            stack.append((other, d + 1))
            if g not in (vcc, vss):
                nodes.add(g)
    for n in list(nodes):
        for g, other in touch[n]:
            nodes.add(other)

    b = BDD()
    V = {n: b.var(n) for n in nodes if n not in (vcc, vss)}
    # A: reachability to vss
    A = {n: b.FALSE for n in nodes}
    A[vss] = b.TRUE
    # G: reachability to vcc / pull-up
    G = {n: (b.TRUE if (n == vcc or (n in pullup and n != q)) else b.FALSE) for n in nodes}
    for n in leaves:
        if n in (vcc, vss) or n == q:
            continue
        if n in A:
            # a leaf only *holds* its value; it is not a ground path.  It can source a
            # logic 1 either through its pull-up flag or through its current value.
            G[n] = b.OR(G[n], V[n])

    def gate_of(g):
        return b.TRUE if g == vcc else (b.FALSE if g == vss else V.get(g, b.FALSE))

    for _ in range(len(nodes) + 1):
        changed = False
        for n in nodes:
            if n in (vcc, vss) or (n in leaves and n != q):
                continue
            a2, g2 = A[n], G[n]
            for g, other in touch[n]:
                t = b.AND(gate_of(g), A.get(other, b.FALSE))
                a2 = b.OR(a2, t)
                t2 = b.AND(gate_of(g), G.get(other, b.FALSE))
                g2 = b.OR(g2, t2)
            if a2 != A[n] or g2 != G[n]:
                A[n], G[n] = a2, g2
                changed = True
            if b.next_id > MAX_BDD:
                return None, None, None
        if not changed:
            break
    return b, A[q], G[q]


def main(prefix):
    p = nl.load_perfect6502()
    names = nl.load_v6502_names()
    nm = lambda i: names.get(i, ['n_%d' % i])[0]
    vcc, vss = p['vcc'], p['vss']
    touch = collections.defaultdict(list)
    for g, a, b_ in p['transistors']:
        touch[a].append((g, b_))
        touch[b_].append((g, a))
    pullup = set(q for q in range(p['nodes']) if p['pullup'][q])

    fl = np.loadtxt(prefix + '.float', dtype=np.int64)
    state = set(int(i) for i in np.nonzero(fl[:, 2])[0])
    raw = np.fromfile(prefix + '.nodes', dtype=np.uint8)
    X = np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES].astype(np.uint8)
    cur = X[:-1]
    nxt = X[1:]

    sup, gates, chan = local_support(p)
    g = nx.DiGraph()
    g.add_nodes_from(range(NODES))
    for n in range(NODES):
        for s in sup[n]:
            if s not in (vcc, vss) and s != n:
                g.add_edge(s, n)
    cut = g.copy()
    cut.remove_nodes_from(state)
    latches = set()
    for comp in nx.strongly_connected_components(cut):
        if len(comp) > 1:
            latches |= set(comp)
    cut.remove_nodes_from(latches)
    order = []
    for comp in nx.topological_sort(nx.condensation(cut)):
        for n in sorted(nx.condensation(cut).nodes[comp]['members']):
            order.append(n)

    leaves = set(state) | latches
    solved, failed = 0, []
    for q in order:
        if q in (vcc, vss):
            continue
        b, a, gg = reach(p, q, touch, leaves, vcc, vss, pullup)
        if b is None:
            failed.append(q)
            continue
        # evaluate next = ~A & (G | q) on the trace
        sup_b = sorted(b.support(a) | b.support(gg))
        ok = True
        for k in range(0, cur.shape[0], max(1, cur.shape[0] // 400)):
            vals = {v: int(cur[k, v]) for v in sup_b}
            av = eval_bdd(b, a, vals)
            gv = eval_bdd(b, gg, vals)
            pred = 0 if av else (1 if gv else int(cur[k, q]))
            if pred != int(nxt[k, q]):
                ok = False
                break
        if ok:
            solved += 1
            leaves.add(q)
        else:
            failed.append(q)
            if len(failed) <= 5:
                print('  fail %4d %-18s' % (q, nm(q)))
    print('nodes modelled: %d / %d (failed %d)' % (solved, len(order), len(failed)))
    return solved, failed


def eval_bdd(b, root, values):
    n = root
    while n not in (b.FALSE, b.TRUE) and n in b.nodes:
        var, lo, hi = b.nodes[n]
        n = hi if values.get(var, 0) else lo
    return 1 if n == b.TRUE else 0


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'out/a20k')
