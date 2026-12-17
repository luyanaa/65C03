"""Functional abstraction experiment.

For every node n of the netlist, ask: is n's value at the end of a bus cycle a
function of the values of its *local* transistor-gate neighbours?  If yes, n is a
combinational node and the function can be tabulated (and minimised).  If no, n
must be modelled as state (charge storage / latch).

The local support of n is the set of gates of all transistors whose channel
touches n, plus (for pass-transistor structures) the gates of transistors that
touch n's immediate channel neighbours.
"""
import sys
import numpy as np
import nl

NODES = 1725


def local_support(p):
    gates = [set() for _ in range(NODES)]
    chan = [set() for _ in range(NODES)]
    for g, a, b in p['transistors']:
        gates[a].add(g); chan[a].add(b)
        gates[b].add(g); chan[b].add(a)
    vss, vcc = p['vss'], p['vcc']
    deg = [len(chan[n]) + len(gates[n]) for n in range(NODES)]
    sup = []
    for n in range(NODES):
        s = set(g for g in gates[n] if g not in (vss, vcc))
        for m in chan[n]:                  # one hop through a pass transistor
            if m in (vss, vcc) or deg[m] > 12:
                continue
            s |= set(g for g in gates[m] if g not in (vss, vcc))
        s.discard(n)
        sup.append(s)
    return sup, gates, chan


def main(prefix):
    p = nl.load_perfect6502()
    names = nl.load_v6502_names()
    sup, gates, chan = local_support(p)

    raw = np.fromfile(prefix + '.nodes', dtype=np.uint8)
    bits = np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES].astype(np.uint8)
    X = bits[0::2]                                  # end-of-cycle states
    fl = np.loadtxt(prefix + '.float', dtype=np.int64)
    dynamic = fl[:, 2].astype(bool)

    def nm(i):
        return '/'.join(sorted(names.get(i, []), key=len)[:1]) or ('n_%d' % i)

    comb, seq, toowide = [], [], []
    for t in range(NODES):
        s = sorted(sup[t])
        if len(s) > 14:
            toowide.append(t)
            continue
        code = np.zeros(X.shape[0], dtype=np.int64)
        for k in s:
            code = (code << 1) | X[:, k]
        # consistency: every input combination must map to a single output value
        pair = np.unique(np.stack([code, X[:, t]], axis=1), axis=0)
        vals_per_code = np.unique(pair[:, 0], return_counts=True)
        consistent = bool((vals_per_code[1] == 1).all())
        (comb if consistent else seq).append(t)

    print('samples: %d cycles, local support size: median %d, max %d'
          % (X.shape[0], int(np.median([len(s) for s in sup])), max(len(s) for s in sup)))
    print('combinational w.r.t. local support : %d' % len(comb))
    print('not a function of local support    : %d' % len(seq))
    print('support too wide (>14)             : %d' % len(toowide))

    seq = np.array(seq, dtype=int)
    comb = np.array(comb, dtype=int)
    print('overlap with charge-storage nodes  : seq&dyn %d / %d   comb&dyn %d / %d'
          % (int(dynamic[seq].sum()), len(seq), int(dynamic[comb].sum()), len(comb)))
    only_dyn = np.setdiff1d(np.nonzero(dynamic)[0], seq)
    print('dynamic nodes that still look combinational: %d' % len(only_dyn))
    print('  examples:', [(int(i), nm(int(i))) for i in only_dyn[:12]])
    not_dyn = np.setdiff1d(seq, np.nonzero(dynamic)[0])
    print('sequential-looking nodes with no charge storage: %d' % len(not_dyn),
          [(int(i), nm(int(i))) for i in not_dyn[:10]])

    # a few concrete functional dependencies
    print('\nexamples of learned local functions:')
    for t in [p['named'][x] for x in ['#C01', '#C23', '#(AxB)0', '#(A+B)0', '#alucout'] if x in p['named']]:
        s = sorted(sup[t])
        code = np.zeros(X.shape[0], dtype=np.int64)
        for k in s:
            code = (code << 1) | X[:, k]
        pair = np.unique(np.stack([code, X[:, t]], axis=1), axis=0)
        print('  node %4d %-22s inputs %-40s rows %d' %
              (t, nm(t), [nm(k) for k in s][:8], pair.shape[0]))


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'out/a20k')
