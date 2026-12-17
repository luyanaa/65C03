"""Netlist statistics + cross-source check at the level of named nodes."""
import re
import numpy as np
import nl
from collections import Counter


def stats():
    p = nl.load_perfect6502()
    names = nl.load_v6502_names()
    vcc, vss = p['vcc'], p['vss']
    trs = p['transistors']
    uniq = set((g, frozenset((a, b))) for g, a, b in trs)

    deg = Counter()
    for g, a, b in trs:
        deg[a] += 1; deg[b] += 1; deg[g] += 1

    print('transistors (entries)      :', len(trs))
    print('transistors (unique)       :', len(uniq))
    print('nodes                      :', p['nodes'])
    print('nodes with static pull-up  :', int((np.array(p['pullup']) > 0).sum()))
    print('transistors with gate=vss  :', sum(1 for g, a, b in trs if g == vss))
    print('nodes with fan-out >= 10   :', sum(1 for n, d in deg.items() if d >= 10))
    print('max node degree            :', max(deg.values()))
    print('named nodes (visual6502)   :', sum(1 for i in range(p['nodes']) if i in names))
    print('unnamed nodes              :', sum(1 for i in range(p['nodes']) if i not in names))

    # how many nodes are touched by more than one *driver* (multi-driver / charge sharing)
    drv = Counter()
    for g, sd in uniq:
        parts = tuple(sd)
        a, b = parts[0], parts[-1]
        if b != vcc:
            drv[a] += 1
        if a != vcc:
            drv[b] += 1
    print('nodes with >3 channel connections:', sum(1 for n, d in drv.items() if d > 3))

    # GDS spice
    devs = nl.load_spice()
    e = [(d, g, s) for d, g, s, t in devs if t == 'efet']
    df = [(d, g, s) for d, g, s, t in devs if t == 'dfet']
    print('\nGDS spice: %d efet (%d unique), %d dfet'
          % (len(e), len(set((g, frozenset((d, s))) for d, g, s in e)), len(df)))
    print('GDS dfet with gate tied to a terminal:', sum(1 for d, g, s in df if g in (d, s)))
    print('GDS efet with gate tied to a terminal:', sum(1 for d, g, s in e if g in (d, s)))


def local_signature(p, names, node, depth=2):
    """Canonical description of a node's neighbourhood, independent of ids."""
    trs = p['transistors']
    adj = {}
    for i, (g, a, b) in enumerate(trs):
        adj.setdefault(a, []).append((i, 'sd', g, b))
        adj.setdefault(b, []).append((i, 'sd', g, a))
        adj.setdefault(g, []).append((i, 'g', a, b))

    def lbl(n):
        if n == p['vcc']:
            return 'VCC'
        if n == p['vss']:
            return 'VSS'
        return names.get(n, ['?'])[0].lstrip('#~') if n in names else ('PU' if p['pullup'][n] else 'n')

    def walk(n, d, seen):
        if d == 0:
            return (('PU' if p['pullup'][n] else '',),)
        out = []
        for i, role, x, y in adj.get(n, []):
            if role == 'g':
                out.append(('G', lbl(x), lbl(y)))
            else:
                out.append(('C', lbl(x), walk(y, d - 1, seen) if y not in seen and d > 1 else lbl(y)))
        return tuple(sorted(map(repr, out)))

    return walk(node, depth, {node})


def compare_sources():
    p = nl.load_perfect6502()
    devs = nl.load_spice()
    idx, inv, trs = nl.spice_edges(devs)
    deg_p = Counter()
    for g, a, b in p['transistors']:
        deg_p[a] += 1; deg_p[b] += 1
    deg_g = Counter()
    for g, a, b in trs:
        deg_g[a] += 1; deg_g[b] += 1
    shared = [n for n in p['named'] if n in idx and n not in ('vss', 'vcc')]
    same = sum(1 for n in shared if deg_p[p['named'][n]] == deg_g[idx[n]])
    print('\nnamed nodes present in both sources:', len(shared))
    print('  same number of efet channel connections: %d / %d' % (same, len(shared)))
    diff = [(n, deg_p[p['named'][n]], deg_g[idx[n]]) for n in shared
            if deg_p[p['named'][n]] != deg_g[idx[n]]]
    print('  differences (name, visual6502, GDS):', diff[:12])


if __name__ == '__main__':
    stats()
    compare_sources()
