#!/usr/bin/env python3
"""Latch fit with *path* enumeration (series pass gates).

For a charge node t, every conducting path from t to a sink is a condition:

    sink = VSS  -> cond drives 0
    sink = VCC  -> cond drives 1
    sink = node u (a driver: state bit or computed node) -> cond drives value(u)

    en   = OR of all path conditions
    data = ~(OR vss conds) & ( OR vcc conds  |  OR (driver cond & value(u)) )

Paths are enumerated up to `max_depth` series transistors, skipping dead ends and
cycles, with a cap on the number of paths per (node, sink).
"""
import csv
import sys

import numpy as np

import nl

NODES = 1725


def load_dump(path):
    raw = np.fromfile(path, dtype=np.uint8)
    return np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES].astype(bool)


def build_paths(t, drivers, vss, vcc, max_depth, cap):
    """returns list of (tuple_of_gates, sink)"""
    out = []
    stack = [(t, (), (t,), 0)]
    while stack:
        node, gates, seen, depth = stack.pop()
        if depth > max_depth:
            continue
        for g, other in TOUCH[node]:
            if g in (vss, vcc) or other in seen:
                continue
            ng = gates + (g,)
            if other in (vss, vcc) or other in drivers:
                out.append((ng, other))
                if len(out) >= cap:
                    return out
            else:
                stack.append((other, ng, seen + (other,), depth + 1))
    return out


def main():
    dumps = sys.argv[1:] or ['out/opvec.nodes', 'out/a20k.nodes']
    p = nl.load_perfect6502()
    vss, vcc = p['vss'], p['vcc']
    names = nl.load_v6502_names()
    nm = lambda i: names.get(i, ['n_%d' % i])[0]
    rows = list(csv.DictReader(open('gen/state_table.csv')))
    state = {int(r['id']) for r in rows} | {297, 330, 854}

    # drivers = state bits plus every node computed by the cloud
    import re
    src = open('gen/nl_cloud.v').read()
    comp = {int(x) for x in re.findall(r'assign co\[\d+\] = n\[(\d+)\];', src)}
    drivers = state | comp

    global TOUCH
    TOUCH = {}
    for (g, c1, c2) in p['transistors']:
        TOUCH.setdefault(c1, []).append((g, c2))
        TOUCH.setdefault(c2, []).append((g, c1))

    max_depth, cap = 4, 256
    Xs = [load_dump(d) for d in dumps]

    exact = 0
    fails = []
    for t in sorted(state):
        paths = build_paths(t, drivers, vss, vcc, max_depth, cap)
        if not paths:
            fails.append((t, -1, 0, 'no paths'))
            continue
        bad = 0
        tot = 0
        for X in Xs:
            n = X.shape[0] - 1
            en = np.zeros(n, dtype=bool)
            vdown = np.zeros(n, dtype=bool)
            vup = np.zeros(n, dtype=bool)
            for gates, sink in paths:
                cond = np.ones(n, dtype=bool)
                for g in gates:
                    cond &= X[1:, g]
                en |= cond
                if sink == vss:
                    vdown |= cond
                elif sink == vcc:
                    vup |= cond
                else:
                    vup |= (cond & X[1:, sink])
            data = (~vdown) & vup
            out = np.where(en, data, X[:-1, t])
            bad += int(np.sum(out != X[1:, t]))
            tot += n
        if bad == 0:
            exact += 1
        else:
            fails.append((t, bad, len(paths), ''))
    print('state bits: %d, exact with path model: %d / %d' % (len(state), exact, len(state)))
    print('failing: %d' % len(fails))
    names_worst = sorted(fails, key=lambda x: -(x[1] if x[1] > 0 else 10 ** 9))[:12]
    for t, bad, npaths, why in names_worst:
        print('   %-14s bad=%-6d paths=%-4d (gates: %s)'
              % (nm(t), bad, npaths, ' '.join(nm(g) for g, _ in TOUCH[t][:3])))
    with open('gen/latch_path_fit.csv', 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['id', 'name', 'bad', 'paths'])
        for t, bad, npaths, why in fails:
            w.writerow([t, nm(t), bad, npaths])


if __name__ == '__main__':
    main()
