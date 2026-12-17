#!/usr/bin/env python3
"""slice_attr.py -- find the A/X/Y/S vertical slices by symmetry, not by name.

The 6502 stores A/X/Y/S as 8 vertical slices of 4 cells each; those 32 latches carry no
names.  What they do carry is *symmetry*: the 8 columns have the same data path and the
same fan-out signature, and the 4 cells of a column differ only in the register-select
term of their enable.  So we group the unattributed latches by

    (capture slot, |en support|, fan-out, |d support|)

and a class with exactly 8 or 4 members is a slice/row candidate.

Output: gen/slice_attr.csv (q_index, node, slot, en_sup, d_sup, fanout, group)
"""
import contextlib
import csv
import io
import re
from collections import Counter, defaultdict

with contextlib.redirect_stdout(io.StringIO()):
    import gen_seq as G

nm = {}
for line in open('gen/name_table.csv'):
    p = line.strip().split(',')
    if len(p) > 1 and p[0].isdigit():
        nm[int(p[0])] = p[1]
slot = {int(r['q_index']): int(r['slot']) for r in csv.DictReader(open('gen/latch_slot.csv'))}
attr = {int(r['q_index']): r['role'] for r in csv.DictReader(open('gen/latch_attr.csv'))}

fan = Counter()
for k, ds in G.deps.items():
    for d in ds:
        m = re.match(r'(?:en|dn|up|D)(\d+)$', d[1:]) if d[0] == 'W' else None
        if d[0] == 'W' and m:
            fan[int(m.group(1))] += 1

rows = []
for q in range(410):
    if attr.get(q, '').startswith(('internal', 'control', 'pipeline', 'decode')):
        en = G.item.get('Wen%d' % q, '')
        dn = G.item.get('D%d' % q, '')
        sup = lambda t: {int(x) for x in re.findall(r'v\[(\d+)\]', t)}
        rows.append((q, G.q_map[q], slot[q], len(sup(en)), len(sup(dn)), fan.get(q, 0)))

groups = defaultdict(list)
for r in rows:
    groups[(r[2], r[3], r[4], max(1, min(r[5], 8)))].append(r)

with open('gen/slice_attr.csv', 'w') as f:
    f.write('q_index,node,name,slot,en_sup,d_sup,fanout,group\n')
    for gi, ((s, e, d, fn), rs) in enumerate(sorted(groups.items(), key=lambda x: -len(x[1]))):
        for r in rs:
            f.write('%d,%d,%s,%d,%d,%d,%d,g%d_%d_%d_%d\n'
                    % (r[0], r[1], nm.get(r[1], ''), r[2], r[3], r[4], r[5], s, e, d, fn))

print('%-6s %5s %5s %4s %5s %-28s' % ('group', 'bits', 'slot', 'enS', 'fan', 'names'))
for gi, ((s, e, d, fn), rs) in enumerate(sorted(groups.items(), key=lambda x: -len(x[1]))[:8]):
    print('%-6s %5d %5d %4d %5d %s' % ('g%d' % gi, len(rs), s, e, fn,
          ' '.join(nm.get(r[1], '')[:9] for r in rs[:6])))
print('unattributed latches %d -> gen/slice_attr.csv (classes: %d)' % (len(rows), len(groups)))
