#!/usr/bin/env python3
"""l1_ab_fam.py -- where the free-ruler errors sit, per family, for several models.

Reads the per-half-cycle full node dumps that work/ab_probe.py writes through
work/l1_probe.py (/tmp/ab_<tag>.nd: "<h> <16 ab bits> <1725 node bits>") and
counts, per family, how many of the 1527 compared node samples are wrong.

The families are derived, not typed:

    pads        the 16 ab pads            (gen/nl6502_flat.v: assign ab[i] = nd[n])
    latches     ABL0..7 / ABH0..7         (gen/name_table.csv, the chain storage)
    partners    the node each of them reaches through its cclk pass gate
                                          (netlist: same walk as gen_l1_ab_group.py)
    buffers     abh0..7 / abl0..7         (gen/name_table.csv)
    bus         the 32 L1_BUS nodes       (gen/l1_group.csv)
    rest        every other compared node

usage: python3 l1_ab_fam.py TAG:NDPATH [TAG:NDPATH ...] [--gold out/m2.nodes]
"""
import csv
import sys
from collections import defaultdict

from gen_l1_group import netlist

GOLD = 'out/m2.nodes'
NODES = 1725


def parse():
    gold = GOLD
    items = []
    a = sys.argv[1:]
    i = 0
    while i < len(a):
        if a[i] == '--gold':
            gold, i = a[i + 1], i + 2
            continue
        tag, _, path = a[i].partition(':')
        items.append((tag, path))
        i += 1
    return items, gold


def main():
    items, gold = parse()
    p, names, touch = netlist()
    name_id = {v: k for k, v in names.items()}
    VCC, VSS = p['vcc'], p['vss']
    flat = open('gen/nl6502_flat.v').read()

    # ---- families, derived
    import re
    pad_node = {int(n) for n in re.findall(r'assign ab\[\d+\] = nd\[(\d+)\];', flat)}
    latch = {name_id['%s%d' % (q, b)] for q in ('ABL', 'ABH') for b in range(8)}
    CCLK = name_id['cclk']
    partner = set()
    for n in sorted(latch):
        for g, o in touch[n]:
            if g == CCLK and o not in (VCC, VSS):
                partner.add(o)
    buffer_ = {name_id['%s%d' % (q, b)] for q in ('abh', 'abl') for b in range(8)}
    bus = {int(r['node']) for r in csv.DictReader(open('gen/l1_group.csv'))}
    fam = {}
    for n in pad_node:
        fam[n] = 'pads'
    for n in latch:
        fam[n] = 'latches'
    for n in partner:
        fam.setdefault(n, 'partners')
    for n in buffer_:
        fam.setdefault(n, 'buffers')
    for n in bus:
        fam.setdefault(n, 'bus')

    # ---- the compare set of the free ruler: exactly ab_probe's definition
    import ab_probe as A
    prod = A.produced_nodes()
    pins = set(A.pin_nodes())
    G = A.records(gold)

    order = ['pads', 'latches', 'partners', 'buffers', 'bus', 'rest']
    print('%-6s %s' % ('tag', ' '.join('%10s' % f for f in order)))
    tot = {}
    for tag, path in items:
        err = {f: 0 for f in order}
        nh = 0
        for line in open(path):
            f = line.split()
            if len(f) < 3:
                continue
            h = int(f[0])
            bits = f[-1]
            if len(bits) != NODES or h == 0 or h >= len(G):
                continue
            nh += 1
            g = G[h]
            for n in prod:
                if n in pins:
                    continue
                if A.mbit(bits, n) != A.tbit(g, n):
                    err[fam.get(n, 'rest')] += 1
        tot[tag] = (err, None, nh)
        print('%-6s %s   (%d halves, %d samples)' % (
            tag, ' '.join('%10d' % err[f] for f in order), nh,
            sum(err.values())))
    if len(tot) > 1:
        base = list(tot)[0]
        print()
        print('delta vs %s:' % base)
        for tag in list(tot)[1:]:
            print('  %-6s %s' % (tag, ' '.join(
                '%+10d' % (tot[tag][0][f] - tot[base][0][f]) for f in order)))


if __name__ == '__main__':
    main()
