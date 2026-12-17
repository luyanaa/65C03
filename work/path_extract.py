"""Exact pull-down extraction by path enumeration.

For a node q with a static pull-up,  q = 1  iff no conducting path from q to vss
exists.  A conducting path is a set of transistors that are all on, so

    q = ~ ( OR over all simple paths q->vss of ( AND of the gates on that path ) )

This is exact for *any* network -- series-parallel, shared internal nodes, stacks,
bridges -- because it enumerates the actual paths instead of trying to reduce the
network.  Terms that contain another term are absorbed (OR redundancy).

Every extracted function is then verified against the simulation trace.
"""
import sys
import collections
import numpy as np
import nl

NODES = 1725
MAX_PATHS = 20000
MAX_DEPTH = 11


def paths_to_vss(q, touch, vss, vcc):
    out = []
    stack = [(q, frozenset(), frozenset([q]))]

    def walk(node, term, seen, depth):
        if len(out) >= MAX_PATHS or depth > MAX_DEPTH:
            return
        for g, other in touch[node]:
            if g == vss:            # gate tied low: never conducts
                continue
            t2 = term if g == vcc else (term | {g})
            if other == vss:
                out.append(t2)
                continue
            if other in seen:
                continue
            walk(other, t2, seen | {other}, depth + 1)

    walk(q, frozenset(), frozenset([q]), 0)
    return out


def absorb(terms):
    ts = sorted(set(terms), key=len)
    keep = []
    for t in ts:
        if not any(k <= t for k in keep):
            keep.append(t)
    return keep


def collect(prefix):
    """Return (trace, [(node, terms, support)]) for every verified pull-up node."""
    return _collect(prefix, verbose=False)


def main(prefix):
    return _collect(prefix, verbose=True)[1]


def _collect(prefix, verbose=True):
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

    ok, fail, overflow, noflow = 0, 0, 0, 0
    reasons = collections.Counter()
    done = []
    for q in range(NODES):
        if not p['pullup'][q]:
            continue
        terms = paths_to_vss(q, touch, vss, vcc)
        if not terms:
            noflow += 1
            continue
        if len(terms) >= MAX_PATHS:
            overflow += 1
            reasons['paths'] += 1
            continue
        terms = absorb(terms)
        support = sorted(set().union(*terms)) if terms else []
        if len(support) > 16 or len(terms) > 512:
            overflow += 1
            reasons['support' if len(support) > 16 else 'terms'] += 1
            continue
        val = {k: X[:, k] for k in support}
        res = np.zeros(X.shape[0], dtype=np.uint8)
        for t in terms:
            prod = np.ones(X.shape[0], dtype=np.uint8)
            for g in t:
                prod &= val[g]
            res |= prod
        pred = 1 - res
        if np.array_equal(pred, X[:, q]):
            ok += 1
            done.append((q, terms))
        else:
            fail += 1
            if fail <= 5:
                print('  fail node %4d %-18s terms=%d support=%d mism=%d'
                      % (q, nm(q), len(terms), len(support), int((pred != X[:, q]).sum())))
    if not verbose:
        return X, done, p
    print('pull-up nodes: %d' % sum(1 for v in p['pullup'] if v))
    print('verified by path enumeration: %d' % ok)
    print('failed: %d, too complex: %d, no path to vss: %d' % (fail, overflow, noflow))
    print('overflow reasons:', dict(reasons))
    return X, done, p


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'out/a20k')
