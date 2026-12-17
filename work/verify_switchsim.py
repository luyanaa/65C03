"""Verify the Python switch-level model bit-for-bit against perfect6502 (C)."""
import sys, numpy as np
import nl, sim

NODES = 1725


def load_nodes(path, nsteps):
    raw = np.fromfile(path, dtype=np.uint8)
    raw = raw[:nsteps * 216].reshape(-1, 216)
    bits = np.unpackbits(raw, axis=1, bitorder='little')[:, :NODES]
    return bits


def main(img, base, pairs, nodesfile):
    c = sim.Chip()
    c.mem[base:base + len(open(img, 'rb').read())] = open(img, 'rb').read()
    if base + len(open(img, 'rb').read()) < 0xFFFC:
        c.mem[0xFFFC] = base & 0xFF
        c.mem[0xFFFD] = base >> 8
    c.reset()

    ref = load_nodes(nodesfile, pairs * 2)
    bad = 0
    for p in range(pairs):
        c.step(); c.step()
        got = np.array(c.val, dtype=np.uint8)
        want = ref[p]
        if not np.array_equal(got, want):
            diff = np.nonzero(got != want)[0]
            bad += 1
            if bad <= 5:
                print('pair %d: %d node mismatches, first: %s' %
                      (p, len(diff), [(int(i), int(got[i]), int(want[i])) for i in diff[:12]]))
    print('checked %d half-cycles: %d mismatching pairs' % (pairs, bad))
    return bad


if __name__ == '__main__':
    main(sys.argv[1], int(sys.argv[2], 0), int(sys.argv[3]), sys.argv[4])
