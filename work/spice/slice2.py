#!/usr/bin/env python3
"""Second slice: the program counter's PCL/PCH registers, seeded by name.

Why a second slice is needed at all
-----------------------------------
`slice.py` cuts around the 16 address-latch identity nodes and grows one hop
over *channel* connectivity (d/s only -- the gate carries no current in this
extraction).  That subnetwork is closed: from the 16 identity nodes the
d/s-reachable set is 64 nodes and stops dead, so nothing that lives further
out can be reached by widening it.  The PCL/PCH group is one of those things:
the low/high halves of the program counter, 48 nodes, zero of them in slice 1.

This module builds the second slice the same way slice.py builds the first:
  seeds   every node whose perfect6502 name starts with pcl/pch (48 nodes:
          pcl0..7, pch0..7 and the pclp/pchp internal nodes that follow them),
  + HOPS  every node d/s-reachable from a seed,
  +       the two-phase clock generator nodes (as in slice.py),
  = N_solve, with everything else a solved node touches as a forced source.

Nothing about the seeds is a guess beyond the naming: the name table is
perfect6502's, and pcl/pch is the netlist's own label for the PC register
outputs.  HOPS is the one knob; `sizes()` prints the growth so it can be
chosen on data (the frontier size, not a hunch).

    python3 work/spice/slice2.py
"""
import collections
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import spicenet as S
import slice as SL

PREFIX = ('pcl', 'pch')
BIT_RE = re.compile(r'^(pcl|pch)p?(\d)')


def group_of(name):
    """(pcl|pch, bit) for a PC node, else None."""
    m = BIT_RE.match(name.lower())
    return (m.group(1), int(m.group(2))) if m else None


def seeds_of(id2name):
    return {nd for nd, nm in id2name.items() if nm.lower().startswith(PREFIX)}


def grown(base, hops):
    """channel closure of `base` over `hops` hops, rails excluded."""
    inc = base['inc']
    seen, front = set(base['seeds']), list(base['seeds'])
    for _ in range(hops):
        nxt = []
        for n in front:
            for x in inc[n]:
                for o in (x['d'], x['s']):
                    if o in S_RAILS or o in seen:
                        continue
                    seen.add(o)
                    nxt.append(o)
        front = nxt
    return seen


S_RAILS = {S.VSS, S.VDD}


def build(hops=SL.HOPS, verbose=True, roots=None):
    b = SL.build(verbose=False)
    id2name, D = b['id2name'], b['D']
    inc = collections.defaultdict(list)
    for x in D:
        inc[x['d']].append(x)
        inc[x['s']].append(x)
    seeds = seeds_of(id2name) if roots is None else set(roots)
    base = dict(inc=inc, seeds=seeds)
    core = grown(base, hops)
    clk = set(SL.CLK_NODES)
    solve = core | clk
    dev_in = [x for x in D if x['d'] in solve or x['s'] in solve]
    forced = set()
    for x in dev_in:
        for o in (x['d'], x['s'], x['g']):
            if o not in solve:
                forced.add(o)
    forced -= S_RAILS
    cpair = [(a, c, v) for (a, c, v) in b['Cpair'] if a in solve and c in solve]
    if verbose:
        print('slice2: %d seeds -> %d solved nodes, %d devices '
              '(%d efet / %d dfet), %d forced nodes, %d node caps, %d pair caps'
              % (len(seeds), len(solve), len(dev_in),
                 sum(1 for x in dev_in if x['model'] == 'efet'),
                 sum(1 for x in dev_in if x['model'] == 'dfet'),
                 len(forced),
                 sum(1 for nd in solve if b['C'][nd] > 0), len(cpair)))
    out = dict(b)
    out.update(solve=solve, core=core, clk=clk, dev=dev_in, forced=forced,
               Cpair=cpair, seeds=seeds, hops=hops)
    return out


def sizes():
    b = SL.build(verbose=False)
    id2name, D = b['id2name'], b['D']
    inc = collections.defaultdict(list)
    for x in D:
        inc[x['d']].append(x)
        inc[x['s']].append(x)
    seeds = seeds_of(id2name)
    print('%d seeds (pcl/pch), growth over channel hops:' % len(seeds))
    base = dict(inc=inc, seeds=seeds)
    prev = len(seeds)
    for h in range(1, 5):
        s = grown(base, h)
        devs = [x for x in D if x['d'] in s or x['s'] in s]
        forced = {o for x in devs for o in (x['d'], x['s'], x['g'])} - s - S_RAILS
        print('  hop %d: %4d solved (%+4d)  %4d devices  %4d forced'
              % (h, len(s), len(s) - prev, len(devs), len(forced)))
        if len(s) == prev:
            break
        prev = len(s)


if __name__ == '__main__':
    sizes()
    b = build(verbose=True)
    g = collections.Counter()
    for nd in b['seeds']:
        g[group_of(b['id2name'][nd])] += 1
    print('seed groups: %s' % dict(sorted(g.items())))
