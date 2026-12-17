"""What are the nodes that are neither a pull-up node nor a charge-storage node?"""
import collections
import numpy as np
import nl

p = nl.load_perfect6502()
names = nl.load_v6502_names()
nm = lambda i: names.get(i, ['n_%d' % i])[0]
fl = np.loadtxt('out/a20k.float', dtype=np.int64)
state = set(int(i) for i in np.nonzero(fl[:, 2])[0])
pull = set(q for q in range(p['nodes']) if p['pullup'][q])
rest = [q for q in range(p['nodes']) if q not in pull and q not in state
        and q not in (p['vcc'], p['vss'])]
print('neither pull-up nor charge-storage: %d' % len(rest))
named = [q for q in rest if q in names]
print('  with a visual6502 name: %d' % len(named))
print('  sample:', [(q, nm(q)) for q in (named or rest)[:16]])
deg = collections.Counter()
touch = collections.defaultdict(int)
for g, a, b in p['transistors']:
    touch[a] += 1
    touch[b] += 1
print('  channel degree histogram:', dict(sorted(collections.Counter(touch[q] for q in rest).items())))
