#!/usr/bin/env python3
"""latch_attr.py -- which register / port does each of the 410 latches belong to?

Name-first, then behaviour: the netlist only names a minority of nodes, but the ones it
does name are exactly the architectural ones (adh*/adl*/pcl*/pch*/ABH*/ABL*/sb*/idb*/ab*/
p*/x*/y*/s*/aluresult*).  Everything left over is classified by its enable signature in
gen/latch_table.csv (the `enable` column is the pass-gate expression we extracted), which
is what a register's write condition looks like.

Output: gen/latch_attr.csv (q_index,node,name,role,slot,class,enable)
"""
import csv
import re
from collections import Counter, defaultdict

nm = {}
for line in open('gen/name_table.csv'):
    p = line.strip().split(',')
    if len(p) > 1 and p[0].isdigit():
        nm[int(p[0])] = p[1]
slot = {int(r['q_index']): r['slot'] for r in csv.DictReader(open('gen/latch_slot.csv'))}
cls = {int(r['q_index']): r['class'] for r in csv.DictReader(open('gen/latch_rule_class.csv'))}
en = {int(r['id']): r['enable'] for r in csv.DictReader(open('gen/latch_table.csv'))}

ROLE = [
    (r'adh\d', 'PCH/ADH'), (r'ABH\d', 'PCH/ADH'),
    (r'(adl|pcl)\d', 'PCL/ADL'), (r'ABL\d', 'PCL/ADL'),
    (r'pch\d', 'PCH/ADH'),
    (r'sb\d', 'SB (ALU B)'), (r'idb\d', 'IDB (data in)'), (r'ab\d', 'AB (addr out)'),
    (r'notir', 'IR'), (r'ir\d', 'IR'),
    (r'aluresult', 'ALU result'), (r'x\d', 'X'), (r'y\d', 'Y'), (r'a\d', 'A'),
    (r's\d$', 'S'), (r'p\d$', 'P (flags)'),
    (r'dp', 'decode/control'), (r'pipe', 'pipeline/control'),
    (r'notdor', 'control'), (r'q_cclk', 'control'), (r'q_cp1', 'control'),
]

def role(q, node):
    s = nm.get(node, '')
    for pat, name in ROLE:
        if re.match(pat, s):
            return name
    # behavioural fallback: a latch whose enable is a single control line is internal
    e = en.get(q, '')
    if len(e) < 24:
        return 'internal (single gate)'
    return 'internal (control cloud)'

rows = []
for q in sorted(slot):
    node = None
    for k, v in nm.items():
        pass
    rows.append(q)

# q_index -> node comes from the flat core's q[] map
import re as _re
qn = [n for _q, n in sorted((int(b), int(a)) for a, b in
      _re.findall(r'assign nd\[(\d+)\] = q\[(\d+)\];\s*// latch', open('gen/nl6502_flat.v').read()))]
rows = [(q, qn[q], role(q, qn[q]), slot[q], cls.get(q, '?'), en.get(q, '')) for q in range(410)]

with open('gen/latch_attr.csv', 'w') as f:
    f.write('q_index,node,name,role,slot,class,enable\n')
    for q, node, r, s, c, e in rows:
        f.write('%d,%d,%s,%s,%s,%s,"%s"\n' % (q, node, nm.get(node, ''), r, s, c, e.replace('"', "'")))

by = defaultdict(list)
for q, node, r, s, c, e in rows:
    by[r].append(q)
print('%-22s %6s %8s %s' % ('role', 'bits', 'complete', 'slots'))
for r, qs in sorted(by.items(), key=lambda x: -len(x[1])):
    sl = Counter(slot[q] for q in qs)
    print('%-22s %6d %8s %s' % (r, len(qs), '8/8' if len(qs) == 8 else '-',
                                ' '.join('%s:%d' % kv for kv in sorted(sl.items()))))
print('total %d latches, %d roles -> gen/latch_attr.csv' % (len(rows), len(by)))
