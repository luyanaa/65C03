#!/usr/bin/env python3
"""pla_literals.py -- recover the 29 PLA literals from gen/pla_table.csv.

The decode array is `y[i] = ~(lit[a] | lit[b] | ...)`: 122 lines over 29 shared
literals, and a literal is a product of IR bits / T-state / clock names, e.g.
    op-T5-rts: notir6 | t5 | irline3 | ir4 | ir7 | ir2 | notir5 | ir3
`gen/pla.v` exposes `lit[28:0]` but nothing drives it, so the literal -> netlist
mapping has to be recovered here before a new decode line (e.g. STZ 0x64) can be
added.

A literal is identified by its *name* (the set of terms is the same everywhere it
is used); we collect the distinct names, resolve each to node numbers through
name_table.csv, and write gen/pla_literals.csv + a SOP per literal.
"""
import csv
import re
from collections import Counter, defaultdict

tab = list(csv.DictReader(open('gen/pla_table.csv')))
print('decode lines: %d' % len(tab))

nm = {}
for line in open('gen/name_table.csv'):
    p = line.strip().split(',')
    if len(p) > 1 and p[0].isdigit():
        nm[int(p[0])] = p[1]
by_name = defaultdict(list)
for n, s in nm.items():
    by_name[s].append(n)

# every term that appears in any line, and the line ids it appears in
term_lines = defaultdict(set)
for r in tab:
    for t in (x.strip() for x in r['literals'].split('|')):
        term_lines[t].add(int(r['id']))

print('distinct terms: %d' % len(term_lines))
tr = Counter(split for t in term_lines for split in [None])
# group terms by the IR/timing family they belong to
fam = Counter()
for t in term_lines:
    m = re.match(r'(not)?(ir\d|t\d|clock\d|irline\d)', t)
    fam[m.group(0) if m else t] += 1
print('families:', ', '.join('%s(%d)' % kv for kv in fam.most_common(8)))

# the literal index in pla.v is the *set of terms* -- rebuild it from pla.v so we
# stay aligned with the emitted module rather than guessing an order
src = open('gen/pla.v').read()
rows = []
for m in re.finditer(r'assign y\[(\d+)\] = ~\((.*?)\);\s*// (\S+)', src):
    idx, body, name = int(m.group(1)), m.group(2), m.group(3)
    lits = [int(x) for x in re.findall(r'lit\[(\d+)\]', body)]
    rows.append((idx, name, lits))
nlit = 1 + max(l for _, _, ls in rows for l in ls)
print('pla.v: %d lines, %d literals used' % (len(rows), nlit))

# a literal index carries the term set that all of its lines agree on
lit_terms = {}
for idx, name, ls in rows:
    rec = next((r for r in tab if r['name'] == name), None)
    if rec is None:
        continue
    terms = [x.strip() for x in rec['literals'].split('|')]
    if len(terms) != len(ls):
        print('  !! %s: %d terms vs %d literals' % (name, len(terms), len(ls)))
        continue
    for l, t in zip(ls, terms):
        lit_terms.setdefault(l, set()).add(t)

out = []
for l in sorted(lit_terms):
    variants = lit_terms[l]
    terms = sorted(variants)[0] if len(variants) == 1 else None
    nodes = [by_name.get(t, [None])[0] for t in (terms.split('|') if terms else [])]
    out.append((l, terms if terms else 'AMBIGUOUS(%d variants)' % len(variants),
                ' '.join(str(n) if n is not None else '?' for n in nodes)))

with open('gen/pla_literals.csv', 'w') as f:
    f.write('literal,terms,node_ids\n')
    for l, t, n in out:
        f.write('%d,"%s","%s"\n' % (l, t, n))
print('%-4s %-44s %s' % ('lit', 'terms', 'nodes'))
for l, t, n in out[:14]:
    print('%-4d %-44s %s' % (l, t[:44], n[:26]))
print('-> gen/pla_literals.csv (%d literals)' % len(out))
