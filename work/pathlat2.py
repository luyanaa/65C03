#!/usr/bin/env python3
"""Latch fit v2: series-path enumeration + driver-alignment rules.

For each charge node t:

    en   = OR of the conducting paths from t to any sink
    data = ~(OR vss conds) & ( OR vcc conds | OR (driver cond & value(driver)) )

A driver that is itself loaded in the same half cycle must be read one sample
earlier; four rules are compared:

    a) every driver at sample k
    b) every driver at sample k-1
    c) driver at k-1 iff it is a state bit whose phase equals t's
    d) greedy per (t, driver) chosen from the dump
"""
import csv
import sys

import numpy as np

import nl

NODES = 1725
import os
MAXDEPTH = int(os.environ.get("MAXDEPTH", "4"))
CAP = 512


def load_dump(path):
    raw = np.fromfile(path, dtype=np.uint8)
    return np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES].astype(bool)


def paths_of(t):
    out = []
    stack = [(t, (), (t,), 0)]
    while stack:
        node, gates, seen, depth = stack.pop()
        if depth >= MAXDEPTH:
            continue
        for g, other in TOUCH[node]:
            if g in (VSS, VCC) or other in seen:
                continue
            ng = gates + (g,)
            if other in (VSS, VCC) or other in DRIVERS:
                out.append((ng, other))
                if len(out) >= CAP:
                    return out
            else:
                stack.append((other, ng, seen + (other,), depth + 1))
    return out


def evaluate(ps, X, t, shift_of):
    n = X.shape[0] - 1
    en = np.zeros(n, dtype=bool)
    down = np.zeros(n, dtype=bool)
    up = np.zeros(n, dtype=bool)
    conds = []
    for gates, sink in ps:
        c = np.ones(n, dtype=bool)
        for g in gates:
            c &= X[1:, g]
        conds.append(c)
        en |= c
    for (gates, sink), c in zip(ps, conds):
        if sink == VSS:
            down |= c
        elif sink == VCC:
            up |= c
        else:
            v = (X[:-1, sink] if shift_of(sink) else X[1:, sink])
            # a conducting path to a 0 wins over any 1 (0 dominance)
            down |= (c & ~v)
            up |= (c & v)
    data = (~down) & up
    return np.where(en, data, X[:-1, t])


def main():
    dumps = sys.argv[1:] or ['out/opvec.nodes']
    p = nl.load_perfect6502()
    global VSS, VCC, TOUCH, DRIVERS
    VSS, VCC = p['vss'], p['vcc']
    names = nl.load_v6502_names()
    nm = lambda i: names.get(i, ['n_%d' % i])[0]
    rows = list(csv.DictReader(open('gen/state_table.csv')))
    state = {int(r['id']) for r in rows} | {297, 330, 854}
    phase = {int(r['id']): r['phase'] for r in rows}
    phase.setdefault(297, 'static'); phase.setdefault(330, 'static'); phase.setdefault(854, 'static')

    import re
    src = open('gen/nl_cloud.v').read()
    comp = {int(x) for x in re.findall(r'assign co\[\d+\] = n\[(\d+)\];', src)}
    DRIVERS = state | comp

    TOUCH = {}
    for (g, c1, c2) in p['transistors']:
        TOUCH.setdefault(c1, []).append((g, c2))
        TOUCH.setdefault(c2, []).append((g, c1))

    Xs = [load_dump(d) for d in dumps]
    rules = {
        'a': lambda s: False,
        'b': lambda s: True,
        'c': lambda s: s in state and phase.get(s) == phase.get('__cur__'),
    }
    exact = {k: 0 for k in rules}
    exact['d'] = 0
    fail = []
    for t in sorted(state):
        ps = paths_of(t)
        if not ps:
            continue
        rules['c'] = (lambda tt: (lambda s: s in state and phase.get(s) == phase.get(tt)))(t)
        got = {}
        for k, fn in rules.items():
            bad = 0
            for X in Xs:
                out = evaluate(ps, X, t, fn)
                bad += int(np.sum(out != X[1:, t]))
            got[k] = bad
        # greedy: shift only the drivers that help
        shift = set()
        for d in {s for _, s in ps if s not in (VSS, VCC)}:
            bad0 = bad1 = 0
            for X in Xs:
                out = evaluate(ps, X, t, lambda s, sh=shift | {d}: s in sh)
                bad1 += int(np.sum(out != X[1:, t]))
                out = evaluate(ps, X, t, lambda s, sh=shift: s in sh)
                bad0 += int(np.sum(out != X[1:, t]))
            if bad1 < bad0:
                shift.add(d)
        bad_g = 0
        for X in Xs:
            out = evaluate(ps, X, t, lambda s, sh=shift: s in sh)
            bad_g += int(np.sum(out != X[1:, t]))
        for k in rules:
            if got[k] == 0:
                exact[k] += 1
        if got['a'] == 0 or got['b'] == 0:
            exact.setdefault('u', 0)
            exact['u'] += 1
        if bad_g == 0:
            exact['d'] += 1
        else:
            fail.append((t, got['a'], bad_g, len(ps)))

    print('state bits: %d' % len(state))
    for k, label in (('a', 'all drivers at k'), ('b', 'all at k-1'), ('u', 'union a|b'),
                     ('c', 'phase rule'), ('d', 'greedy per driver')):
        print('  exact %-18s %d / %d' % (label, exact[k], len(state)))
    fail.sort(key=lambda x: -x[2])
    print('worst still failing (node, errors@k, errors@greedy, paths):')
    for t, b0, bg, nps in fail[:10]:
        print('   %-14s %-7d %-7d %d' % (nm(t), b0, bg, nps))


if __name__ == '__main__':
    main()
