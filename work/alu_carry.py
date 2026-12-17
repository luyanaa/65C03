"""Characterise the ALU carry chain from the netlist trace: for each carry node,
is its value a function of {prev carry, #(A+B)i, #A.Bi}?  Report the truth table and
how much of the input space the trace actually covers."""
import sys
import itertools
import numpy as np
import nl

NODES = 1725


def main(prefix):
    p = nl.load_perfect6502()
    names = nl.load_v6502_names()
    byname = {}
    for i, v in names.items():
        for x in v:
            byname.setdefault(x.lstrip('#~'), i)
    raw = np.fromfile(prefix + '.nodes', dtype=np.uint8)
    X = np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES][0::2].astype(np.uint8)

    chain = ['C01', 'C12', 'C23', 'C34', 'C45', 'C56', 'C67', 'C78']
    prev = 'CIN'          # carry into bit 0: node name in the netlist
    print('available C names:', [c for c in chain if c in byname])
    print('CIN-like names:', [k for k in byname if 'CIN' in k or k in ('C0', 'carry')])

    for i, c in enumerate(chain):
        if c not in byname:
            continue
        t = byname[c]
        # candidate inputs: previous carry + the two ALU term nodes of this bit
        cand = []
        if i == 0:
            for k in ('CIN', 'C0', '#C0'):
                if k in byname:
                    cand.append(byname[k])
        else:
            cand.append(byname[chain[i - 1]])
        for fmt in ('(A+B)%d', 'A.B%d'):
            k = fmt % i
            if k in byname:
                cand.append(byname[k])
        cand = [x for x in cand if x != t]
        code = np.zeros(X.shape[0], dtype=np.int64)
        for k in cand:
            code = (code << 1) | X[:, k]
        rows = {}
        for ccode, o in zip(code, X[:, t]):
            rows.setdefault(int(ccode), set()).add(int(o))
        incons = {k: v for k, v in rows.items() if len(v) > 1}
        full = 2 ** len(cand)
        print('%-4s node %4d inputs %-38s consistent=%s combos %d/%d'
              % (c, t, [names.get(k, ['n_%d' % k])[0] for k in cand],
                 not incons, len(rows), full))
        if not incons and len(cand) <= 3:
            for bits in itertools.product([0, 1], repeat=len(cand)):
                cc = 0
                for b in bits:
                    cc = (cc << 1) | b
                got = rows.get(cc)
                print('      %s -> %s' % (''.join(map(str, bits)), sorted(got) if got else 'unseen'))


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'out/a20k')
