#!/usr/bin/env python3
"""Slice builder: cut the extracted 6502 SPICE netlist down to the ABL/ABH
address-latch chain of the m2 trace.

Connectivity used for the cut is *channel* connectivity: two nodes are joined
by a MOS channel only through drain/source; the gate is a control terminal and
carries no current in SPICE (level-1 default has no overlap capacitance, the
extraction instead gives one lumped capacitor per node).  So a gate terminal
that lies outside the slice can be forced from the golden record without
changing the electrical problem at all.

  seeds    the 16 identity nodes ABL0..7 / ABH0..7 (the objects of study) and
           their 16 cross-coupled partners ablN / abhN (the "loads" in the
           task statement) -- these two together are the cross-gated bistable,
  + HOPS   every node d/s-reachable from a seed,
  +        the two-phase clock generator nodes read off the extraction around
           clk0 (1171),
  = N_solve.

  devices  every extracted device with drain or source in N_solve.
  forced   every other node touched (as d/s or as a gate) -> a voltage source
           in the deck, driven from out/m2.nodes.

The seed list is data, not a guess: the partner of a latch node is the widest
enhancement device that has the latch node on its gate and vss on its source,
i.e. the cross-coupled pull-down of the opposite side of the bistable.
"""
import collections

import spicenet as S

HOPS = 1
L_ID = [153, 107, 707, 825, 364, 1513, 1307, 28]
H_ID = [1062, 907, 768, 92, 668, 1128, 289, 429]
# the clock generator, read off the extraction:
#   clk0 -> z_358            (inverter)
#   clk0 -> z_519
#   z_1715 -> z_1399 -> n1105 -> cp1   (cp1 = phi1 rail)
#   clk0/z_358 -> z_1129 -> n1467 -> cclk, z_1129 also gates cclk's load
CLK_NODES = [1171, 358, 519, 1715, 1105, 1399, 710, 1129, 1467, 943]
CP1, CCLK, CLK0 = 710, 943, 1171
VSS, VDD = S.VSS, S.VDD
# the eight devices of the ABL0 / ABH0 chains, by extracted device name, for the
# drive-ratio instrument (found by inspection of the slice; see the report)
ABL0_PASS, ABL0_CROSS, ABL0_DATA, Q_PU, Q_PD = 'M2881', 'M2884', 'M2882', 'M2447', 'M2445'
ABH0_PASS, ABH0_CROSS, ABH0_DATA = 'M4551', 'M3284', 'M4544'


def partition(devs, caps, exact, tds):
    """SPICE devices and per-node capacitors, re-expressed in perfect6502 ids."""
    seed, unknown, clash = S.seed_map(devs, caps, exact)
    tok2id, unk2 = S.close_map(devs, tds, seed, unknown)
    D, dropped = [], []
    for x in devs:
        try:
            d, g, s = tok2id[x['d']], tok2id[x['g']], tok2id[x['s']]
        except KeyError:
            dropped.append(x['name'])
            continue
        D.append(dict(name=x['name'], d=d, g=g, s=s, model=x['model'],
                      w=x['w'], l=x['l']))
    C = collections.defaultdict(float)
    Cpair = []
    for c in caps:
        a, b = tok2id.get(c['a']), tok2id.get(c['b'])
        if a is None or b is None:
            continue
        if b == VSS:
            C[a] += c['fF']
        elif a == VSS:
            C[b] += c['fF']
        else:
            Cpair.append((a, b, c['fF']))
    return D, C, Cpair, dropped, tok2id


def lattice(inc, devs_by_id):
    """Recover the four nodes of each cross-gated bistable from the netlist.

    latch L  --cclk pass gate-->  q   (q_cclk_* or n676)
    latch L  --ADL/ABH pass gate-->  data node (out of the slice)
    L gates the cross-coupled pull-down of  P  (ablN / abhN)
    P gates the inverter  z   which gates q's depletion pull-up

    Nothing here is named: each step is "the device with this terminal on the
    node", so the list is data.
    """
    L = L_ID + H_ID
    q, z = {}, {}
    for nd in L:
        cand = [x for x in inc[nd] if x['g'] == CCLK]
        assert len(cand) == 1, (nd, cand)
        q[nd] = cand[0]['d'] if cand[0]['s'] == nd else cand[0]['s']
    for nd in L:
        cand = [x for x in inc[q[nd]]
                if x['model'] == 'dfet' and VDD in (x['d'], x['s'])
                and x['g'] != q[nd]]
        assert len(cand) == 1, (nd, cand)
        z[nd] = cand[0]['g']
    return q, z


def partners(devs_by_id):
    """partner of each latch node = its cross-coupled pull-down target."""
    P = {}
    for nd in L_ID + H_ID:
        cand = [x for x in devs_by_id.get(nd, [])
                if x['model'] == 'efet' and x['g'] == nd
                and VSS in (x['d'], x['s'])]
        if cand:
            P[nd] = max(cand, key=lambda x: x['w'])['d' if
                        max(cand, key=lambda x: x['w'])['s'] == VSS else 's']
    return P


def build(hops=HOPS, verbose=True):
    tds, pull = S.load_perfect()
    id2name, exact = S.load_names()
    devs, caps = S.load_spice()
    D, C, Cpair, dropped, tok2id = partition(devs, caps, exact, tds)

    RAILS = {VSS, VDD}
    inc = collections.defaultdict(list)
    for x in D:
        inc[x['d']].append(x)
        inc[x['s']].append(x)
    devs_by_id = collections.defaultdict(list)
    for x in D:
        devs_by_id[x['g']].append(x)

    P = partners(devs_by_id)
    q, z = lattice(inc, devs_by_id)
    seeds = set(L_ID) | set(H_ID) | set(P.values()) | set(q.values()) | set(z.values())

    seen = set(seeds)
    front = list(seeds)
    for _ in range(hops):
        nxt = []
        for n in front:
            for x in inc[n]:
                for o in (x['d'], x['s']):
                    if o in RAILS or o in seen:
                        continue
                    seen.add(o)
                    nxt.append(o)
        front = nxt
    core = set(seen)
    clk = set(CLK_NODES)
    solve = core | clk

    dev_in = [x for x in D if x['d'] in solve or x['s'] in solve]
    forced = set()
    for x in dev_in:
        for o in (x['d'], x['s'], x['g']):
            if o not in solve:
                forced.add(o)
    forced -= RAILS

    if verbose:
        print('slice: %d solved nodes, %d devices (%d efet / %d dfet), '
              '%d forced nodes'
              % (len(solve), len(dev_in),
                 sum(1 for x in dev_in if x['model'] == 'efet'),
                 sum(1 for x in dev_in if x['model'] == 'dfet'),
                 len(forced)))
        print('  seeds: %d latch + %d partner + %d q_cclk + %d precharge inverter'
              % (len(L_ID) + len(H_ID), len(P), len(q), len(z)))
        print('  dropped (unresolvable node token): %d' % len(dropped))
    return dict(solve=solve, core=core, clk=clk, dev=dev_in, forced=forced,
                P=P, Q=q, Z=z, netdevs=devs, caps=caps, id2name=id2name, pull=pull, C=C, Cpair=Cpair,
                tok2id=tok2id, dropped=dropped, D=D, tds=tds)


if __name__ == '__main__':
    b = build()
    print('solved:', ' '.join(sorted(b['id2name'][n] for n in b['solve'])))
    print('forced:', ' '.join(sorted(b['id2name'][n] for n in b['forced'])))
