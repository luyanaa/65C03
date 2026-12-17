"""Loaders for the three 6502 netlist sources.

1. perfect6502/netlist_6502.h   : 3288 enhancement transistors, 1725 nodes, static pullups
2. visual6502/nodenames.js      : node id -> semantic name (295 ids)
3. FPGA-netlist-tools/masks/6502/6502.spice : independent GDS re-extraction, 3410 efet + 1126 dfet, named nodes

The visual6502 node id space is identical to perfect6502's (verified in check_sources.py).
"""
import re, os, json
from collections import defaultdict

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, 'src')


def load_perfect6502():
    h = open(os.path.join(SRC, 'perfect6502', 'netlist_6502.h')).read()

    enum = h[h.index('enum {'):h.index('};', h.index('enum {'))]
    names = {}
    for line in enum.splitlines():
        m = re.match(r'^\s*(?:/\*\s*)?(\w+)\s*=\s*(\d+),?$', line.strip())
        if m:
            names[m.group(1)] = int(m.group(2))

    pu = h[h.index('netlist_6502_node_is_pullup[] = {'):]
    pu = pu[pu.index('{') + 1: pu.index('};')]
    pullup = [int(x) for x in re.findall(r'\d+', pu)]

    td = h[h.index('netlist_6502_transdefs[] = {'):]
    td = td[td.index('{') + 1: td.index('};')]
    transistors = [tuple(int(x) for x in m)
                   for m in re.findall(r'\{(\d+),\s*(\d+),\s*(\d+)\}', td)]

    return {
        'nodes': len(pullup),
        'pullup': pullup,
        'transistors': transistors,           # (gate, c1, c2)
        'named': names,                        # name -> id
        'vss': names['vss'],
        'vcc': names['vcc'],
    }


def load_v6502_names():
    """visual6502 nodenames.js -> {id: [names...]}"""
    s = open(os.path.join(SRC, 'v6502', 'nodenames.js')).read()
    body = s[s.index('{') + 1: s.rindex('}')]
    # strip // comments
    body = re.sub(r'//[^\n]*', '', body)
    pairs = re.findall(r'(?:"([^"]+)"|([A-Za-z_$][\w$.\[\]]*))\s*:\s*(\d+)', body)
    by_id = defaultdict(list)
    for q, ident, v in pairs:
        by_id[int(v)].append(q or ident)
    return dict(by_id)


# The six external *input* pads (the eight db pads are bidirectional and are
# handled separately by work/gen_flat.py).  Their driver is off-chip, so the
# netlist contains no pull-down path for them: any path enumeration reports
# "always 1", which is how `rdy` became `assign n[89] = ~1'b0;` (SPEC.md 9.9.7).
# Anything that decides "is this node computed or is it a boundary input?" must
# therefore treat these as boundary inputs.
CONTROL_PADS = ('clk0', 'irq', 'nmi', 'res', 'rdy', 'so')


def external_pads():
    """{name: node} for the external control/status input pads."""
    inv = {}
    for i, ns in load_v6502_names().items():
        for x in ns:
            inv.setdefault(x, i)
    return {n: inv[n] for n in CONTROL_PADS if n in inv}


def load_spice(path=None):
    """pmonta GDS extraction.  M<name> <drain> <gate> <source> <bulk> <efet|dfet>"""
    path = path or os.path.join(SRC, 'FPGA-netlist-tools', 'masks', '6502', '6502.spice')
    devs = []
    for ln in open(path):
        if ln[:1] in 'Mm' and len(ln.split()) >= 6:
            p = ln.split()
            devs.append((p[1], p[2], p[3], p[5]))
    return devs


def spice_edges(devs, keep_dfet=False):
    """Return (nodes, transistors) in the same (gate, c1, c2) form as perfect6502.
    Depletion transistors are pull-ups: drop them (they become the pullup flags)."""
    idx = {}
    def nid(n):
        if n not in idx:
            idx[n] = len(idx)
        return idx[n]
    trs = []
    for d, g, s, t in devs:
        if t == 'dfet' and not keep_dfet:
            continue
        trs.append((nid(g), nid(d), nid(s)))
    inv = {v: k for k, v in idx.items()}
    return idx, inv, trs


def canonical_name(i, names, extra=None):
    if i in names:
        n = sorted(names[i], key=lambda x: (x[0] in '#~', len(x)))[0]
        return n.lstrip('#~')
    if extra and i in extra:
        return extra[i]
    return 'n_%d' % i


def build_adj(nl):
    """node -> list of (role, transistor_index, other_node) where role in {'g','sd'}"""
    adj = defaultdict(list)
    for ti, (g, a, b) in enumerate(nl['transistors']):
        adj[a].append(('sd', ti, g, b))
        adj[b].append(('sd', ti, g, a))
        adj[g].append(('g', ti, a, b))
    return adj


if __name__ == '__main__':
    nl = load_perfect6502()
    nm = load_v6502_names()
    print('nodes', nl['nodes'], 'transistors', len(nl['transistors']))
    print('pullup nodes', sum(1 for x in nl['pullup'] if x))
    print('named ids', len(nm), 'named nodes', sum(1 for i in range(nl['nodes']) if i in nm))
    print('vcc', nl['vcc'], 'vss', nl['vss'])
    devs = load_spice()
    print('spice devices', len(devs), 'efet', sum(1 for d in devs if d[3] == 'efet'))
    miss = [i for i in range(nl['nodes']) if i not in nm]
    print('unnamed nodes:', len(miss))
