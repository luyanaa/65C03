"""M3 stats: structure, sharing and coverage of the extracted decode array."""
import csv
import collections
import numpy as np
import nl

NODES = 1725

p = nl.load_perfect6502()
names = nl.load_v6502_names()
nm = lambda i: names.get(i, ['n_%d' % i])[0]

rows = list(csv.DictReader(open('gen/pla_table.csv')))
print('lines: %d, literals in array: %d'
      % (len(rows), sum(int(r['n_literals']) for r in rows)))

fanin = collections.Counter(int(r['n_literals']) for r in rows)
print('fan-in histogram (literals per line):', dict(sorted(fanin.items())))

fanout = collections.Counter()
for r in rows:
    for l in r['literals'].split(' | '):
        fanout[l] += 1
print('literal fan-out (top 12):')
for l, c in fanout.most_common(12):
    print('   %-14s %3d lines' % (l, c))

tsplit = collections.Counter()
for r in rows:
    for l in r['literals'].split(' | '):
        if l in ('t0', 't1', 't2', 't3', 't4', 't5', 't6'):
            tsplit[l] += 1
print('lines gated by each T state:', dict(sorted(tsplit.items())))

raw = np.fromfile('out/a20k.nodes', dtype=np.uint8)
X = np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES][0::2]
asserted = sum(1 for r in rows if X[:, int(r['id'])].any())
print('lines asserted at least once in 20k cycles: %d / %d' % (asserted, len(rows)))
never = [r['name'] for r in rows if not X[:, int(r['id'])].any()]
print('never asserted:', never)

byid = {}
for row in csv.DictReader(open('gen/name_table.csv')):
    byid[row['name']] = int(row['id'])
import re as _re
def lit_id(l):
    if l in byid:
        return byid[l]
    m = _re.match(r'^n_?(\d+)$', l)
    if m:
        return int(m.group(1))
    raise KeyError(l)
lits = sorted({int(l) for r in rows for l in r['literal_ids'].split()})
vec = np.zeros(X.shape[0], dtype=np.int64)
for l in lits:
    vec = (vec << 1) | X[:, l]
print('distinct literal vectors in 20k cycles: %d (space 2^%d)' % (len(set(vec.tolist())), len(lits)))

# a classic sanity check on a well-known line
for r in rows:
    if r['name'] in ('op-T0-acc', 'op-T2-abs'):
        print('%s = ~(%s)' % (r['name'], ' | '.join(r['literals'].split(' | '))))
