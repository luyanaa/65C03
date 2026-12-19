#!/usr/bin/env python3
"""Common extraction/parsing helpers for the ratio-study SPICE slice.

Two independent descriptions of the same transistor netlist are available in
this repo:

  A  src/perfect6502/netlist_6502.h
     The authoritative *boolean* model of the 6502 used by the L2 model that
     produced out/m2.nodes.  1725 nodes numbered 0..1724, 3288 enhancement
     transdefs {gate, c1, c2}, plus a per-node "is pullup" bitmap that records
     the depletion loads (they are *not* in transdefs).

  B  src/FPGA-netlist-tools/masks/6502/6502.spice
     An independent SPICE extraction of the same die (from 6502.ext / 6502.gds,
     technology "nmos"), 4536 devices with per-device W/L and 1765 per-node
     capacitors.

This module parses both and proves how B's node tokens map onto A's numbering
(exact-name lookup through work/gen/name_table.csv for the visual6502 names,
`n_<k>` -> k for the numeric ones, GND->558, Vdd->657), then closes the
remaining tokens by a role-preserving constraint propagation against A's
transdefs.  With the map in place B can be cut down to a slice of A's numbering.
"""
import csv
import os
import re
import collections

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
PERFECT = os.path.join(REPO, 'src/perfect6502/netlist_6502.h')
SPICE = os.path.join(REPO, 'src/FPGA-netlist-tools/masks/6502/6502.spice')
NAMETAB = os.path.join(REPO, 'work/gen/name_table.csv')

VSS, VDD = 558, 657


# --------------------------------------------------------------------------
# A: perfect6502
# --------------------------------------------------------------------------
def load_perfect():
    src = open(PERFECT).read()
    i = src.index('netlist_6502_transdefs[] = {')
    tds = [tuple(int(x) for x in m.groups())
           for m in re.finditer(r'\{(\d+), (\d+), (\d+)\}', src[i:])]
    j = src.index('netlist_6502_node_is_pullup[] = {')
    k = src.index('};', j)
    blk = re.sub(r'/\*.*?\*/', '', src[j:k], flags=re.S)
    pull = [int(x) for x in re.findall(r'\b\d+\b', blk.split('{', 1)[1])]
    return tds, pull


# --------------------------------------------------------------------------
# B: the SPICE extraction
# --------------------------------------------------------------------------
def _stitch(path, first):
    out, cur = [], None
    for ln in open(path):
        if ln.startswith(first):
            if cur:
                out.append(cur)
            cur = ln.strip()
        elif ln.startswith('+') and cur:
            cur += ' ' + ln[1:].strip()
    if cur:
        out.append(cur)
    return out


def load_spice():
    """Return (devices, caps).  Device dicts keep the *raw* node tokens."""
    devs = []
    for d in _stitch(SPICE, 'M'):
        p = d.split()
        kv = dict(x.split('=', 1) for x in p[6:] if '=' in x)
        devs.append(dict(name=p[0], d=p[1], g=p[2], s=p[3], b=p[4], model=p[5],
                         w=float(kv.get('w', 'nan')), l=float(kv.get('l', 'nan'))))
    caps = []
    for c in _stitch(SPICE, 'C'):
        p = c.split()
        val = p[3]
        if val.lower().endswith('ff'):
            fF = float(val[:-2])
        elif val.lower().endswith('pf'):
            fF = float(val[:-2]) * 1e3
        else:
            raise SystemExit('unexpected cap unit in %r' % c)
        caps.append(dict(name=p[0], a=p[1], b=p[2], fF=fF,
                         floating='FLOATING' in c))
    return devs, caps


# --------------------------------------------------------------------------
# node-token <-> perfect6502 id
# --------------------------------------------------------------------------
def load_names():
    rows = list(csv.DictReader(open(NAMETAB)))
    id2name = {int(r['id']): r['name'] for r in rows}
    exact = {}
    for r in rows:
        exact.setdefault(r['name'], int(r['id']))
    return id2name, exact


def seed_map(devs, caps, exact):
    """Resolve only what is unambiguous: n_<k>, exact visual6502 names, rails."""
    m = {}
    bad = []
    for t in {x['d'] for x in devs} | {x['g'] for x in devs} | {x['s'] for x in devs} \
            | {x['b'] for x in devs} | {c['a'] for c in caps} | {c['b'] for c in caps}:
        if t in ('GND', 'gnd!', 'VSS'):
            m[t] = VSS
        elif t in ('Vdd', 'VDD'):
            m[t] = VDD
        elif re.fullmatch(r'n_\d+', t):
            m[t] = int(t[2:])
        elif t in exact:
            m[t] = exact[t]
        else:
            bad.append(t)
    # injectivity: two tokens must not claim the same id
    inv = collections.defaultdict(list)
    for t, v in m.items():
        inv[v].append(t)
    clash = {v: ts for v, ts in inv.items() if len(ts) > 1}
    return m, sorted(bad), clash


def close_map(devs, tds, m, unknown):
    """Role-preserving constraint propagation.

    A spice device is (d, g, s, bulk) with the bulk always at GND.  A
    perfect6502 transdef is (gate, c1, c2) with c1/c2 unordered.  So a device
    matches a transdef up to the c1/c2 swap.  Whenever a spice device has
    exactly one unresolved terminal we look up every not-yet-consumed transdef
    that agrees with the resolved terminals in the right roles and take the id
    that the single free endpoint of those transdefs shares.  Iterate.
    """
    # index perfect devices: (role-assignment) -> set of ids at each position
    bypair = collections.defaultdict(list)          # (a,b) sorted -> transdefs
    for t in tds:
        bypair[tuple(sorted((t[1], t[2])))].append(t)
    bygate = collections.defaultdict(list)
    for t in tds:
        bygate[t[0]].append(t)

    assigned_ids = set(m.values())
    m = dict(m)
    unknown = set(unknown)
    progress = True
    while progress:
        progress = False
        for x in devs:
            if x['model'] != 'efet':
                continue
            toks = [x['d'], x['g'], x['s']]
            unk = [t for t in toks if t not in m]
            if len(unk) != 1:
                continue
            u = unk[0]
            d, g, s = toks
            cands = set()
            # gate known -> gate must be the transdef gate
            if g in m and d in m and s not in m:
                for t in bygate.get(m[g], []):
                    pair = (t[1], t[2])
                    if m[d] in pair:
                        other = pair[0] if pair[1] == m[d] else pair[1]
                        cands.add(other)
            elif g in m and s in m and d not in m:
                for t in bygate.get(m[g], []):
                    pair = (t[1], t[2])
                    if m[s] in pair:
                        other = pair[0] if pair[1] == m[s] else pair[1]
                        cands.add(other)
            elif d in m and s in m and g not in m:
                for t in bypair.get(tuple(sorted((m[d], m[s]))), []):
                    cands.add(t[0])
            cands -= assigned_ids
            if len(cands) == 1:
                v = cands.pop()
                m[u] = v
                assigned_ids.add(v)
                unknown.discard(u)
                progress = True
    return m, unknown


def icc(devs, caps, m):
    """Some tokens carry a '#': the extraction marks them as internal/floating."""
    return devs, caps
