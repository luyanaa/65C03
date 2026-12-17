#!/usr/bin/env python3
"""fit_slot.py -- fit the per-latch *capture slot* of the half-cycle schedule.

gen_seq.py SEQ_MODE=3 evaluates one half cycle as

    settle -> commit slot 0 -> flip the clock chain -> settle -> commit slot 1
           -> settle -> commit slot 2 -> settle

Which slot a latch node belongs to is a structural property of the netlist (the
phase that drives its pass gate), so it can be *fitted* from the golden trace
instead of guessed: run the model once with every latch forced into slot s, and
the records where a latch then matches the transistor-level trace are exactly the
transitions where slot s is right for that latch.

Nothing accumulates (teacher forcing), so the three runs are independent.
Output: gen/latch_slot.csv, and a report of the fit quality.
"""
import csv
import os
import subprocess
import sys

NODES, Q = 1725, 410
GOLD = 'out/m2.nodes'


def q_nodes():
    import re
    flat = open('gen/nl6502_flat.v').read()
    pairs = sorted((int(b), int(a)) for a, b in
                   re.findall(r'assign nd\[(\d+)\] = q\[(\d+)\];\s*// latch', flat))
    return [n for k, n in pairs]


def gold_latches(qn):
    d = open(GOLD, 'rb').read()
    n = len(d) // 216
    out = []
    for r in range(n):
        blk = d[r * 216:(r + 1) * 216]
        bits = 0
        for k, node in enumerate(qn):
            if (blk[node >> 3] >> (node & 7)) & 1:
                bits |= 1 << k
        out.append(bits)
    return out[1:]                       # predictions are for records r+1


MODE = os.environ.get('SEQ_MODE', '3')
NSLOT = int(os.environ.get('NSLOT', '3'))


def run(slot):
    env = dict(os.environ, SEQ_MODE=MODE, ALL_SLOT=str(slot),
               SEQ_OUT='gen/nl6502_seq.v')
    subprocess.run([sys.executable, 'gen_seq.py'], check=True, env=env,
                   stdout=subprocess.DEVNULL)
    subprocess.run(['iverilog', '-g2012', '-o', '/tmp/fs.vvp', '-s', 'tb',
                    'gen/tb_force.v', 'gen/nl6502_seq.v'], check=True)
    r = subprocess.run(['vvp', '/tmp/fs.vvp', '+dump=' + GOLD], check=True,
                       capture_output=True, text=True)
    line = [l for l in r.stdout.splitlines() if l.startswith('force:')]
    print('  slot %d: %s' % (slot, line[0] if line else '?'))
    preds = []
    for ln in open('out/force_val.csv'):
        ln = ln.strip()
        if ln:
            preds.append(int(ln, 16))
    return preds


def main():
    qn = q_nodes()
    gold = gold_latches(qn)
    preds = {}
    for s in range(NSLOT):
        preds[s] = run(s)
    R = min(len(gold), min(len(p) for p in preds.values()))
    print('records: %d' % R)

    match = {s: [0] * Q for s in preds}
    for s in preds:
        for r in range(R):
            x = (preds[s][r] ^ gold[r]) & ((1 << Q) - 1)
            for k in range(Q):
                if not (x >> k) & 1:
                    match[s][k] += 1

    slot, score = {}, {}
    for k in range(Q):
        best = max(preds, key=lambda s: (match[s][k], -s))
        slot[k] = best
        score[k] = match[best][k]

    dist = {}
    for k in range(Q):
        dist[slot[k]] = dist.get(slot[k], 0) + 1
    print('\nchosen slots: %s' % dict(sorted(dist.items())))
    for s in sorted(preds):
        tot = sum(match[s])
        print('  all-in-slot-%d: %d/%d = %.2f%%' % (s, tot, R * Q, 100.0 * tot / (R * Q)))
    tot = sum(score.values())
    print('  fitted mix  : %d/%d = %.2f%%  (oracle per latch, <= real number)'
          % (tot, R * Q, 100.0 * tot / (R * Q)))
    perfect = sum(1 for k in range(Q) if score[k] == R)
    print('  latches perfectly predicted: %d of %d' % (perfect, Q))
    amb = [k for k in range(Q) if sum(1 for s in preds if match[s][k] == score[k]) > 1]
    print('  latches where two slots tie: %d' % len(amb))

    with open('gen/latch_slot.csv', 'w') as f:
        f.write('q_index,node,slot,matches,of\n')
        for k in range(Q):
            f.write('%d,%d,%d,%d,%d\n' % (k, qn[k], slot[k], score[k], R))
    print('wrote gen/latch_slot.csv')


if __name__ == '__main__':
    main()
