"""Classify the 156 pull-up nodes that path enumeration could not handle."""
import collections
import nl
from path_extract import collect
import sym_extract as S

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

cls = collections.Counter()
const1 = []
for q in missing:
    b, f = S.local_conduction(p, q, touch, stop=have)
    if b is None:
        cls['overflow'] += 1
        continue
    if f == b.FALSE:
        cls['constant 1'] += 1
        const1.append(q)
    elif b.size(f) <= 100:
        cls['small bdd (<=100)'] += 1
    elif b.size(f) <= 600:
        cls['medium bdd'] += 1
    else:
        cls['large bdd'] += 1
print('remaining pull-up nodes: %d' % len(missing))
for k, v in cls.most_common():
    print('   %-20s %d' % (k, v))
print('constant-1 examples:', [nm(q) for q in const1[:8]])
