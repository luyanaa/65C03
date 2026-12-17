#!/usr/bin/env python3
"""analyze_ab_first.py -- where does the address path first leave the trace?

Reads the dump written by work/ab_probe.py (out/ab_probe.nd, one line per half
cycle: "<h> <ab bits> <1725 node bits>") and the golden switch-level dump
(out/m2.nodes, 216 bytes per record), and answers the bisection questions:

  1. the first half cycle in which each node differs, for the whole model
     (a *frontier*: nodes whose first bad half cycle is h, for small h);
  2. the same restricted to the address path and the two internal buses, with
     the model's and the trace's value in the half cycle before and at the
     divergence (that is the row of the report's table);
  3. for every divergent node, who owns it (latch / buf / cloud / resid / pad)
     and, for latches, the capture slot and the owner name from
     gen/latch_slot.csv + gen/latch_attr.csv.

usage:  python3 analyze_ab_first.py [maxhalf]
"""
import csv
import re
import sys

import ab_probe as A

FLAT, NQ = 'gen/nl6502_flat.v', 410


def owners():
    flat = open(FLAT).read()
    own = {int(a): b for a, b in re.findall(
        r'assign nd\[(\d+)\] = .*?;\s*// (latch|buf|cloud|pad|residual)', flat)}
    return own


def q_of_node():
    flat = open(FLAT).read()
    return {int(a): int(b) for a, b in re.findall(
        r'assign nd\[(\d+)\] = q\[(\d+)\];\s*// latch', flat)}


def slot_table():
    slot, name, role = {}, {}, {}
    for r in csv.DictReader(open('gen/latch_slot.csv')):
        slot[int(r['node'])] = int(r['slot'])
    for r in csv.DictReader(open('gen/latch_attr.csv')):
        name[int(r['node'])] = r['name']
        role[int(r['node'])] = r['role']
    return slot, name, role


FAMILIES = [
    ('AB pads', ['ab%d' % i for i in range(16)]),
    ('ADH latches', ['adh%d' % i for i in range(8)]),
    ('ADL latches', ['adl%d' % i for i in range(8)]),
    ('PCH latches', ['pch%d' % i for i in range(8)]),
    ('PCL latches', ['pcl%d' % i for i in range(8)]),
    ('SB  (ALU B)', ['sb%d' % i for i in range(8)]),
    ('IDB (data in)', ['idb%d' % i for i in range(8)]),
    ('ABH buf', ['abh%d' % i for i in range(8)]),
    ('ABL buf', ['abl%d' % i for i in range(8)]),
]


def main():
    maxh = int(sys.argv[1]) if len(sys.argv) > 1 else 12
    G = A.records()
    rows = [l.split() for l in open(A.ND) if l.strip()]
    model = {int(f[0]): f[2] for f in rows}
    nm = A.name_of()
    own = owners()
    qn = q_of_node()
    slot, lname, lrole = slot_table()

    # node number by (family, bit)
    byname = {}
    for n, v in nm.items():
        byname.setdefault(v, n)

    H = sorted(model)
    first = {}                      # node -> first divergent half
    for n in range(1725):
        for h in H:
            if h == 0:
                continue
            m = model[h][n]
            t = A.tbit(G[h], n) if h < len(G) else None
            if m not in '01' or int(m) != t:
                first[n] = h
                break

    # ---------------------------------------------------------------- frontier
    print('== first-bad-half frontier (all 1725 nodes, model vs out/m2.nodes)')
    for h in range(1, maxh + 1):
        ns = sorted([n for n, f in first.items() if f == h])
        if h > 6:
            print('  half %2d : %3d nodes first diverge%s'
                  % (h, len(ns), '' if ns else ' (none)'))
            continue
        print('  half %2d : %3d nodes%s' % (h, len(ns),
              '' if not ns else ' -> ' + ', '.join(
                  '%s(%d)' % (nm.get(n, '') or 'n_%d' % n, n) for n in ns[:14])
                  + (' ...' if len(ns) > 14 else '')))

    # ---------------------------------------------------------------- families
    print()
    print('== address path / bus families: first divergent half per bit')
    hdr = '%-13s' % 'family'
    for b in range(16):
        hdr += ' %3d' % b
    print(hdr)
    fam_first = {}
    for fam, names in FAMILIES:
        line = '%-13s' % fam
        for b, nname in enumerate(names):
            n = byname.get(nname)
            if n is None:
                line += '   -'
                continue
            f = first.get(n)
            fam_first[(fam, b)] = (n, f)
            line += ' %3s' % ('ok' if f is None else f)
        print(line)

    # ---------------------------------------------------------------- table rows
    print()
    print('== rows: half, node, name, owner/slot, model, trace, previous half')
    sel = sorted(((f, n) for (fam, b), (n, f) in fam_first.items() if f is not None),
                 key=lambda t: (t[0], t[1]))
    print('%-5s %-6s %-10s %-18s %-6s %-6s %s'
          % ('half', 'node', 'name', 'owner/slot', 'model', 'trace', 'model@h-1/trace@h-1'))
    for f, n in sel:
        slot_s = 'slot %d' % slot[n] if n in slot else (own.get(n, '?'))
        prev = model.get(f - 1)
        pm = prev[n] if prev else '?'
        pt = A.tbit(G[f - 1], n) if f - 1 < len(G) else '?'
        print('%-5d %-6d %-10s %-18s %-6s %-6s %s/%s'
              % (f, n, nm.get(n, ''), '%s %s' % (own.get(n, '?'), slot_s),
                 model[f][n], A.tbit(G[f], n), pm, pt))

    # ---------------------------------------------------------------- who pays
    print()
    print('== errors behind the AB divergence')
    behind = {n for n in (byname.get('abh%d' % i) for i in range(8))} | \
             {byname.get('abl%d' % i) for i in range(8)} | \
             {byname.get('ab%d' % i) for i in range(16)} | \
             {byname.get('adh%d' % i) for i in range(8)} | \
             {byname.get('adl%d' % i) for i in range(8)}
    behind = {n for n in behind if n is not None}
    print('  nodes in the AB/ADH/ADL/ABH/ABL set: %d' % len(behind))
    for label, pred in (('AB pads only', lambda n: nm.get(n, '').startswith('ab')
                         and nm.get(n, '')[2:].isdigit()),
                        ('ADH+ADL latches', lambda n: nm.get(n, '')[:3] in ('adh', 'adl')),
                        ('whole address path', lambda n: n in behind)):
        tot = 0
        for h in H:
            if h == 0:
                continue
            for n in range(1725):
                if not pred(n):
                    continue
                m = model[h][n]
                if m not in '01' or int(m) != A.tbit(G[h], n):
                    tot += 1
        print('  %-20s %6d of 15557 errors' % (label, tot))


if __name__ == '__main__':
    main()
