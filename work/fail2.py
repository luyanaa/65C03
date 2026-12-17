"""Identify the two pull-up nodes that neither path enumeration nor BDD could solve."""
import collections
import nl
from path_extract import collect
from topo_extract import main as solve

p = nl.load_perfect6502()
names = nl.load_v6502_names()
nm = lambda i: names.get(i, ['n_%d' % i])[0]
_, done, _ = collect('out/a20k')
have = {q for q, _ in done}
new = solve('out/a20k')
got = have | {q for q, _, _, _ in new}
gone = [q for q in range(p['nodes']) if p['pullup'][q] and q not in got]
print('pull-up nodes without a function:', len(gone))
for q in gone:
    touch = [(g, a, b) for g, a, b in p['transistors'] if a == q or b == q]
    print('  node %4d %-18s deg=%d' % (q, nm(q), len(touch)))
    for g, a, b in touch[:12]:
        o = b if a == q else a
        print('     gate %-16s other %-16s pullup(other)=%d' % (nm(g), nm(o), p['pullup'][o]))
