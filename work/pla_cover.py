"""Coverage check: how many of the netlist's op*/x_op* nodes are in the extracted array?"""
import csv
import collections
import nl

p = nl.load_perfect6502()
names = nl.load_v6502_names()

byname = collections.defaultdict(list)
for i, v in names.items():
    for x in v:
        byname[x.lstrip('#~')].append(i)

allop = sorted(set(i for n, ids in byname.items()
                   if n.startswith(('op', 'x_op')) for i in ids))
pla = {int(r['id']) for r in csv.DictReader(open('gen/pla_table.csv'))}
print('netlist nodes named op*/x_op*: %d' % len(allop))
print('of those, in the extracted NOR array: %d' % len(set(allop) & pla))
missing = sorted(set(allop) - pla)
print('not extracted: %d' % len(missing))
for i in missing[:15]:
    print('   %4d %s pullup=%d' % (i, names.get(i, ['n_%d' % i])[0], p['pullup'][i]))
print('array lines that are not op*/x_op* named:',
      sorted({r['name'] for r in csv.DictReader(open('gen/pla_table.csv'))
              if not r['name'].startswith(('op', 'x_op'))})[:8])
