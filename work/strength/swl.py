#!/usr/bin/env python3
"""Discrete strength model (Bryant switch level) for the ABL/ABH address latch.

Why this file exists
--------------------
SPEC 9.13 measured that the 16 address latches are *not* precharge-shaped, and
SPEC 9.15 measured in ngspice that they are **ratio-deterministic**: the cross
pull-down beats the data pass gate by 9.0:1 (ABL) / 6.3:1 (ABH), every decision
is won by >= 6:1, and the two levels are VDD-VT0 = 4.0 V (a high delivered
through a pass gate) and 0..0.17 V (a ratio-decided low).  So the reason the L2
model collapses these nodes to 0 is not the netlist: it is that a two-valued
boolean has no place to put "charge held on a 70 fF node".

This is the replacement the SPEC asks for: a switch-level model with a small
*level ladder* and a *strength* per conducting path, evaluated to a fixed point
once per half cycle.  Nothing here is synthesizable -- it is a reference model,
allowed to be slow and analog-ish, whose only job is to predict the 16 pins.

The physics, in the order it is used
------------------------------------
1. A MOS conducts between d and s when Vgs > VT0, with the *lower* terminal as
   the source (an NMOS is symmetric).  Current ~ KP/2 * (W/L) * overdrive**P,
   P = 2 (level 1, saturation).  KP cancels in every comparison, so strengths
   are reported in units of KP/2.
2. A conducting device pulls its higher terminal *toward* the lower one.  What
   it can deliver upward is capped by the gate: an enhancement pass gate stops
   at V(gate) - VT0 (source follower), a depletion load (VT0 = -3 V, gate below
   its source) delivers its other terminal as-is.
3. Per node the pulling paths are ranked by strength.  The strongest wins and
   sets the node's level; a tie leaves the node on its *charge* (the value it
   held), which is the one piece of state a two-valued model cannot express.
4. Deliverable levels are built from {0, VDD} by repeated `min(other, Vg-VT0)`,
   so they land on a 4-rung ladder {0, 3, 4, 5} V -- exactly the populations the
   ngspice run measured.  No level is invented; every one is a gate minus a
   threshold.

Nothing is fitted to the trace except (optionally) the win threshold `tau` and
the exponent `P`; both are reported, and the physical values (tau = 1, P = 2)
are what the committed defaults use.

Driver: run_strength.py (fit on one trace, validate on the others).
"""
import collections
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'spice'))

import slice as SL                                            # noqa: E402
import spicenet as S                                          # noqa: E402

VDD = 5.0
VT_E = 1.0          # .model efet NMOS level=1 vt0=1.0
VT_D = -3.0         # .model dfet NMOS level=1 vt0=-3.0
VT0 = {True: VT_E, False: VT_D}      # keyed by "is enhancement"
EPS = 1e-6

L_ID, H_ID = SL.L_ID, SL.H_ID
LATCH = L_ID + H_ID
CLK0, CP1, CCLK = SL.CLK0, SL.CP1, SL.CCLK
PHI2_NODE = 421


