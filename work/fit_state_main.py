#!/usr/bin/env python3
"""Fit the 566 main state bits with the *same* convention as gen_state_path.py,
then report how many are exactly reproducible under each driver-alignment rule.

Rule "own"  (RTL-implementable, used by gen_state_path.py):
    gate g is read at sample k   unless g is itself one of the latches being
    generated, in which case it is read at k-1 (the RTL only has its previous
    value available).
Rule "all"  (netlist native): every gate at sample k.
Rule "own+gap": also read the 132 gap latches (nl_state2 set) at k-1.
"""
import csv
import os
import re
import sys

import numpy as np

import nl

NODES = 1725
MAXDEPTH = int(os.environ.get('MAXDEPTH', '4'))
CAP = 512


def load_dump(path):
    raw = np.fromfile(path, dtype=np.uint8)
    return np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES].astype(bool)


def main():
    dumps = sys.argv[1:] or ['out/opvec.nodes']
    p = nl.load_perfect6502()
    VSS, VCC = p['vss'], p['vcc']
    names = nl.load_v6502_names()
    nm = lambda i: names.get(i, ['n_%d' % i])[0]

    rows = list(csv.DictReader(open('gen/state_table.csv')))
    state = {int(r['id']) for r in rows} | {297, 330, 854}
    state -= {VSS, VCC}

    src = open('gen/nl_cloud.v').read()
    comp = {int(x) for x in re.findall(r'assign co\[\d+\] = n\[(\d+)\];', src)}
    gap = {int(x.strip()) for x in open('gen/latch_set.txt') if x.strip()}
    print('state %d  comp %d  gap %d' % (len(state), len(comp), len(gap)))

    TOUCH = {}
    for (g, c1, c2) in p['transistors']:
        TOUCH.setdefault(c1, []).append((g, c2))
        TOUCH.setdefault(c2, []).append((g, c1))

    sinks_ok = state | comp | gap | {VSS, VCC}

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
                if other in sinks_ok:
                    out.append((ng, other))
                    if len(out) >= CAP:
                        return out
                else:
                    stack.append((other, ng, seen + (other,), depth + 1))
        return out

    Xs = [load_dump(d) for d in dumps]
    for d, X in zip(dumps, Xs):
        print('%-24s %d samples' % (d, X.shape[0] - 1))

    def evaluate(ps, X, t, shift_own, shift_gap):
        """shift_own/shift_gap: read that class of gate at k-1 instead of k."""
        n = X.shape[0] - 1
        en = np.zeros(n, dtype=bool)
        down = np.zeros(n, dtype=bool)
        up = np.zeros(n, dtype=bool)
        conds = []
        cad = {}
        for gates, _sink in ps:
            c = np.ones(n, dtype=bool)
            for g in gates:
                if g in cad:
                    cad[g] += 1
                else:
                    cad[g] = 1
                if (shift_own and g in state) or (shift_gap and g in gap):
                    c &= X[:-1, g]
                else:
                    c &= X[1:, g]
            conds.append(c)
            en |= c
        for (gates, sink), c in zip(ps, conds):
            if sink == VSS:
                down |= c
            elif sink == VCC:
                up |= c
            else:
                v = X[1:, sink]
                down |= (c & ~v)
                up |= (c & v)
        return np.where(en, (~down) & up, X[:-1, t]), en

    rules = [('own', True, False), ('all', False, False), ('own+gap', True, True),
             ('gap_only', False, True)]
    exact = {k: 0 for k, _, _ in rules}
    fail = []
    for t in sorted(state):
        ps = paths_of(t)
        if not ps:
            continue
        got = {}
        for k, so, sg in rules:
            bad = 0
            for X in Xs:
                out, _ = evaluate(ps, X, t, so, sg)
                bad += int(np.sum(out != X[1:, t]))
            got[k] = bad
            if bad == 0:
                exact[k] += 1
        best = min(got.values())
        if best:
            fail.append((t, got, len(ps)))
    print()
    for k, label, _ in (('own', 'own-set gates at k-1', False), ('all', 'all gates at k', False),
                        ('own+gap', 'own+gap at k-1', False), ('gap_only', 'gap at k-1', False)):
        print('  exact %-28s %3d / %d' % (label, exact[k], len(state)))
    print('  nodes with no exact rule: %d' % len(fail))
    fail.sort(key=lambda x: min(x[1].values()))
    print('  worst (node, rule->errors, paths):')
    for t, got, nps in fail[:12]:
        print('    %-14s %-6s %s' % (nm(t), t, ' '.join('%s=%d' % (k, v) for k, v in got.items())))


if __name__ == '__main__':
    main()
