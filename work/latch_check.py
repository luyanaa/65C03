"""M2b: how far does the automatic latch model go?

Variants tried:
  A) q_next = en ? d : q          over all charge nodes with a single gating transistor
  B) same, but only nodes whose *only* channel connection is that transistor and
     which have no static pull-up (a pure pass-transistor storage node)
  C) B, evaluated only at phase boundaries (even half cycles = end of bus cycle)
"""
import sys
import collections
import numpy as np
import nl

NODES = 1725


def main(prefix):
    p = nl.load_perfect6502()
    names = nl.load_v6502_names()
    nm = lambda i: names.get(i, ['n_%d' % i])[0]
    vcc, vss = p['vcc'], p['vss']
    fl = np.loadtxt(prefix + '.float', dtype=np.int64)
    charge = set(int(i) for i in np.nonzero(fl[:, 2])[0])

    chan = collections.defaultdict(list)
    for g, a, b in p['transistors']:
        chan[a].append((g, b))
        chan[b].append((g, a))

    raw = np.fromfile(prefix + '.nodes', dtype=np.uint8)
    X = np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES]

    def check(cands, stride):
        bad = 0
        badn = []
        for n, en, d in cands:
            pred = X[:-stride, n].copy()
            m = X[:-stride, en] == 1
            pred[m] = X[:-stride, d][m]
            v = int((pred != X[stride:, n]).sum())
            if v:
                badn.append((n, en, d, v))
            bad += v
        return bad, badn

    A = [(n, chan[n][0][0], chan[n][0][1]) for n in sorted(charge)
         if len(chan[n]) == 1 and chan[n][0][1] not in (vcc, vss) and not p['pullup'][n]]
    B = [(n, chan[n][0][0], chan[n][0][1]) for n in sorted(charge)
         if len(chan[n]) == 1 and chan[n][0][1] not in (vcc, vss) and not p['pullup'][n]
         and all(x not in (vcc, vss) for x in [chan[n][0][1]])]
    badA, badnA = check(A, 1)
    print('A) single gating transistor, no pull-up: %d nodes, violations %d, failing nodes %d'
          % (len(A), badA, len(badnA)))
    badB, badnB = check(B, 2)
    print('B) same, checked at phase boundaries (stride 2): %d nodes, violations %d, failing %d'
          % (len(B), badB, len(badnB)))
    for n, en, d, v in badnB[:10]:
        print('   %4d %-18s en=%-16s d=%-16s v=%d' % (n, nm(n), nm(en), nm(d), v))

    # how many of the 566 state bits are "pure pass storage" by this definition
    print('\nstate nodes with a single channel connection overall: %d'
          % sum(1 for n in charge if len(chan[n]) == 1))
    print('state nodes with 2 channel connections: %d'
          % sum(1 for n in charge if len(chan[n]) == 2))


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'out/a20k')
