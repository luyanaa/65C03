"""M1: freeze the state table of the 6502 netlist.

State set = charge-storage nodes (instrumented run) + cross-coupled pairs that the
charge instrumentation cannot see (both sides have static pull-ups).

For every state bit we record:
  id, name, class, pull-up, phase (which half cycle it changes on, from the trace),
  transitions, gating transistors (candidate latch enable), fan-out.

Output: gen/state_table.csv + a summary on stdout.
"""
import csv
import os
import sys
import collections
import numpy as np
import networkx as nx
import nl
from learn import local_support

NODES = 1725


def env_names(p, names):
    """Stable name for every node: visual6502 name, else a role-based name."""
    out = {}
    for i in range(p['nodes']):
        if i in names:
            out[i] = names[i][0].lstrip('#~')
        elif i == p['vcc']:
            out[i] = 'VCC'
        elif i == p['vss']:
            out[i] = 'VSS'
        else:
            out[i] = 'n%d' % i
    return out


def main(prefix, outdir):
    p = nl.load_perfect6502()
    names = nl.load_v6502_names()
    nm = env_names(p, names)
    vcc, vss = p['vcc'], p['vss']

    fl = np.loadtxt(prefix + '.float', dtype=np.int64)
    charge = set(int(i) for i in np.nonzero(fl[:, 2])[0])
    sup, gates, chan = local_support(p)
    g = nx.DiGraph()
    g.add_nodes_from(range(p['nodes']))
    for n in range(p['nodes']):
        for s in sup[n]:
            if s not in (vcc, vss) and s != n:
                g.add_edge(s, n)
    cut = g.copy()
    cut.remove_nodes_from(charge)
    pairs = set()
    for c in nx.strongly_connected_components(cut):
        if len(c) > 1:
            pairs |= set(c)
    state = sorted(charge | pairs)

    raw = np.fromfile(prefix + '.nodes', dtype=np.uint8)
    X = np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES]
    # X[0] = post-reset, X[k] = after step k ; odd step = clk0 falling
    diff = X[1:] != X[:-1]
    step = np.arange(1, X.shape[0])
    chg_odd = (diff & (step[:, None] % 2 == 1)).sum(axis=0)     # changed on falling clk0
    chg_even = (diff & (step[:, None] % 2 == 0)).sum(axis=0)    # changed on rising clk0

    # gating transistors per node
    tgates = collections.defaultdict(list)
    for gid, a, b in p['transistors']:
        if a in state and b not in (vcc, vss):
            tgates[a].append((gid, b))
        if b in state and a not in (vcc, vss):
            tgates[b].append((gid, a))

    rows = []
    for s in state:
        cls = 'charge' if s in charge else 'cross-coupled'
        gates_of = tgates.get(s, [])
        rows.append({
            'id': s,
            'name': nm[s],
            'class': cls,
            'pullup': int(p['pullup'][s]),
            'phase': 'phi1' if chg_odd[s] and not chg_even[s] else
                     ('phi2' if chg_even[s] and not chg_odd[s] else
                      ('both' if chg_odd[s] and chg_even[s] else 'static')),
            'changes_phi1': int(chg_odd[s]),
            'changes_phi2': int(chg_even[s]),
            'n_gates': len(gates_of),
            'enable_candidates': ' '.join(sorted(set(nm[g2] for g2, _ in gates_of)))[:120],
            'fanout': int(g.out_degree(s)),
        })

    os.makedirs(outdir, exist_ok=True)
    with open(os.path.join(outdir, 'state_table.csv'), 'w', newline='') as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
        w.writeheader()
        w.writerows(rows)

    print('state bits: %d (charge %d + cross-coupled %d)' % (len(rows), len(charge), len(pairs)))
    print('phase distribution:', dict(collections.Counter(r['phase'] for r in rows)))
    print('single gating transistor (clean latch): %d'
          % sum(1 for r in rows if r['n_gates'] == 1))
    print('no gating transistor (pure charge node): %d'
          % sum(1 for r in rows if r['n_gates'] == 0))
    print('with static pull-up: %d' % sum(1 for r in rows if r['pullup']))
    print('never change in this program: %d' % sum(1 for r in rows if r['phase'] == 'static'))
    print('\nfirst 12 rows:')
    for r in rows[:12]:
        print('  %4d %-18s %-13s %-5s gates=%-2d fanout=%-3d en=%s'
              % (r['id'], r['name'], r['class'], r['phase'], r['n_gates'], r['fanout'],
                 r['enable_candidates'][:50]))


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'out/a20k',
         sys.argv[2] if len(sys.argv) > 2 else 'gen')
