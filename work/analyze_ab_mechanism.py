#!/usr/bin/env python3
"""analyze_ab_mechanism.py -- why does the ADH/IDB/AB block miss its next state?

For every latch k and every golden transition r -> r+1 this evaluates the model's
own three signals (en, dn, up, from gen/nl6502_synth_ff.v, i.e. exactly what
gen_seq.py emits) on the *golden* record r -- teacher forced, nothing
accumulates -- and classifies every transition the model gets wrong:

    conflict   up and dn both active: two pass gates are open at the sample
               instant with opposite data.  The model resolves it by priority
               (~dn & up -> 0); the netlist resolves it by charge/ratio.
    dn-lost    only dn active, the model says 0, the netlist kept 1
    up-lost    only up active, the model says 1, the netlist kept 0
    floating   en = 0 (no gate open): the model holds, the netlist moved
    other      none of the above (a genuine equation gap: en/up/dn is wrong)

`conflict`/`dn-lost`/`up-lost` are all cases where the node's level is *not* the
value of the signal that is nominally driving it: the node is a charge node and
its level is decided by what is left over from the previous sub-phase.  That is
the L1 residual of SPEC.md 7.1 / 7.3, and the model has no term for it.

usage:  python3 analyze_ab_mechanism.py
"""
import csv
import re
from collections import Counter

import analyze_latch_rule as L

CLASSES = ('conflict', 'dn-lost', 'up-lost', 'floating', 'other')


def classify(k, rec, g):
    e, d, u = L.signals(k, rec)
    h = rec[L.q_map[k]]
    pred = (1 - d) & u if e else h
    if pred == g:
        return 'ok'
    if not e:
        return 'floating'
    if d and u:
        return 'conflict'
    if d:
        return 'dn-lost'
    return 'up-lost'


def main():
    nm = {}
    for r in open('gen/name_table.csv'):
        p = r.strip().split(',')
        if len(p) >= 2 and p[0].isdigit():
            nm[int(p[0])] = p[1]
    attr = {int(r['q_index']): r for r in csv.DictReader(open('gen/latch_attr.csv'))}
    slot = {int(r['q_index']): int(r['slot']) for r in csv.DictReader(open('gen/latch_slot.csv'))}
    en_rate = {}
    for k in range(L.LATCHES):
        en_rate[k] = sum(L.signals(k, L.recs[r])[0] for r in range(80))

    groups = {}
    for k in range(L.LATCHES):
        name = nm.get(L.q_map[k], '')
        m = re.match(r'^(adh|adl|pcl|pch|idb|sb|abh|abl|ab)\d+$', name)
        groups.setdefault(m.group(1) if m else 'other', []).append(k)

    print('%-6s %-4s %-8s %-8s %s' % ('group', 'n', 'en_hi/80', 'pred_ok',
                                      ' '.join('%-8s' % c for c in CLASSES)))
    tot = Counter()
    for g in sorted(groups):
        st = Counter()
        for k in groups[g]:
            for r in range(80):
                st[classify(k, L.recs[r], L.recs[r + 1][L.q_map[k]])] += 1
        tot.update(st)
        n = len(groups[g])
        print('%-6s %-4d %-8s %-8d %s'
              % (g, n, '%.2f' % (sum(en_rate[k] for k in groups[g]) / (80.0 * n)),
                 st['ok'], ' '.join('%-8d' % st[c] for c in CLASSES)))

    print()
    print('worst latches of the address path (misses and their class):')
    print('%-6s %-5s %-5s %-4s %-6s %s' % ('name', 'node', 'q', 'slot', 'en=1',
                                            ' '.join('%-8s' % c for c in CLASSES)))
    for k in sorted([k for g in ('adh', 'adl', 'idb', 'sb', 'ab') for k in groups[g]],
                    key=lambda k: -sum(1 for r in range(80)
                                       if classify(k, L.recs[r], L.recs[r + 1][L.q_map[k]]) != 'ok')):
        st = Counter(classify(k, L.recs[r], L.recs[r + 1][L.q_map[k]]) for r in range(80))
        miss = 80 - st['ok']
        if miss == 0:
            continue
        print('%-6s %-5d %-5d %-4d %-6d %s'
              % (nm.get(L.q_map[k], ''), L.q_map[k], k, slot[k], en_rate[k],
                 ' '.join('%-8d' % st[c] for c in CLASSES)))
    print()
    print('sum over the whole model: %s' % dict(tot))
    n = sum(tot.values())
    print('  classified misses: %d of %d transitions' % (n - tot['ok'], n))


if __name__ == '__main__':
    main()
