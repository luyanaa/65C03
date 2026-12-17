"""M3 step 1: survey the decode PLA in the netlist.

The 6502 decode is a NOR-NOR PLA: first level produces the complemented literals
(notir0..7, clock1/2, ...), second level NORs a set of them into one output line
per (opcode x timing) combination.  Here we find those output nodes and check how
many have a clean series-parallel pull-down (i.e. are a pure product-term NOR).
"""
import re
import sys
import collections
import numpy as np
import nl
from sp_extract import Net, lits, size

NODES = 1725


def terms_of(e):
    """Flatten an expression into a list of literal-frozensets, or None if the
    expression is not a pure OR-of-ANDs (i.e. not a PLA product term)."""
    def conj(x):
        if x[0] == 'lit':
            return {x[1]}
        if x[0] == 'and':
            a, b = conj(x[1]), conj(x[2])
            return None if a is None or b is None else a | b
        return None

    def disj(x):
        if x[0] == 'lit':
            return [{x[1]}]
        if x[0] == 'or':
            a, b = disj(x[1]), disj(x[2])
            return None if a is None or b is None else a + b
        c = conj(x)
        return None if c is None else [c]

    return disj(e)


def main(prefix):
    p = nl.load_perfect6502()
    names = nl.load_v6502_names()
    net = Net(p)
    nm = lambda i: names.get(i, ['n_%d' % i])[0]

    hexpr = []
    for t in range(NODES):
        if not p['pullup'][t]:
            continue
        internal = [m for g, m in net.touch[t] if m not in (net.vcc, net.vss)]
        if not all(len(net.touch[m]) <= 2 for m in internal):
            continue
        e = net.sp(t, net.vss, {t})
        if e is None:
            continue
        if len(lits(e)) > 14 or size(e) > 30:
            continue
        hexpr.append((t, e))

    def is_pla(name):
        n = name.lstrip('#~')
        return bool(re.match(r'^(op|x_op|T\d)', n)) or n.startswith('op-') or n.startswith('op_')

    pla = [(t, e) for t, e in hexpr if is_pla(nm(t))]
    print('clean static gates: %d ; PLA-like nodes among them: %d' % (len(hexpr), len(pla)))
    simple = [(t, e) for t, e in pla if terms_of(e) is not None]
    print('pure product-term (OR of ANDs): %d ; complex: %d' % (len(simple), len(pla) - len(simple)))

    nterms = [len(terms_of(e)) for t, e in simple]
    print('terms per output: median %d, max %d, total %d'
          % (int(np.median(nterms)), max(nterms), sum(nterms)))
    litcount = collections.Counter()
    for t, e in simple:
        for term in terms_of(e):
            for l in term:
                litcount[l] += 1
    print('distinct literals used: %d' % len(litcount))
    print('most used literals:')
    for l, c in litcount.most_common(12):
        print('   %-18s used in %d terms' % (nm(l), c))
    single = sum(1 for t, e in simple if len(terms_of(e)) == 1)
    print('outputs with a single term (pure AND): %d' % single)


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'out/a20k')
