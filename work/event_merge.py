"""M4c: merged event analysis over several runs (AllSuiteA + Klaus).

Each run contributes its own event log; a state bit is only accepted as a clean
latch if every write in *every* run happens under the same gate condition.
"""
import sys
import struct
import csv
import collections
import numpy as np
import nl

NODES = 1725


def analyse(ev_path, nodes_path, state_set, chan, vcc, vss):
    init = np.unpackbits(np.fromfile(nodes_path, dtype=np.uint8).reshape(-1, 216),
                         axis=1, bitorder='little')[0, :NODES].astype(np.uint8)
    cur = {i: int(init[i]) for i in range(NODES) if init[i]}
    conds = collections.defaultdict(collections.Counter)
    updates = collections.Counter()
    raw = open(ev_path, 'rb').read()
    off = 0
    while off + 4 <= len(raw):
        (n,) = struct.unpack_from('<I', raw, off)
        off += 4
        for _ in range(n):
            node, v = struct.unpack_from('<HB', raw, off)
            off += 3
            if node in state_set:
                hi = tuple(sorted(g for g, _ in chan[node] if g not in (vcc, vss) and cur.get(g, 0)))
                conds[node][hi] += 1
                updates[node] += 1
            cur[node] = v
    return conds, updates


def main():
    p = nl.load_perfect6502()
    names = nl.load_v6502_names()
    nm = lambda i: names.get(i, ['n_%d' % i])[0]
    vcc, vss = p['vcc'], p['vss']
    state = [int(r['id']) for r in csv.DictReader(open('gen/state_table.csv'))]
    sset = set(state)
    chan = collections.defaultdict(list)
    for g, a, b in p['transistors']:
        chan[a].append((g, b))
        chan[b].append((g, a))

    runs = [('out/ev8k.ev', 'out/a20k.nodes'), ('out/kev.ev', 'out/kev.nodes')]
    total = collections.defaultdict(collections.Counter)
    writes = collections.Counter()
    for ev, nd in runs:
        c, u = analyse(ev, nd, sset, chan, vcc, vss)
        for q, cnt in c.items():
            total[q].update(cnt)
        writes.update(u)

    dist = collections.Counter()
    for q in state:
        c = total.get(q)
        if not c:
            dist['never written'] += 1
        elif len(c) == 1:
            dist['constant %d-gate' % len(next(iter(c)))] += 1
        else:
            dist['varying'] += 1
    print('state bits: %d' % len(state))
    for k, v in sorted(dist.items()):
        print('   %-18s %d' % (k, v))

    clocks = {'cp1', 'cclk', 'clk1', 'clk2', 'clk0'}
    rows = []
    for q in state:
        c = total.get(q)
        if not c or len(c) != 1:
            continue
        hi = next(iter(c))
        if len(hi) != 1:
            continue
        en = hi[0]
        rows.append({'id': q, 'name': nm(q), 'enable': nm(en),
                     'data': nm(chan[q][0][1]) if len(chan[q]) == 1 else '',
                     'class': 'clock' if nm(en) in clocks else 'logic',
                     'writes': writes[q]})
    with open('gen/latch_table.csv', 'w', newline='') as f:
        w = csv.DictWriter(f, fieldnames=['id', 'name', 'enable', 'data', 'class', 'writes'])
        w.writeheader(); w.writerows(rows)
    print('clean single-gate latches: %d (clock %d, logic %d)'
          % (len(rows), sum(1 for r in rows if r['class'] == 'clock'),
             sum(1 for r in rows if r['class'] == 'logic')))


if __name__ == '__main__':
    main()
