import sys, collections
import nl
from path_extract import collect
from sym_extract import local_conduction
from bdd import BDD

p = nl.load_perfect6502()
names = nl.load_v6502_names()
nm = lambda i: names.get(i, ['n_%d' % i])[0]
touch = collections.defaultdict(list)
for g, a, b in p['transistors']:
    touch[a].append((g, b))
    touch[b].append((g, a))

_, done, _ = collect('out/a20k')
have = {q for q, _ in done}
missing = [q for q in range(p['nodes']) if p['pullup'][q] and q not in have]
print('missing:', len(missing))
for q in missing[:6]:
    b, f = local_conduction(p, q, touch, stop=have)
    if b is None:
        print('  %4d %-18s BDD overflow' % (q, nm(q)))
    else:
        print('  %4d %-18s bdd=%4d support=%d' % (q, nm(q), b.size(f), len(b.support(f))))
