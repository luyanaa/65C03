"""Stage 3 of the mapping pipeline: series-parallel gate extraction from the
transistor graph, then verification of every extracted expression against
simulation traces (out/a20k.nodes).

For an NMOS node t with a static pull-up, the value is NOT(pull-down path
expression).  Only "clean" gates are extracted: internal network nodes must be
private (2 terminals, no pull-up), else the structure is pass-transistor /
ratio logic and is skipped rather than mis-modelled.
"""
import sys
import numpy as np
import nl

NODES = 1725


class Net:
    def __init__(self, p):
        self.p = p
        self.vcc, self.vss = p['vcc'], p['vss']
        self.touch = [[] for _ in range(NODES)]
        for g, a, b in p['transistors']:
            self.touch[a].append((g, b))
            self.touch[b].append((g, a))

    def sp(self, node, target, visited, depth=0):
        if depth > 6:
            return None
        opts = []
        for g, other in self.touch[node]:
            if other == target:
                opts.append(('lit', g))
            elif other in visited:
                return None
            else:
                sub = self.sp(other, target, visited | {other}, depth + 1)
                if sub is None:
                    return None
                opts.append(('and', ('lit', g), sub))
        if not opts:
            return None
        e = opts[0]
        for o in opts[1:]:
            e = ('or', e, o)
        return e


def ev(e, val):
    if e[0] == 'lit':
        return val[e[1]]
    a, b = ev(e[1], val), ev(e[2], val)
    return (a & b) if e[0] == 'and' else (a | b)


def lits(e, out=None):
    out = set() if out is None else out
    if e[0] == 'lit':
        out.add(e[1])
    else:
        lits(e[1], out); lits(e[2], out)
    return out


def size(e):
    return 1 if e[0] == 'lit' else 1 + size(e[1]) + size(e[2])


def main(prefix):
    p = nl.load_perfect6502()
    net = Net(p)
    raw = np.fromfile(prefix + '.nodes', dtype=np.uint8)
    X = np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES][0::2].astype(np.uint8)

    ok = bad = skipped = 0
    sizes, sups, fails = [], [], []
    for t in range(NODES):
        if not p['pullup'][t]:
            continue
        internal = [m for g, m in net.touch[t] if m not in (net.vcc, net.vss)]
        if not all(len(net.touch[m]) <= 2 for m in internal):
            skipped += 1
            continue
        e = net.sp(t, net.vss, {t})
        if e is None:
            skipped += 1
            continue
        s = sorted(lits(e))
        if len(s) > 12 or size(e) > 24:
            skipped += 1
            continue
        val = {k: X[:, k] for k in s}
        pred = 1 - ev(e, val)
        if np.array_equal(pred, X[:, t]):
            ok += 1; sizes.append(size(e)); sups.append(len(s))
        else:
            bad += 1
            if len(fails) < 8:
                fails.append((t, s, int((pred != X[:, t]).sum())))
    print('clean series-parallel static gates: %d verified, %d failed, %d skipped'
          % (ok, bad, skipped))
    if sizes:
        print('  expression size median %d / max %d, inputs median %d'
              % (int(np.median(sizes)), max(sizes), int(np.median(sups))))
    for f in fails:
        print('  failed node %d support %s mismatching samples %d' % f)


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'out/a20k')
