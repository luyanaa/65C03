"""Correlate intra-phase glitches with latch-model failures.

g_flips counts every value change of a node inside the simulator; a node with
>=2 changes in one half cycle is "glitchy" -- its end-of-phase value is not the
value that a latch captured during the transparency window.
"""
import csv
import collections
import numpy as np
import nl

p = nl.load_perfect6502()
vcc, vss = p['vcc'], p['vss']
gl = np.loadtxt('out/a20k.glitch', dtype=np.int64)
phase = {int(r['id']): r['phase'] for r in csv.DictReader(open('gen/state_table.csv'))}
fl = np.loadtxt('out/a20k.float', dtype=np.int64)
charge = set(int(i) for i in np.nonzero(fl[:, 2])[0])

chan = collections.defaultdict(list)
for g, a, b in p['transistors']:
    chan[a].append((g, b))
    chan[b].append((g, a))

raw = np.fromfile('out/a20k.nodes', dtype=np.uint8)
X = np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :1725].astype(np.uint8)

cand = [(n, chan[n][0][0], chan[n][0][1]) for n in sorted(charge)
        if len(chan[n]) == 1 and chan[n][0][1] not in (vcc, vss) and not p['pullup'][n]]

fail, ok = [], []
for n, en, d in cand:
    pred = X[:-1, en] * X[:-1, d] + (1 - X[:-1, en]) * X[:-1, n]
    (fail if (pred.astype(np.uint8) != X[1:, n]).any() else ok).append((n, en, d))

print('latches failing the naive model: %d, passing: %d' % (len(fail), len(ok)))


def stats(group, label):
    g = np.array([gl[n, 1] for n, _, _ in group])
    d = np.array([gl[e, 1] for _, e, _ in group])
    print('%s: n=%d, data-node glitches/step median %.2f, enable-node %.2f, zero-glitch data nodes %d'
          % (label, len(group), float(np.median(g)) / 40000, float(np.median(d)) / 40000,
             int((g == 0).sum())))


stats(fail, 'failing latches')
stats(ok, 'passing latches')

print('\nglitchiest nodes overall (half-cycles with >=2 transitions):')
nm = nl.load_v6502_names()
order = np.argsort(-gl[:, 1])[:12]
for i in order:
    print('  %4d %-20s glitches=%5d phase=%s' % (i, nm.get(int(i), ['n_%d' % i])[0], gl[i, 1],
                                                 phase.get(int(i), '-')))
