"""Model the "pass" nodes: no static pull-up, not charge storage.

Their value is whatever the conducting path drags them to, so functionally

    q = (exists conducting path q -> vcc / a pull-up node)  AND  NOT (path q -> vss)

We learn the function from the trace with a greedy support search (gates nearby plus
the values of the adjacent nodes) and only accept it when the trace covers *every*
input combination of the support, so the emitted SOP is exact rather than fitted.
"""
import sys
import itertools
import collections
import numpy as np
import nl
from learn import local_support
from path_extract import collect

NODES = 1725
MAX_SUP = 5


def combos_seen(code, k):
    return len(set(code.tolist())), 1 << k


def main(prefix):
    p = nl.load_perfect6502()
    names = nl.load_v6502_names()
    nm = lambda i: names.get(i, ['n_%d' % i])[0]
    vcc, vss = p['vcc'], p['vss']

    fl = np.loadtxt(prefix + '.float', dtype=np.int64)
    state = set(int(i) for i in np.nonzero(fl[:, 2])[0])
    pull = set(q for q in range(p['nodes']) if p['pullup'][q])
    todo = [q for q in range(p['nodes']) if q not in pull and q not in state
            and q not in (vcc, vss)]

    raw = np.fromfile(prefix + '.nodes', dtype=np.uint8)
    X = np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES][0::2].astype(np.uint8)

    sup, gates, chan = local_support(p)

    exact, partial, failed = [], [], []
    for q in todo:
        cand = sorted((set(sup[q]) | set(chan[q])) - {q})
        cand = [c for c in cand if c not in (vcc, vss)][:12]
        S = []
        ok = False
        for _ in range(MAX_SUP):
            code = np.zeros(X.shape[0], dtype=np.int64)
            for c in S:
                code = (code << 1) | X[:, c]
            n = 1 << len(S)
            cnt = np.bincount(code, minlength=n)
            tot = np.bincount(code, weights=X[:, q], minlength=n)
            conflict = int(((tot > 0) & (tot < cnt)).sum())
            if conflict == 0 and len(S) > 0:
                ok = True
                break
            best, bestc = None, conflict
            for c in cand:
                if c in S:
                    continue
                code2 = (code << 1) | X[:, c]
                cnt2 = np.bincount(code2, minlength=n * 2)
                tot2 = np.bincount(code2, weights=X[:, q], minlength=n * 2)
                cf = int(((tot2 > 0) & (tot2 < cnt2)).sum())
                if cf < bestc:
                    best, bestc = c, cf
            if best is None:
                break
            S.append(best)
        if not ok:
            failed.append(q)
            continue
        code = np.zeros(X.shape[0], dtype=np.int64)
        for c in S:
            code = (code << 1) | X[:, c]
        seen, total = combos_seen(code, len(S))
        table = {}
        for cd, val in zip(code.tolist(), X[:, q].tolist()):
            table.setdefault(cd, val)
        rec = (q, S, table)
        (exact if seen == total else partial).append(rec)

    print('pass nodes: %d' % len(todo))
    print('  exact (all %d^k combos seen): %d' % (2, len(exact)))
    print('  function found but incomplete coverage: %d' % len(partial))
    print('  no function: %d' % len(failed))
    print('  support sizes:', dict(collections.Counter(len(S) for _, S, _ in exact + partial)))
    print('  examples:', [(nm(q), [nm(s) for s in S]) for q, S, _ in exact[:6]])
    return exact, partial, failed


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'out/a20k')
