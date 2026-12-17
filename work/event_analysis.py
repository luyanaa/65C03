"""M4: event-level analysis of the latch enables.

Reads out/ev8k.ev (per half cycle: the ordered list of node updates produced by the
simulator) and, for every state bit, records the values of its neighbouring gate
signals *at the moment it was written*.  If a state bit is always written under the
same gate condition, that condition is its latch enable.
"""
import sys
import struct
import collections
import numpy as np
import nl

NODES = 1725


def main(ev_path, nodes_path, state_csv):
    p = nl.load_perfect6502()
    names = nl.load_v6502_names()
    nm = lambda i: names.get(i, ['n_%d' % i])[0]
    vcc, vss = p['vcc'], p['vss']

    import csv
    state = [int(r['id']) for r in csv.DictReader(open(state_csv))]
    state_set = set(state)

    chan = collections.defaultdict(list)      # node -> [(gate, other)]
    for g, a, b in p['transistors']:
        chan[a].append((g, b))
        chan[b].append((g, a))

    init = np.unpackbits(np.fromfile(nodes_path, dtype=np.uint8).reshape(-1, 216),
                         axis=1, bitorder='little')[0, :NODES].astype(np.uint8)
    cur = {i: int(init[i]) for i in range(NODES) if init[i]}

    def val(n):
        return cur.get(n, 0)

    # condition at write time, per state node
    conds = collections.defaultdict(collections.Counter)
    data = collections.defaultdict(collections.Counter)
    updates = collections.Counter()

    raw = open(ev_path, 'rb').read()
    off = 0
    nsteps = 0
    while off + 4 <= len(raw):
        (n,) = struct.unpack_from('<I', raw, off)
        off += 4
        for _ in range(n):
            node, v = struct.unpack_from('<HB', raw, off)
            off += 3
            if node in state_set:
                # enable condition: gates that are high on the transistors touching q
                hi = tuple(sorted(g for g, _ in chan[node] if g not in (vcc, vss) and val(g)))
                conds[node][hi] += 1
                data[node][v] += 1
                updates[node] += 1
            cur[node] = v
        nsteps += 1

    print('steps: %d, state bits with at least one write: %d / %d'
          % (nsteps, len(conds), len(state)))
    dist = collections.Counter()
    for q in state:
        c = conds.get(q)
        if not c:
            dist['never written'] += 1
        elif len(c) == 1:
            hi = next(iter(c))
            dist['constant %d-gate' % len(hi)] += 1
        else:
            dist['varying (%d patterns)' % len(c)] += 1
    for k, v in sorted(dist.items()):
        print('   %-24s %d' % (k, v))

    # latch table for constant-enable bits
    clocks = {'cp1', 'cclk', 'clk1', 'clk2', 'clk0'}
    rows = []
    for q in state:
        c = conds.get(q)
        if not c or len(c) != 1:
            continue
        hi = next(iter(c))
        if len(hi) != 1:
            continue
        en = hi[0]
        d = chan[q][0][1] if len(chan[q]) == 1 else None
        rows.append({'id': q, 'name': nm(q), 'enable': nm(en), 'data': nm(d) if d is not None else '',
                     'class': 'clock' if nm(en) in clocks else 'logic',
                     'writes': updates[q]})
    import csv as _csv
    with open('gen/latch_table.csv', 'w', newline='') as f:
        w = _csv.DictWriter(f, fieldnames=['id', 'name', 'enable', 'data', 'class', 'writes'])
        w.writeheader(); w.writerows(rows)
    print('\nlatch table: %d bits written to gen/latch_table.csv' % len(rows))
    print('  clock-gated: %d, logic-gated: %d'
          % (sum(1 for r in rows if r['class'] == 'clock'), sum(1 for r in rows if r['class'] == 'logic')))
    print('  with a single data node: %d' % sum(1 for r in rows if r['data']))

    print('\nexamples of constant single-gate latches:')
    shown = 0
    for q in state:
        c = conds.get(q)
        if c and len(c) == 1:
            hi = next(iter(c))
            if len(hi) == 1:
                print('   %-18s en=%-12s writes=%d' % (nm(q), nm(hi[0]), updates[q]))
                shown += 1
                if shown >= 12:
                    break


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'out/ev8k.ev',
         sys.argv[2] if len(sys.argv) > 2 else 'out/a20k.nodes',
         sys.argv[3] if len(sys.argv) > 3 else 'gen/state_table.csv')
