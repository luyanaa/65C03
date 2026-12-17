"""Which phase-boundary latch model fits the trace?  Test several timing variants
for the 228 pure pass-transistor storage nodes."""
import sys
import collections
import numpy as np
import nl

NODES = 1725


def main(prefix):
    p = nl.load_perfect6502()
    fl = np.loadtxt(prefix + '.float', dtype=np.int64)
    charge = set(int(i) for i in np.nonzero(fl[:, 2])[0])
    vcc, vss = p['vcc'], p['vss']
    chan = collections.defaultdict(list)
    for g, a, b in p['transistors']:
        chan[a].append((g, b))
        chan[b].append((g, a))
    cand = [(n, chan[n][0][0], chan[n][0][1]) for n in sorted(charge)
            if len(chan[n]) == 1 and chan[n][0][1] not in (vcc, vss) and not p['pullup'][n]]

    raw = np.fromfile(prefix + '.nodes', dtype=np.uint8)
    X = np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES].astype(np.uint8)

    variants = {}
    for name, f in {
        'V1 q+=en?d:q            ': lambda en, d, q, k: en[k] * d[k] + (1 - en[k]) * q[k],
        'V2 q+=en?d_prev:q       ': lambda en, d, q, k: en[k] * d[k - 1] + (1 - en[k]) * q[k],
        'V3 q+=en_prev?d_prev:q  ': lambda en, d, q, k: en[k - 1] * d[k - 1] + (1 - en[k - 1]) * q[k],
        'V4 q+=(en|en_prev)?d_prev:q': lambda en, d, q, k: np.clip(en[k] + en[k - 1], 0, 1) * d[k - 1]
                                                          + (1 - np.clip(en[k] + en[k - 1], 0, 1)) * q[k],
    }.items():
        tot = 0
        failing = 0
        for n, e, d in cand:
            en, dd, q = X[:, e], X[:, d], X[:, n]
            k = np.arange(1, X.shape[0] - 1)
            pred = f(en, dd, q, k)
            v = int((pred.astype(np.uint8) != q[k + 1]).sum())
            tot += v
            failing += 1 if v else 0
        variants[name] = (tot, failing)

    for k, (tot, fail) in variants.items():
        print('%s total violations %8d, failing nodes %3d / %d' % (k, tot, fail, len(cand)))


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'out/a20k')
