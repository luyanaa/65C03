"""Derive latch enables from the *conducting cut* of the group at write time.

For a node with several channel transistors the old heuristic (gates touching q) gave
different patterns depending on which branch happened to be on.  The real condition is
the set of gates on the conducting cut between q and the rest of its group: those are
exactly the switches that must be closed for q to be written.
"""
import sys
import struct
import csv
import collections
import numpy as np
import nl

NODES = 1725
MAX_SAMPLES = 300


def group_cut(q, cur, touch, vcc, vss):
    """BFS the conducting group from q; return the gates of the cut edges."""
    seen = {q}
    stack = [q]
    cut = set()
    while stack:
        n = stack.pop()
        for g, other in touch[n]:
            if not cur.get(g, 0):
                cut.add(g)          # an off switch on the boundary
                continue
            if other in (vcc, vss) or other in seen:
                continue
            seen.add(other)
            stack.append(other)
    return frozenset(cut)


def analyse(ev_path, nodes_path, state_set, touch, vcc, vss):
    init = np.unpackbits(np.fromfile(nodes_path, dtype=np.uint8).reshape(-1, 216),
                         axis=1, bitorder='little')[0, :NODES].astype(np.uint8)
    cur = {i: int(init[i]) for i in range(NODES) if init[i]}
    conds = collections.defaultdict(collections.Counter)
    counts = collections.Counter()
    raw = open(ev_path, 'rb').read()
    off = 0
    while off + 4 <= len(raw):
        (n,) = struct.unpack_from('<I', raw, off)
        off += 4
        for _ in range(n):
            node, v = struct.unpack_from('<HB', raw, off)
            off += 3
            if node in state_set and counts[node] < MAX_SAMPLES:
                counts[node] += 1
                conds[node][group_cut(node, cur, touch, vcc, vss)] += 1
            cur[node] = v
    return conds


def main():
    p = nl.load_perfect6502()
    names = nl.load_v6502_names()
    nm = lambda i: names.get(i, ['n_%d' % i])[0]
    vcc, vss = p['vcc'], p['vss']
    state = [int(r['id']) for r in csv.DictReader(open('gen/state_table.csv'))]
    sset = set(state)
    touch = collections.defaultdict(list)
    for g, a, b in p['transistors']:
        touch[a].append((g, b))
        touch[b].append((g, a))

    total = collections.defaultdict(collections.Counter)
    for ev, nd in [('out/ev8k.ev', 'out/a20k.nodes'), ('out/kev.ev', 'out/kev.nodes')]:
        c = analyse(ev, nd, sset, touch, vcc, vss)
        for q, cnt in c.items():
            total[q].update(cnt)

    dist = collections.Counter()
    for q in state:
        c = total.get(q)
        if not c:
            dist['never written'] += 1
        elif len(c) == 1:
            k = len(next(iter(c)))
            dist['constant %d-gate cut' % k] += 1
        else:
            dist['varying (%d)' % len(c)] += 1
    print('state bits: %d' % len(state))
    for k, v in sorted(dist.items()):
        print('   %-24s %d' % (k, v))

    rows = []
    for q in state:
        c = total.get(q)
        if c and len(c) == 1:
            cut = next(iter(c))
            rows.append((q, nm(q), ' '.join(nm(x) for x in sorted(cut))))
    with open('gen/latch_cut.csv', 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['id', 'name', 'cut_gates'])
        w.writerows(rows)
    print('wrote gen/latch_cut.csv: %d bits with a constant conducting cut' % len(rows))


if __name__ == '__main__':
    main()
