"""Structural / behavioural statistics of the 6502 netlist from a C simulation trace."""
import sys
import numpy as np
import nl

NODES = 1725


def main(prefix):
    names = nl.load_v6502_names()
    p = nl.load_perfect6502()
    pullup = np.array(p['pullup']) > 0

    def nm(i):
        return '/'.join(sorted(names.get(i, []), key=len)[:1]) or ('n_%d' % i)

    fl = np.loadtxt(prefix + '.float', dtype=np.int64)
    cnt = fl[:, 1]
    any_ = fl[:, 2].astype(bool)

    print('nodes: %d, transistors: %d, static pull-up nodes: %d'
          % (NODES, len(p['transistors']), int(pullup.sum())))
    print('nodes that resolve from charge storage at least once: %d (%.1f%%)'
          % (int(any_.sum()), 100.0 * any_.sum() / NODES))
    print('  of those, with a static pull-up: %d' % int((any_ & pullup).sum()))
    print('  without any pull-up (pure pass-transistor storage): %d'
          % int((any_ & ~pullup).sum()))

    # activity per node at cycle rate
    raw = np.fromfile(prefix + '.nodes', dtype=np.uint8)
    bits = np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES]
    cyc = bits[0::2]                       # end-of-cycle states
    act = (np.diff(cyc, axis=0) != 0).sum(axis=0)
    print('samples: %d cycles' % cyc.shape[0])
    print('nodes that never change in this program: %d' % int((act == 0).sum()))

    # the eight registers that make up the architectural state, by name
    for reg in ['a', 'x', 'y', 'p', 's']:
        ids = [names and p['named'].get(reg + str(i)) for i in range(8)]
        ids = [i for i in ids if i is not None]
        if len(ids) == 8:
            act_sum = int(act[ids].sum())
            print('  %s0..%s7 activity: %d transitions (cycle rate)' % (reg, reg, act_sum))

    # strongest state holders
    order = np.argsort(-cnt)
    print('\nmost frequently charge-driven nodes (top 25):')
    for i in order[:25]:
        print('  %4d %-26s float=%7d pullup=%d act=%d'
              % (i, nm(int(i)), cnt[i], int(pullup[i]), act[i]))


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'out/a20k')
