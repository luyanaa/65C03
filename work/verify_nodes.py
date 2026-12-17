"""Compare the Python switch-level model with perfect6502 (C) node-by-node.

Reports, per half-cycle, how many of the 1725 node values differ, and whether the
difference is confined to intra-cycle transients (i.e. gone at the next bus edge).
"""
import sys
import numpy as np
import nl, sim

NODES = 1725


def load_nodes(path):
    raw = np.fromfile(path, dtype=np.uint8)
    return np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES]


def main(img, base, nodesfile):
    ref = load_nodes(nodesfile)
    c = sim.Chip()
    data = open(img, 'rb').read()
    c.mem[base:base + len(data)] = data
    if base + len(data) < 0xFFFC:
        c.mem[0xFFFC] = base & 0xFF
        c.mem[0xFFFD] = base >> 8
    c.val = [int(x) for x in ref[0]]      # start from the C post-reset state

    bad_hc, bad_cycle_end, diff_persist = 0, 0, 0
    worst = 0
    for k in range(1, ref.shape[0]):
        c.step()
        got = np.array(c.val)
        d = np.nonzero(got != ref[k])[0]
        if len(d):
            bad_hc += 1
            worst = max(worst, len(d))
            # even k = end of a bus cycle (clk0 rising edge was just taken)
            if k % 2 == 0:
                bad_cycle_end += 1
                print('  cycle-end %d: %d nodes differ: %s' %
                      (k // 2, len(d), [(int(i), int(got[i]), int(ref[k][i])) for i in d[:8]]))
    print('%d half-cycles: %d with node differences (max %d nodes), %d at cycle end'
          % (ref.shape[0] - 1, bad_hc, worst, bad_cycle_end))


if __name__ == '__main__':
    main(sys.argv[1], int(sys.argv[2], 0), sys.argv[3])
