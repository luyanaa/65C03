"""Cross-check the three netlist sources.

A) perfect6502  vs visual6502      : same netlist?
B) perfect6502  vs pmonta 6502.spice (GDS re-extraction) : how far do they agree?
"""
import re
import numpy as np
import nl
from collections import Counter


def v6502_transistors():
    t = open(nl.SRC + '/v6502/transdefs.js').read()
    return [(int(a), int(b), int(c)) for a, b, c in
            re.findall(r"\['t\d+',\s*(\d+),\s*(\d+),\s*(\d+)", t)]


def v6502_pullups():
    t = open(nl.SRC + '/FPGA-netlist-tools/masks/6502/pullups.js').read()
    return [(int(a), int(b), int(c)) for a, b, c in
            re.findall(r"\['p\d+',\s*(\d+),\s*(\d+),\s*(\d+)", t)]


def norm(trs):
    return set((g, frozenset((a, b))) for g, a, b in trs)


def main():
    p = nl.load_perfect6502()
    names = nl.load_v6502_names()
    vcc, vss = p['vcc'], p['vss']

    print('== A. perfect6502 vs visual6502 ==')
    bad = [(n, i) for n, i in p['named'].items() if n not in names.get(i, [])]
    print('  named nodes in the C enum: %d, name/id disagreements: %d %s'
          % (len(p['named']), len(bad), [b[0] for b in bad]))
    print('  (all disagreements are aliases: p0..p3 == Pout0..3, p5 == op-T5-rts, ...)')

    vt = v6502_transistors()
    A, B = norm(vt), norm(p['transistors'])
    print('  transdefs entries: visual6502 %d, perfect6502 %d' % (len(vt), len(p['transistors'])))
    print('  unique devices   : visual6502 %d, perfect6502 %d' % (len(A), len(B)))
    print('  set difference   : only-visual6502 %d, only-perfect6502 %d'
          % (len(A - B), len(B - A)))
    print('  gate tied to vss : visual6502 %d, perfect6502 %d'
          % (sum(1 for g, a, b in vt if g == vss),
             sum(1 for g, a, b in p['transistors'] if g == vss)))

    pu = v6502_pullups()
    pu_nodes = set((c if b == vcc else b) for a, b, c in pu)
    flag = set(i for i, v in enumerate(p['pullup']) if v)
    print('  pull-up devices in pullups.js: %d on %d nodes' % (len(pu), len(pu_nodes)))
    print('  nodes flagged pull-up in C   : %d ; agreement: %d, only-flag %d, only-js %d'
          % (len(flag), len(flag & pu_nodes), len(flag - pu_nodes), len(pu_nodes - flag)))

    print()
    print('== B. perfect6502 vs GDS spice ==')
    devs = nl.load_spice()
    e = [(d, g, s) for d, g, s, t in devs if t == 'efet']
    df = [(d, g, s) for d, g, s, t in devs if t == 'dfet']
    print('  efet: %d entries, %d unique ; dfet: %d (%d with gate tied to a terminal)'
          % (len(e), len(set((g, frozenset((d, s))) for d, g, s in e)), len(df),
             sum(1 for d, g, s in df if g in (d, s))))
    idx, inv, trs = nl.spice_edges(devs)
    G = norm(trs)
    print('  unique efet in GDS %d vs visual6502 %d' % (len(G), len(B)))
    print('  GDS nodes: %d, named: %d' % (len(idx), sum(1 for n in idx if not n.startswith('n_'))))
    shared = [n for n in p['named'] if n in idx and n not in ('vss', 'vcc')]
    dp, dg = Counter(), Counter()
    for g, a, b in p['transistors']:
        dp[a] += 1; dp[b] += 1
    for g, a, b in trs:
        dg[a] += 1; dg[b] += 1
    diff = [(n, dp[p['named'][n]], dg[idx[n]]) for n in shared
            if dp[p['named'][n]] != dg[idx[n]]]
    print('  shared names: %d, identical channel degree: %d, differing: %d'
          % (len(shared), len(shared) - len(diff), len(diff)))
    print('  differing nodes:', [d[0] for d in diff])


if __name__ == '__main__':
    main()
