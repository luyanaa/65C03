#!/usr/bin/env python3
"""Does "gate active at any instant of the phase" (= pulse window) explain the
nodes that the settled model misses?

    pulse(g) = X[k, g] | X[k+1, g]         (high at some point during phase k+1)

Rules compared for the 566 state bits:

    settled    gates at k+1, driver value at k+1        (= L2 spec, teacher forced)
    pulse      gates = pulse window, driver value at k+1
    pulse+P    gates = pulse window, driver value = pulse window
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
    dump = sys.argv[1] if len(sys.argv) > 1 else 'out/opvec.nodes'
    p = nl.load_perfect6502()
    VSS, VCC = p['vss'], p['vcc']
    rows = list(csv.DictReader(open('gen/state_table.csv')))
    state = {int(r['id']) for r in rows} | {297, 330, 854}
    state -= {VSS, VCC}
    comp = {int(x) for x in re.findall(r'assign co\[\d+\] = n\[(\d+)\];', open('gen/nl_cloud.v').read())}
    gap = {int(x.strip()) for x in open('gen/latch_set.txt') if x.strip()}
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

    X = load_dump(dump)
    n = X.shape[0] - 1
    print('%s  %d samples' % (dump, n))

    def ev(ps, t, pulse_gate, pulse_sink):
        en = np.zeros(n, dtype=bool)
        dn = np.zeros(n, dtype=bool)
        up = np.zeros(n, dtype=bool)
        cs = []
        for gates, _ in ps:
            c = np.ones(n, dtype=bool)
            for g in gates:
                c &= (X[:-1, g] | X[1:, g]) if pulse_gate else X[1:, g]
            cs.append(c)
            en |= c
        for (gates, sink), c in zip(ps, cs):
            if sink == VSS:
                dn |= c
            elif sink == VCC:
                up |= c
            else:
                v = (X[:-1, sink] | X[1:, sink]) if pulse_sink else X[1:, sink]
                dn |= c & ~v
                up |= c & v
        return np.where(en, ~dn & up, X[:-1, t])

    rules = [('settled', False, False), ('pulse', True, False), ('pulse+P', True, True)]
    ex = {k: 0 for k, _, _ in rules}
    lost_settled = 0
    gained = []
    for t in sorted(state):
        ps = paths_of(t)
        if not ps:
            continue
        got = {k: int(np.sum(ev(ps, t, a, b) != X[1:, t])) for k, a, b in rules}
        for k in got:
            if got[k] == 0:
                ex[k] += 1
        if got['settled'] and got['pulse'] == 0:
            gained.append(t)
        if got['settled'] == 0 and got['pulse']:
            lost_settled += 1
    print('state bits %d' % len(state))
    for k, _, _ in rules:
        print('  exact %-8s %3d / %d' % (k, ex[k], len(state)))
    print('  pulse fixes nodes that settled misses: %d %s' % (len(gained), gained[:20]))
    print('  pulse breaks nodes that settled gets:  %d' % lost_settled)


if __name__ == '__main__':
    main()