class Net:
    """The slice as a strength-level netlist: nodes, devices, capacitance."""

    def __init__(self, build=None, verbose=False):
        b = build or SL.build(verbose=verbose)
        self.b = b
        self.solve = set(b['solve'])
        self.forced = set(b['forced'])
        self.devs = [x for x in b['dev']]
        self.C = b['C']
        self.id2name = b['id2name']
        # every node a device can move: d/s terminals plus the rails
        self.inc = collections.defaultdict(list)
        for x in self.devs:
            for t in (x['d'], x['s']):
                if t in self.solve or t in (S.VSS, S.VDD):
                    self.inc[t].append(x)
        self.order = sorted(self.solve)
        # clk0 is inside the slice but is an *input*: the deck drives it from the
        # trace.  Everything else in `forced` is a boundary source as well.
        self.driven = set(self.forced) | {CLK0}
        assert CLK0 in self.solve, 'clk0 must be a solved node'
        for nd in self.driven:
            assert nd not in (S.VSS, S.VDD)
        self.unknown = [nd for nd in self.order if nd not in self.driven]

    # -- one device -------------------------------------------------------
    @staticmethod
    def _wl(x):
        return x['w'] / x['l']

    def strength(self, x, vg, vs, P=2):
        """KP/2-normalised saturation current of one device, source at vs."""
        enh = (x['model'] == 'efet')
        ov = vg - vs - VT0[enh]
        if ov <= 0.0:
            return 0.0
        return self._wl(x) * (ov ** P)

    def deliver(self, x, vg, vo):
        """Level this device can hold on its far terminal (the higher one)."""
        if x['model'] == 'dfet':
            return vo
        return max(0.0, min(vo, vg - VT_E))

    # -- one settle -------------------------------------------------------
    def _on(self, x, vn, vo, vg):
        """Is the channel conducting?  Source = the lower terminal."""
        enh = (x['model'] == 'efet')
        return vg - min(vn, vo) - VT0[enh] > 0.0

    def _target(self, x, vg, vo):
        """Level this device asserts on the far (higher) terminal."""
        if x['model'] == 'dfet':
            return vo
        return max(0.0, min(vo, vg - VT_E))

    def clusters(self, v):
        """Union-find over the unknown nodes, joined by ON channels.

        This is the step the first two versions of this engine got wrong.  An ON
        transistor does not "pull one node toward the other's present value"; it
        merges the two nodes into one equipotential region, and *then* the
        strongest path to a supply sets the region's level.  Without the merge,
        a chain of two pass gates (n1668 -> n705 -> ABH0, all ON during phi1)
        evaluates as two independent tug-of-war contests and dies, while the
        circuit simply charges both nodes to VDD-VT0.
        """
        parent = {n: n for n in self.unknown}

        def find(a):
            while parent[a] != a:
                parent[a] = parent[parent[a]]
                a = parent[a]
            return a

        for x in self.devs:
            a, b = x['d'], x['s']
            if a not in parent or b not in parent:
                continue
            if self._on(x, v[a], v[b], v[x['g']]):
                ra, rb = find(a), find(b)
                if ra != rb:
                    parent[max(ra, rb)] = min(ra, rb)
        cl = collections.defaultdict(list)
        for n in self.unknown:
            cl[find(n)].append(n)
        return cl

    def eval_cluster(self, members, v, tau, P=2):
        """Level of one equipotential region: strongest supply path wins."""
        cur = max(v[n] for n in members)
        best_up = (0.0, None)
        best_dn = (0.0, None)
        for n in members:
            for x in self.inc[n]:
                o = x['d'] if x['s'] == n else x['s']
                if o in members:
                    continue                       # internal: same region
                vg = v[x['g']]
                if not self._on(x, v[n], v[o], vg):
                    continue
                enh = (x['model'] == 'efet')
                ov = vg - min(v[n], v[o]) - VT0[enh]
                s = self._wl(x) * (ov ** P)
                tgt = self._target(x, vg, v[o])
                if tgt >= cur - EPS:
                    if s > best_up[0]:
                        best_up = (s, tgt)
                else:
                    if s > best_dn[0]:
                        best_dn = (s, tgt)
        if best_up[1] is None and best_dn[1] is None:
            return None, 'charge'                  # no path to any supply
        if best_dn[1] is None:
            return best_up[1], 'up'
        if best_up[1] is None:
            return best_dn[1], 'down'
        if best_up[0] > tau * best_dn[0]:
            return best_up[1], 'up'
        if best_dn[0] > tau * best_up[0]:
            return best_dn[1], 'down'
        return None, 'tie'                         # tie: charge retained

    def settle(self, v, tau=1.0, P=2, iters=200, trace=None):
        """Iterate the cluster resolution to a fixed point.  v is mutated."""
        for it in range(iters):
            changed = 0
            cl = self.clusters(v)
            for root in sorted(cl):
                members = cl[root]
                lv, why = self.eval_cluster(members, v, tau, P)
                if lv is None:
                    # no path to a supply (or a tie): the region is left on its
                    # charge.  Physically a merged region shares that charge, so
                    # the level is the C-weighted mean -- this is the one place
                    # the model is analog rather than a ladder.
                    if why in ('charge', 'tie') and len(members) > 1:
                        tot = sum(self.C[n] for n in members)
                        if tot <= 0.0:
                            continue
                        avg = sum(self.C[n] * v[n] for n in members) / tot
                        for n in members:
                            if abs(avg - v[n]) > EPS:
                                v[n] = avg
                                changed += 1
                    continue
                for n in members:
                    if abs(lv - v[n]) > EPS:
                        v[n] = lv
                        changed += 1
                if trace is not None:
                    trace.append((it, root, members, lv, why))
            if changed == 0:
                return v, dict(iters=it + 1, converged=True, oscillating=False)
        return v, dict(iters=iters, converged=False, oscillating=True)

    # -- one half cycle ---------------------------------------------------
    def half(self, v, rec_prev, rec_now, tau=1.0, P=2):
        """One half cycle = two settles, in the deck's own time order.

        The deck (gen_deck.py) moves the 18 boundary sources to record h-1 at
        t = 0..20 ns but switches clk0 only at 50..90 ns, and the sample is at
        the end of the half.  That order is not cosmetic: the ngspice waveform
        shows the data pass gate charging ABH0 from 0 to 2.7 V *before* cclk has
        risen at all (cclk needs ~200 ns: 21 pF), and only then does the latch
        regenerate (ABH0 high -> abh0 low -> z high -> q precharged high).  A
        single settle at the end-of-half configuration sees the opposite: q
        pulled down by abh0, so it keeps the old state -- the same "one settle is
        not enough" lesson as L1_BUS, one level down.

        So: (A) data first, clock still at its previous level; (B) then the edge.
        """
        for nd in self.forced:
            v[nd] = VDD * rec_prev[nd]
        _, info_a = self.settle(v, tau=tau, P=P)
        v[CLK0] = VDD * rec_now[CLK0]
        v, info_b = self.settle(v, tau=tau, P=P)
        info_b['iters'] = info_a['iters'] + info_b['iters']
        info_b['converged'] = info_a['converged'] and info_b['converged']
        return v, info_b


def run(net, recs, nrec, tau=1.0, P=2, watch=None):
    """Replay a golden trace through the strength model, half by half.

    `watch` is the node list the rows report on; it defaults to the 16 address
    latches, and any other slice (slice2, the PC group) passes its own seeds.
    """
    watch = list(LATCH if watch is None else watch)
    v = {nd: VDD * recs[0][nd] for nd in net.solve}
    v[S.VDD], v[S.VSS] = VDD, 0.0
    rows = []
    for h in range(1, nrec + 1):
        v, info = net.half(v, recs[h - 1], recs[h], tau=tau, P=P)
        lv = [v[nd] for nd in watch]
        bit = [1 if x > VDD / 2 else 0 for x in lv]
        rows.append(dict(h=h, phi2=recs[h][PHI2_NODE], lv=lv, bit=bit,
                         bits=[recs[h][nd] for nd in watch],
                         conv=info['converged'], iters=info['iters']))
    return rows


def score(rows, phi2_only=False):
    err = tot = 0
    for r in rows:
        if phi2_only and not r['phi2']:
            continue
        for k in range(len(r['bit'])):
            tot += 1
            err += (r['bit'][k] != r['bits'][k])
    return err, tot
