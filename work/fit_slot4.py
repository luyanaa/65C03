#!/usr/bin/env python3
"""fit_slot4.py -- fit_slot.py, but for the *current* 4-slot schedule (SEQ_MODE=4).

fit_slot.py was written for SEQ_MODE=3 (3 slots) and writes both gen/nl6502_seq.v and
gen/latch_slot.csv.  This copy is identical except that it

  * takes NSLOT/SEQ_MODE from the environment (use SEQ_MODE=4 NSLOT=4),
  * regenerates the model into /tmp/fs_model.v,
  * writes /tmp/latch_slot_fit4.csv (the per-latch best slot) and
    /tmp/latch_slot_matrix.csv (the full 410 x NSLOT match matrix, i.e. the evidence
    behind the "which latch wants which slot" rows of
    work/out/ab_divergence_report.md).

    SEQ_MODE=4 NSLOT=4 python3 fit_slot4.py

Nothing under gen/ is touched.

Original docstring follows.
-------------------------------------------------------------------------------
fit_slot.py -- fit the per-latch *capture slot* of the half-cycle schedule.

gen_seq.py SEQ_MODE=3 evaluates one half cycle as

    settle -> commit slot 0 -> flip the clock chain -> settle -> commit slot 1
           -> settle -> commit slot 2 -> settle

Which slot a latch node belongs to is a structural property of the netlist (the
phase that drives its pass gate), so it can be *fitted* from the golden trace
instead of guessed: run the model once with every latch forced into slot s, and
the records where a latch then matches the transistor-level trace are exactly the
transitions where slot s is right for that latch.

Nothing accumulates (teacher forcing), so the three runs are independent.
Output: /tmp/latch_slot_fit4.csv, and a report of the fit quality.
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
               SEQ_OUT='/tmp/fs_model.v')
    subprocess.run([sys.executable, 'gen_seq.py'], check=True, env=env,
                   stdout=subprocess.DEVNULL)
    subprocess.run(['iverilog', '-g2012', '-o', '/tmp/fs.vvp', '-s', 'tb',
                    'gen/tb_force.v', '/tmp/fs_model.v'], check=True)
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

    with open('/tmp/latch_slot_matrix.csv', 'w') as f:
        f.write('q_index,node,name,' + ','.join('slot%d' % s for s in sorted(preds)) + '\n')
        names = {}
        for ln in open('gen/name_table.csv'):
            p2 = ln.strip().split(',')
            if len(p2) >= 2 and p2[0].isdigit():
                names[int(p2[0])] = p2[1]
        for k in range(Q):
            f.write('%d,%d,%s,%s\n' % (k, qn[k], names.get(qn[k], ''),
                    ','.join(str(match[s][k]) for s in sorted(preds))))
        print('wrote /tmp/latch_slot_matrix.csv')
    with open('/tmp/latch_slot_fit4.csv', 'w') as f:
        f.write('q_index,node,slot,matches,of\n')
        for k in range(Q):
            f.write('%d,%d,%d,%d,%d\n' % (k, qn[k], slot[k], score[k], R))
    print('wrote /tmp/latch_slot_fit4.csv')


if __name__ == '__main__':
    main()
