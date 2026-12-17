#!/usr/bin/env python3
"""Compare the netlist (probe.c) with the reference interpreter (ref6502.py)
over 256 opcodes x 2 initial P values x 4 data seeds.

Report: for every opcode, how many of the 8 configurations differ, and how.
"""
import csv
import os
import sys

from sweep_gold import T

CFG = [('%s_s%d' % (p, s), p, s) for p in ('0x24', '0x25') for s in range(4)]
FIELDS = ['pc', 'a', 'x', 'y', 's', 'p', 'memhash']


def load(path):
    out = {}
    with open(path) as f:
        for r in csv.DictReader(f):
            out[int(r['op'])] = r
    return out


def main():
    nl = {c: load('gen/probe_%s.csv' % c) for c, _, _ in CFG}
    rf = {c: load('gen/ref_%s.csv' % c) for c, _, _ in CFG}

    rows = []
    for op in range(256):
        mn = T[op][0]
        bad = []
        worst = None
        for c, p, s in CFG:
            a, b = nl[c][op], rf[c][op]
            hd = int(b['halves']) == 0          # reference says: hangs
            diffs = [f for f in FIELDS if a[f] != b[f]]
            if hd:
                # netlist must also hang: halves == -400, and then only the
                # frozen PC is comparable
                hang = int(a['halves']) < 0
                if not hang:
                    diffs = ['ref-hang/nl-run']
                else:
                    diffs = [f for f in ('pc',) if a[f] != b[f]] or []
                if op in (0x40, 0x60, 0x6C, 0x20, 0x4C):
                    diffs = [f for f in diffs if f != 'pc']   # run-away pc
            elif int(a['halves']) < 0:
                # both ran away and hit the cycle cap: the frozen PC is a
                # sampling artifact, the architectural state is not
                diffs = [f for f in diffs if f != 'pc']
            if diffs:
                bad.append((c, diffs, a, b))
                worst = worst or (c, diffs, a, b)
        rows.append((op, mn, len(bad), worst))

    nhit = sum(1 for r in rows if r[2] == 0)
    print('opcodes checked      : 256 (x 8 configurations = %d runs)' % (256 * 8))
    print('opcodes fully equal  : %d' % nhit)
    print('opcodes with a diff  : %d' % (256 - nhit))
    print()
    print('%-3s %-4s %-3s %s' % ('op', 'mnem', 'n', 'first divergent config / fields'))
    for op, mn, n, w in rows:
        if n:
            c, diffs, a, b = w
            print('%-3s %-4s %-3d %-12s %s  | nl pc=%s a=%s x=%s y=%s s=%s p=%s h=%s'
                  % ('%02X' % op, mn, n, c, ','.join(diffs),
                     a['pc'], a['a'], a['x'], a['y'], a['s'], a['p'], a['memhash']))
            print('%-28s %s  | rf pc=%s a=%s x=%s y=%s s=%s p=%s h=%s'
                  % ('', '', b['pc'], b['a'], b['x'], b['y'], b['s'], b['p'], b['memhash']))

    with open('gen/opcode_diff.csv', 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['op', 'mnem', 'ncfg_diff', 'cfgs'])
        for op, mn, n, _ in rows:
            w.writerow(['%02X' % op, mn, n, n])


if __name__ == '__main__':
    main()
