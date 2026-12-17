#!/usr/bin/env python3
"""Classify the 198 residual nodes: why does their value change?

For every sample k where node t changes between k and k+1, look at the
transistors that touch t and ask which instant of the half cycle could have
driven the new value:

    PRE   : a pass path is conducting at sample k   (gate high *before* the phase)
            and its source already holds the new value
    SET   : conducting at sample k+1 (gate high at the settled end)
    NONE  : no path conducts at either boundary -> a transient inside the phase
            (narrow pulse / charge) that the half-cycle grid cannot see

The PRE class is exactly what a sub-phase (pre-charge / evaluate) schedule can
reproduce; NONE needs event-level data (L1 island or finer sampling).
"""
import csv
import sys
from collections import defaultdict

import numpy as np

import nl

NODES = 1725


def main():
    dump = sys.argv[1] if len(sys.argv) > 1 else 'out/opvec.nodes'
    p = nl.load_perfect6502()
    VSS, VCC = p['vss'], p['vcc']
    names = nl.load_v6502_names()
    nm = lambda i: names.get(i, ['n_%d' % i])[0]

    TOUCH = defaultdict(list)
    for (g, c1, c2) in p['transistors']:
        TOUCH[c1].append((g, c2))
        TOUCH[c2].append((g, c1))

    resid = [int(r['node']) for r in csv.DictReader(open('gen/flat_residual.csv'))
             if r['owner'] == 'resid']
    raw = np.fromfile(dump, dtype=np.uint8)
    X = np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES].astype(bool)
    n = X.shape[0] - 1
    print('%s: %d samples, %d residual nodes' % (dump, n, len(resid)))

    rows = []
    for t in resid:
        ch = np.nonzero(X[1:, t] != X[:-1, t])[0]
        cnt = dict(pre=0, set=0, none=0)
        for k in ch:
            new = X[k + 1, t]
            pre = sett = False
            for g, o in TOUCH.get(t, []):
                if g == VSS:                       # always-off dummy device
                    continue
                for kk, key in ((k, 'pre'), (k + 1, 'set')):
                    if not X[kk, g]:
                        continue
                    v = True if o == VCC else False if o == VSS else X[kk, o]
                    if v == new:
                        if key == 'pre':
                            pre = True
                        else:
                            sett = True
            if pre and sett:
                cnt['pre'] += 1
            elif sett:
                cnt['set'] += 1
            elif pre:
                cnt['pre'] += 1
            else:
                cnt['none'] += 1
        rows.append((t, len(ch), cnt))

    groups = defaultdict(list)
    for t, nch, cnt in rows:
        if nch == 0:
            groups['constant'].append(t)
        elif cnt['none'] == 0 and cnt['set'] == 0:
            groups['PRE only'].append(t)
        elif cnt['none'] == 0:
            groups['PRE or SET'].append(t)
        elif cnt['pre'] + cnt['set'] > 0:
            groups['mixed (some NONE)'].append(t)
        else:
            groups['NONE only'].append(t)

    print()
    for k in ('constant', 'PRE only', 'PRE or SET', 'mixed (some NONE)', 'NONE only'):
        v = groups.get(k, [])
        print('  %-18s %3d nodes   %s' % (k, len(v), [nm(x) for x in v[:8]]))
    print()
    tot = dict(pre=0, set=0, none=0)
    for t, nch, cnt in rows:
        for k in tot:
            tot[k] += cnt[k]
    print('  change events: PRE %d, SET %d, NONE %d  (total %d)'
          % (tot['pre'], tot['set'], tot['none'], sum(tot.values())))

    worst = sorted(rows, key=lambda r: -r[2]['none'])[:12]
    print('  worst NONE nodes: %s'
          % [(nm(t), cnt['none'], nch) for t, nch, cnt in worst if cnt['none']])

    with open('gen/residual_class.csv', 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['node', 'name', 'changes', 'pre', 'set', 'none', 'class'])
        for t, nch, cnt in sorted(rows):
            cls = ('constant' if nch == 0 else
                   'PRE' if cnt['none'] == 0 and cnt['set'] == 0 else
                   'PRE_SET' if cnt['none'] == 0 else
                   'MIXED' if cnt['pre'] + cnt['set'] else 'NONE')
            w.writerow([t, nm(t), nch, cnt['pre'], cnt['set'], cnt['none'], cls])
    print('wrote gen/residual_class.csv')


if __name__ == '__main__':
    main()
