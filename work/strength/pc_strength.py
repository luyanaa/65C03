#!/usr/bin/env python3
"""Judge the PCL/PCH slice with the strength model, and price its margin.

`work/spice/pc_run.py` asks ngspice.  This asks the discrete model of SPEC 9.16
on the same nodes, and answers the question the debt list actually poses --
*the keeper/precharge ratio*:

  * how many of the 48 PC nodes does a switch-level model get right, split by
    the phi2 sample gate;
  * what is the strength ratio of the two sides where a level is decided, i.e.
    how much of the group is decided at all.  On the address chain that ratio
    was >= 7.27:1 (479 decisions, tau=8 already breaks).  A group whose ratios
    sit near 1 is *not* a digital register: that is what a pass-gate precharge
    node with a weak keeper looks like, and it is the mechanical reason a
    two-valued L2 model cannot carry these bits;
  * agreement between the discrete model and ngspice on the same sample points,
    which separates "the model is wrong" from "the netlist is undecided".

    python3 work/strength/pc_strength.py               # m2, 80 halves
    python3 work/strength/pc_strength.py --halves=40 --hops=1
"""
import argparse
import collections
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, '..', 'spice'))
import swl
import spicenet as S
import slice2 as SL2
import gen_deck as G

T_HALF = 500e-9
VDD = 5.0
HI, LO = 0.9 * VDD, 0.1 * VDD


def margins(net, recs, nrec, watch):
    """Strength ratio of the two sides, over every settle, keep watched nodes.

    Returns the ratios, the watched nodes each decision set, and the smallest
    ratio seen in each half cycle -- the last one so that a wrong bit can be
    checked against the margin it was decided at.
    """
    got, where = [], []
    per_half, cur_ratios = {}, []
    orig = net.eval_cluster
    orig_half = net.half

    def half(v, prev, now, tau=1.0, P=2):
        cur_ratios.clear()
        out = orig_half(v, prev, now, tau=tau, P=P)
        per_half[len(per_half) + 1] = min(cur_ratios) if cur_ratios else float('inf')
        return out

    net.half = half

    def probe(members, v, tau, P=2):
        cur = max(v[n] for n in members)
        bu = bd = 0.0
        for n in members:
            for x in net.inc[n]:
                o = x['d'] if x['s'] == n else x['s']
                if o in members:
                    continue
                vg = v[x['g']]
                if not net._on(x, v[n], v[o], vg):
                    continue
                enh = (x['model'] == 'efet')
                ov = vg - min(v[n], v[o]) - swl.VT0[enh]
                s = net._wl(x) * (ov ** P)
                tgt = net._target(x, vg, v[o])
                if tgt >= cur - swl.EPS:
                    bu = max(bu, s)
                else:
                    bd = max(bd, s)
        mine = tuple(n for n in members if n in watch)
        if mine and bu > 0 and bd > 0:
            r = max(bu, bd) / min(bu, bd)
            got.append(r)
            where.append(mine)
            cur_ratios.append(r)
        return orig(members, v, tau, P)

    net.eval_cluster = probe
    try:
        swl.run(net, recs, nrec, watch=watch)
    finally:
        net.eval_cluster = orig
        net.half = orig_half
    return got, where, per_half


