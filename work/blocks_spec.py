#!/usr/bin/env python3
"""blocks_spec.py -- node -> functional block map, following the 6502 block diagram
(https://davidmjc.github.io/6502/bd.svg: PLA / timing / ALU+shifter / registers /
address drivers / data-bus pads).

Outputs gen/blocks.csv (node, block, name) and prints the interface sizes: for every
block, how many nodes it drives (its outputs) and how many foreign nodes its equations
read (its boundary inputs).  The numbers are what a per-block module needs as ports.
"""
import re
from collections import Counter, defaultdict

NB = 1725

def load_names():
    nm = {}
    for line in open('gen/name_table.csv'):
        p = line.strip().split(',')
        if len(p) > 1 and p[0].isdigit():
            nm[int(p[0])] = p[1]
    return nm

def load_deps():
    """node -> set of nodes its (flat) equation reads; plus the owner kind."""
    flat = open('gen/nl6502_flat.v').read()
    deps, kind = {}, {}
    for m in re.finditer(r'assign nd\[(\d+)\] = (.*?);\s*// ?(\S*)', flat):
        n, rhs, tail = int(m.group(1)), m.group(2), m.group(3)
        if rhs.startswith('q['): k = 'latch'
        elif rhs.startswith('resid_in'): k = 'residual'
        elif rhs.startswith('do_dn'): k = 'pad'
        elif tail in ('vss', 'vcc'): k = 'rail'
        elif rhs.startswith('loop_q'): k = 'dyn'
        elif tail == 'buf': k = 'buf'
        else: k = 'comb'
        kind[n] = k
        deps[n] = {int(x) for x in re.findall(r'v\[(\d+)\]', rhs)}
    return deps, kind

def block_of(n, nm, dyn):
    """Explicit rule table -- the block a node belongs to in the diagram."""
    s = nm.get(n, '')
    if n in dyn or s in ('cclk', 'cp1', 'dpc7_SS'):      return 'timing'
    if re.match(r'(notir|ir\d|_?ir$)', s):               return 'decode.ir'
    if re.match(r'(adh|ABH)', s):                        return 'reg.adh'
    if re.match(r'(adl|ABL|pcl)', s):                    return 'reg.adl'
    if re.match(r'pch', s):                              return 'reg.pch'
    if re.match(r'sb', s):                               return 'bus.sb'
    if re.match(r'(idb|db)\d', s):                       return 'bus.idb'
    if re.match(r'ab\d', s):                             return 'pad.ab'
    if re.match(r'(x\d|y\d|a\d)', s):                    return 'reg.xy'
    if re.match(r'(alu|adc|sbc|C3\d|C1\d)', s):          return 'alu'
    if re.match(r'(dpc|dp)', s):                         return 'decode.pla'
    if re.match(r'(pipe|tstate|T\d)', s):                return 'timing'
    return 'ctrl'

dyn = {int(r.split(',')[0]) for r in open('gen/loop_rule.csv').read().split()[1:]}
nm = load_names()
deps, kind = load_deps()

blk = {n: block_of(n, nm, dyn) for n in range(NB)}
drv = {n: blk[n] for n in deps}                      # nodes with an equation
out = Counter(drv.values())
bnd = defaultdict(set)
for n, d in deps.items():
    for x in d:
        if blk.get(x) != drv[n]:
            bnd[drv[n]].add(x)

with open('gen/blocks.csv', 'w') as f:
    f.write('node,block,name,kind\n')
    for n in range(NB):
        f.write('%d,%s,%s,%s\n' % (n, blk[n], nm.get(n, ''), kind.get(n, 'input')))

print('%-12s %6s %6s %6s %8s' % ('block', 'nodes', 'driven', 'inputs', 'latches'))
tot = inp = 0
for b, k in sorted(out.items(), key=lambda x: -x[1]):
    lat = sum(1 for n in deps if drv[n] == b and kind[n] == 'latch')
    print('%-12s %6d %6d %6d %8d' % (b, sum(1 for n in range(NB) if blk[n] == b),
                                     k, len(bnd[b]), lat))
    tot += k; inp += len(bnd[b])
print('blocks %d, driven %d, boundary bits total %d -> gen/blocks.csv'
      % (len(out), tot, inp))
