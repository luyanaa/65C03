#!/usr/bin/env python3
"""Sample the SPICE slice at the contract's post-edge point and tabulate it
against the golden boolean trace.

Sample point: t = h * T_HALF, i.e. the end of identity half cycle h -- the same
instant at which gen_pad_cosim.v reads nd_dbg[ABLn]/nd_dbg[ABHn] (after the
clk0 toggle, after the clock pulse, before the next toggle).

Cleanliness, per the task's definition, with VDD = 5 V:
    high       V > 0.9 * VDD  (= 4.5 V)
    low        V < 0.1 * VDD  (= 0.5 V)
    intermediate  anything else
"""
import collections
import os
import sys

import spicenet as S

T_HALF = 500e-9
VDD = 5.0
HI, LO = 0.9 * VDD, 0.1 * VDD
PHI2_NODE = 421          # clk2out, the sample gate of the contract
CP1, CCLK, CLK0 = 710, 943, 1171
L_ID = [153, 107, 707, 825, 364, 1513, 1307, 28]
H_ID = [1062, 907, 768, 92, 668, 1128, 289, 429]
LATCH = L_ID + H_ID
LNAME = (['ABL%d' % i for i in range(8)] + ['ABH%d' % i for i in range(8)])


def read_records(path=None):
    path = path or os.path.join(S.REPO, 'work/out/m2.nodes')
    data = open(path, 'rb').read()
    out = []
    for i in range(len(data) // 216):
        r = data[i * 216:(i + 1) * 216]
        out.append([(r[nd >> 3] >> (nd & 7)) & 1 for nd in range(1725)])
    return out


def read_wrdata(path):
    rows, names = [], None
    for ln in open(path):
        p = ln.split()
        if not p:
            continue
        if names is None:
            names = p
            continue
        rows.append([float(x) for x in p])
    return names, rows


def sample(rows, nrec):
    """value of each column at t = h*T_HALF, h = 1..nrec (linearize grid = 1 ns)"""
    idx = {}
    for i, r in enumerate(rows):
        idx[round(r[0] / 1e-9)] = i
    out = []
    for h in range(1, nrec + 1):
        k = round(h * T_HALF / 1e-9)
        if k not in idx:
            raise SystemExit('sample point %d ns missing from the tran grid' % k)
        out.append(rows[idx[k]])
    return out


def cls(v):
    if v > HI:
        return 'H'
    if v < LO:
        return 'L'
    return 'M'


def main(tag='prev', nrec=80, rec_path=None):
    names, rows = read_wrdata(os.path.join(S.REPO,
                                           'work/out/spice/ratio_tran_%s.dat' % tag))
    cols = [n.strip() for n in names]
    def col(v):
        return cols.index(v)
    recs = read_records(rec_path)
    smp = sample(rows, nrec)
    # map node id -> column, using the deck's own node naming (nABL0 ...)
    import spicenet as S2
    import slice as SL
    b = SL.build(verbose=False)
    tok_of = {}
    for tok, nd in b['tok2id'].items():
        tok_of.setdefault(nd, []).append(tok)
    # the deck name for a latch node is the extraction token (nABL0)
    deckname = {}
    for nd in LATCH:
        cand = [c for c in sorted(tok_of.get(nd, [])) if c not in ('GND', 'gnd!')]
        deckname[nd] = 'v(%s)' % cand[0]

    res = dict(rows=[], pernode=collections.Counter(), half_clean=0,
               half_bad=[], nrec=nrec)
    for h in range(1, nrec + 1):
        r = smp[h - 1]
        phi2 = recs[h][PHI2_NODE]
        row = dict(h=h, phi2=phi2, lv={}, bits={}, cl={})
        for k, nd in enumerate(LATCH):
            v = r[col(deckname[nd])]
            row['lv'][k] = v
            row['bits'][k] = recs[h][nd]
            row['cl'][k] = cls(v)
            res['pernode'][(k, row['cl'][k])] += 1
        res['rows'].append(row)
    return res, cols, smp, recs


if __name__ == '__main__':
    tag = sys.argv[1] if len(sys.argv) > 1 else 'prev'
    res, cols, smp, recs = main(tag)
    for h in range(1, res['nrec'] + 1):
        r = res['rows'][h - 1]
        print('half %2d phi2=%d' % (h, r['phi2']),
              ' '.join('%s=%.2f/%d%s' % (LNAME[k], r['lv'][k], r['bits'][k],
                                         r['cl'][k]) for k in range(16)))