def spice_samples(tag, b, watch, nrec):
    """(names, sampled rows) from the deck pc_run.py left behind, or None."""
    path = os.path.join(S.REPO, 'work/out/spice', 'ratio_probe_%s.dat' % tag)
    if not os.path.exists(path):
        return None, None
    names, rows = None, []
    for ln in open(path):
        p = ln.split()
        if not p:
            continue
        if names is None:
            names = [x.strip() for x in p]
            continue
        rows.append([float(x) for x in p])
    idx = {round(r[0] / 1e-9): i for i, r in enumerate(rows)}
    have = len(rows) // int(round(T_HALF / 1e-9)) + 1
    nrec = min(nrec, have)
    smp = [rows[idx[round(h * T_HALF / 1e-9)]] for h in range(1, nrec + 1)]
    nm = G.deck_names(b)
    col = {nd: names.index('v(%s)' % nm[nd]) for nd in watch}
    return col, smp


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--trace', default='work/out/m2.nodes')
    ap.add_argument('--tag', default='pc')
    ap.add_argument('--halves', type=int, default=80)
    ap.add_argument('--hops', type=int, default=1)
    ap.add_argument('--save', default='pc', choices=('pc', 'adh', 'both'),
                    help='which nodes to judge; matches pc_run.py --save')
    a = ap.parse_args()

    b = SL2.build(hops=a.hops, verbose=True)
    pc = sorted(b['seeds'])
    adh = sorted(nd for nd, nm in b['id2name'].items()
                 if nm.lower() in tuple('adh%d' % i for i in range(8))
                 and nd in b['solve'])
    seeds = {'pc': pc, 'adh': adh, 'both': pc + adh}[a.save]
    net = swl.Net(build=b, verbose=False)
    rec_path = os.path.join(S.REPO, a.trace)
    recs = G.read_records(rec_path)
    nrec = min(a.halves, len(recs) - 1)

    rows = swl.run(net, recs, nrec, watch=seeds)
    e2, t2 = swl.score([r for r in rows if r['phi2']])
    e1, t1 = swl.score([r for r in rows if not r['phi2']])
    print('\nstrength model on %d PC nodes: phi2 %d/%d wrong, phi1 %d/%d wrong'
          % (len(seeds), e2, t2, e1, t1))
    bad = collections.Counter()
    for r in rows:
        for k, nd in enumerate(seeds):
            if r['bit'][k] != r['bits'][k]:
                bad[(b['id2name'][nd], 'phi2' if r['phi2'] else 'phi1')] += 1
    for (nm_, ph), c in bad.most_common(10):
        print('    %-10s %s %2d halves' % (nm_, ph, c))

    halved = sorted(set(r['h'] for r in rows
                        for k in range(len(seeds)) if r['bit'][k] != r['bits'][k]))
    print('  wrong bits fall in %d of %d half cycles%s'
          % (len(halved), nrec,
             (': ' + ' '.join(str(h) for h in halved[:24]) +
              (' ...' if len(halved) > 24 else '')) if halved else ''))

    got, where, per_half = margins(net, recs, nrec, set(pc))
    got.sort()
    n1 = sum(1 for x in got if x < 1.2)
    n2 = sum(1 for x in got if x < 2.0)
    n3 = sum(1 for x in got if x < 3.0)
    print('\ndecision margins in the same slice, %d scored decisions' % len(got))
    if got:
        print('  min %.2f  p10 %.2f  median %.2f  p90 %.2f  max %.2f'
              % (got[0], got[len(got) // 10], got[len(got) // 2],
                 got[(9 * len(got)) // 10], got[-1]))
    print('  undecided (<1.2:1) %d, (<2:1) %d, (<3:1) %d'
          % (n1, n2, n3))
    # the same decisions, tightest first, named by the watched nodes they set
    pairs = sorted(zip(got, where), key=lambda t: t[0])
    if pairs:
        print('  tightest decisions:')
        for ratio, w in pairs[:8]:
            print('    %6.2f:1  nodes=%s' %
                  (ratio, ','.join(b['id2name'][n] for n in w)))
    per = collections.defaultdict(list)
    for ratio, w in pairs:
        for n in w:
            per[n].append(ratio)
    tight = collections.Counter()
    for r in rows:
        m = per_half.get(r['h'], float('inf'))
        for k in range(len(seeds)):
            tight[('wrong' if r['bit'][k] != r['bits'][k] else 'right',
                   'margin<2' if m < 2.0 else 'margin>=2')] += 1
    print('  every sampled bit against the tightest margin of its half cycle:')
    for kind in ('wrong', 'right'):
        n_t, n_w = tight[(kind, 'margin<2')], tight[(kind, 'margin>=2')]
        print('    %-5s %5d samples   %5.1f%% of them under 2:1'
              % (kind, n_t + n_w, 100.0 * n_t / max(1, n_t + n_w)))
    print('  per-bit tightest margin (the 16 pcl/pch bits):')
    for gname in ('pcl', 'pch'):
        cells = []
        for bit in range(8):
            nds = [n for n in seeds if SL2.group_of(b['id2name'][n]) == (gname, bit)]
            rs = [r for n in nds for r in per.get(n, [])]
            cells.append('%s%d %.2f' % (gname, bit, min(rs) if rs else float('nan')))
        print('    ' + '  '.join(cells))

    col, smp = spice_samples(a.tag, b, seeds, nrec)
    nrec = min(nrec, len(smp or ()))
    if col is None:
        print('\n(no %s dat file -- run work/spice/pc_run.py --tag=%s first)'
              % (a.tag, a.tag))
        return 0
    agree = dis = 0
    mid_sp = collections.Counter()
    three = collections.Counter()
    for h in range(1, nrec + 1):
        r = rows[h - 1]
        for k, nd in enumerate(seeds):
            v = smp[h - 1][col[nd]]
            mid_sp['M' if LO < v < HI else ('H' if v >= HI else 'L')] += 1
            bit = 1 if v > VDD / 2 else 0
            if bit == r['bit'][k]:
                agree += 1
            else:
                dis += 1
            # who is the odd one out: golden, SPICE, or the strength model?
            g, m = r['bits'][k], r['bit'][k]
            grp = 'pc' if nd in set(pc) else 'adh'
            three[(grp, 'spice', bit == g, 'swl', m == g, 'each-other', bit == m)] += 1
    print('\nstrength model vs ngspice on the same samples: %d agree, %d differ (%.1f%%)'
          % (agree, dis, 100.0 * agree / (agree + dis)))
    for grp in ('pc', 'adh'):
        if not any(k[0] == grp for k in three):
            continue
        both_wrong = sum(n for k, n in three.items()
                         if k[0] == grp and not k[2] and not k[4] and k[6])
        only_sp = sum(n for k, n in three.items()
                      if k[0] == grp and not k[2] and k[4])
        only_sw = sum(n for k, n in three.items()
                      if k[0] == grp and k[2] and not k[4])
        tot = sum(n for k, n in three.items() if k[0] == grp)
        print('  vs the golden trace [%s, %d samples]: both models wrong on the '
              'same sample %d, only SPICE %d, only strength model %d'
              % (grp, tot, both_wrong, only_sp, only_sw))
    print('  ngspice level classes at those samples: %s'
          % ', '.join('%s=%d' % kv for kv in sorted(mid_sp.items())))
    ladder = collections.Counter(r['lv'][k] for r in rows for k in range(len(seeds)))
    print('  strength-model levels: %s'
          % ', '.join('%.0fV=%d' % kv for kv in sorted(ladder.items())))
    return 0


if __name__ == '__main__':
    sys.exit(main())
