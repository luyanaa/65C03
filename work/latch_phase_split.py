"""Split the latch-model check by capture phase.

Hypothesis: nodes that only ever change in one phase (phi1 or phi2) are clean
two-phase latches and replay exactly; the nodes that change in both phases are
the transparent/pass-along nodes that need intra-phase ordering.
"""
import sys
import csv
import collections
import numpy as np
import nl

NODES = 1725


def main(prefix, table):
    p = nl.load_perfect6502()
    vcc, vss = p['vcc'], p['vss']
    fl = np.loadtxt(prefix + '.float', dtype=np.int64)
    charge = set(int(i) for i in np.nonzero(fl[:, 2])[0])
    phase = {int(r['id']): r['phase'] for r in csv.DictReader(open(table))}

    chan = collections.defaultdict(list)
    for g, a, b in p['transistors']:
        chan[a].append((g, b))
        chan[b].append((g, a))

    raw = np.fromfile(prefix + '.nodes', dtype=np.uint8)
    X = np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES].astype(np.uint8)

    cand = [(n, chan[n][0][0], chan[n][0][1]) for n in sorted(charge)
            if len(chan[n]) == 1 and chan[n][0][1] not in (vcc, vss) and not p['pullup'][n]]

    stats = collections.Counter()
    for n, en, d in cand:
        q = X[:, n]
        pred = X[:-1, en] * X[:-1, d] + (1 - X[:-1, en]) * q[:-1]
        v = int((pred.astype(np.uint8) != q[1:]).sum())
        ph = phase.get(n, '?')
        stats[(ph, 'ok' if v == 0 else 'fail')] += 1
    print('single-transistor latches by capture phase:')
    for ph in ('phi1', 'phi2', 'both', 'static'):
        print('  %-6s ok=%-3d fail=%-3d' % (ph, stats[(ph, 'ok')], stats[(ph, 'fail')]))

    # all state nodes, not only single-transistor ones
    st = collections.Counter(phase.values())
    print('\nall 566 state bits by phase:', dict(st))


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'out/a20k',
         sys.argv[2] if len(sys.argv) > 2 else 'gen/state_table.csv')
