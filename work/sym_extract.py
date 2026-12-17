"""Symbolic pull-down extraction, per node (BDD fixed point on a local sub-graph).

Handles the path-explosion cases that enumeration cannot: the conducting function
to vss is the least fixed point of  F[n] = OR (G(g) AND F[other])  over BDDs.
"""
import sys
import collections
import numpy as np
import nl
from bdd import BDD

NODES = 1725
MAX_BDD = 60000


def local_conduction(p, q, touch, depth_limit=10, stop=None):
    """stop: set of nodes that already have their own extracted function; they are
    treated as leaf *value* variables instead of being expanded."""
    vcc, vss = p['vcc'], p['vss']
    stop = stop or set()
    nodes = set()
    stack = [(q, 0)]
    while stack:
        n, d = stack.pop()
        if n in nodes or d > depth_limit:
            continue
        nodes.add(n)
        for g, other in touch[n]:
            if other in stop and other != q:
                nodes.add(other)        # leaf value variable
                if g not in (vcc, vss):
                    nodes.add(g)
                continue
            stack.append((other, d + 1))
            if g not in (vcc, vss):
                nodes.add(g)
    for n in list(nodes):
        for g, other in touch[n]:
            nodes.add(other)

    b = BDD()
    F = {n: b.FALSE for n in nodes}
    F[vss] = b.TRUE
    G = {n: b.var(n) for n in nodes if n not in (vcc, vss)}
    G[vcc] = b.TRUE
    G[vss] = b.FALSE
    for _ in range(len(nodes) + 1):
        changed = False
        for n in nodes:
            if n in (vcc, vss):
                continue
            acc = F[n]
            for g, other in touch[n]:
                if other in stop and other != q:
                    # conducting through a node that is itself driven: its value is the leaf
                    acc = b.OR(acc, b.AND(G.get(g, b.FALSE), b.NOT(G.get(other, b.FALSE))))
                    continue
                acc = b.OR(acc, b.AND(G.get(g, b.FALSE), F.get(other, b.FALSE)))
            if acc != F[n]:
                F[n] = acc
                changed = True
            if b.next_id > MAX_BDD:
                return None, None
        if not changed:
            break
    return b, F[q]


def main(prefix):
    p = nl.load_perfect6502()
    names = nl.load_v6502_names()
    nm = lambda i: names.get(i, ['n_%d' % i])[0]
    raw = np.fromfile(prefix + '.nodes', dtype=np.uint8)
    X = np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES][0::2].astype(np.uint8)
    touch = collections.defaultdict(list)
    for g, a, b in p['transistors']:
        touch[a].append((g, b))
        touch[b].append((g, a))

    from path_extract import collect
    _, done, _ = collect(prefix)
    have = {q for q, _ in done}
    missing = [q for q in range(NODES) if p['pullup'][q] and q not in have]
    print('path-enumerated: %d, remaining pull-up nodes: %d' % (len(have), len(missing)))

    ok, fail, big = 0, 0, 0
    new = []
    for q in missing:
        b, f = local_conduction(p, q, touch, stop=have)
        if b is None:
            big += 1
            continue
        sup = sorted(b.support(f))
        # quick sample check then full check
        good = True
        for k in range(0, X.shape[0], max(1, X.shape[0] // 400)):
            vals = {v: int(X[k, v]) for v in sup}
            if 1 - eval_bdd(b, f, vals) != X[k, q]:
                good = False
                break
        if not good:
            fail += 1
            if fail <= 6:
                print('  fail %4d %-18s support=%d bdd=%d' % (q, nm(q), len(sup), b.size(f)))
            continue
        if b.size(f) > 3000 or len(sup) > 32:
            big += 1
            continue
        ok += 1
        new.append((q, b, f, sup))
    print('symbolically resolved: %d, failed: %d, too big: %d' % (ok, fail, big))
    return new


def eval_bdd(b, root, values):
    n = root
    while n not in (b.FALSE, b.TRUE) and n in b.nodes:
        var, lo, hi = b.nodes[n]
        n = hi if values.get(var, 0) else lo
    return 1 if n == b.TRUE else 0


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'out/a20k')
