"""Extract the Boolean function of a node from trace data and test it against a
textbook 6502 RTL equation."""
import sys
import itertools
import numpy as np
import nl

NODES = 1725


def load(prefix):
    p = nl.load_perfect6502()
    names = nl.load_v6502_names()
    raw = np.fromfile(prefix + '.nodes', dtype=np.uint8)
    X = np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES][0::2].astype(np.uint8)
    return p, names, X


def support_of(p, t):
    gates, chan = set(), set()
    for g, a, b in p['transistors']:
        if a == t or b == t:
            gates.add(g)
        if a == t:
            chan.add(b)
        if b == t:
            chan.add(a)
    s = set(g for g in gates if g not in (p['vcc'], p['vss']))
    for m in chan:
        if m in (p['vcc'], p['vss']):
            continue
        for g, a, b in p['transistors']:
            if a == m or b == m:
                if g not in (p['vcc'], p['vss']):
                    s.add(g)
        s.add(m) if m != t else None
    s.discard(t)
    return sorted(s)


def table(X, ids):
    code = np.zeros(X.shape[0], dtype=np.int64)
    for k in ids:
        code = (code << 1) | X[:, k]
    return code


def main(prefix, node_name):
    p, names, X = load(prefix)
    byname = {v[0].lstrip('#~'): k for k, v in names.items()}
    t = byname[node_name]
    s = support_of(p, t)
    code = table(X, s)
    out = X[:, t]
    rows = {}
    for c, o in zip(code, out):
        rows.setdefault(int(c), set()).add(int(o))
    inconsistent = {c: v for c, v in rows.items() if len(v) > 1}
    print('node %d (%s) support=%s' % (t, node_name, [names.get(k, ['n_%d' % k])[0] for k in s]))
    print('  observed input combinations: %d, inconsistent: %d' % (len(rows), len(inconsistent)))
    # print truth table over the support (only for <=4 inputs)
    if len(s) <= 4:
        print('  truth table (in order %s):' % [names.get(k, ['n_%d' % k])[0] for k in s])
        for bits in itertools.product([0, 1], repeat=len(s)):
            c = 0
            for b in bits:
                c = (c << 1) | b
            print('    %s -> %s' % (''.join(map(str, bits)), sorted(rows.get(c, {'-'}))))
    return t, s, rows


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'out/a20k',
         sys.argv[2] if len(sys.argv) > 2 else 'C01')
