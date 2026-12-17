"""Which state bits are 'varying' (no constant enable), by functional block?

This is the question that decides whether illegal-opcode fidelity forces more
extraction: undocumented opcodes reuse the datapath, and the unstable ones
(ANE/XAA, SHA/SHX/SHY, TAS, ARR) lean on the ALU internals.
"""
import csv
import collections
import re
import nl

p = nl.load_perfect6502()
names = nl.load_v6502_names()
nm = lambda i: names.get(i, ['n_%d' % i])[0]

state = {int(r['id']): r for r in csv.DictReader(open('gen/state_table.csv'))}
latch = {int(r['id']): r for r in csv.DictReader(open('gen/latch_table.csv'))}


def block(n):
    if re.match(r'^#?\(?A[x+]B\)?', n) or re.match(r'^#?A\.B', n) or n.startswith(('C0', 'C1', 'C2', 'C3', 'C4', 'C5', 'C6', 'C7')) \
       or n.startswith(('aluresult', '#aluresult', 'alub', 'alucout', 'notalu', '#alu', 'dasb', 'DA-', 'DA_', 'C78', 'DC78')):
        return 'ALU'
    if n.startswith(('ir', 'notir', 'irline', 'op-', 'x_op', 'T0', 'T1', 'T2', 'T3', 'T4', 'T5', 'T6', 't0', 't1', 't2', 't3', 't4', 't5', 't6', 'clock')):
        return 'decode/timing'
    if n.startswith(('ab', 'db', 'ADL', 'ADH', 'ABL', 'ABH', 'dl', 'dpc')):
        return 'bus/addr'
    if n.startswith(('a', 'x', 'y', 's', 'p')) and len(n) <= 3 and n[-1].isdigit():
        return 'register file'
    if n.startswith(('pcl', 'pch', 'pc')):
        return 'PC'
    return 'internal'


buckets = collections.defaultdict(lambda: collections.Counter())
for q, r in state.items():
    b = block(nm(q))
    if q in latch:
        buckets[b]['constant enable'] += 1
    elif r['phase'] == 'static':
        buckets[b]['never changed'] += 1
    else:
        buckets[b]['varying'] += 1

print('%-18s %10s %10s %10s' % ('block', 'const en', 'varying', 'static'))
for b, c in sorted(buckets.items(), key=lambda kv: -sum(kv[1].values())):
    print('%-18s %10d %10d %10d' % (b, c['constant enable'], c['varying'], c['never changed']))

alu = [q for q in state if block(nm(q)) == 'ALU']
print('\nALU state bits: %d, of which varying: %d'
      % (len(alu), sum(1 for q in alu if q not in latch and state[q]['phase'] != 'static')))
print('examples:', [nm(q) for q in alu][:12])
