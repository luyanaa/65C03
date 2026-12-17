#!/usr/bin/env python3
"""analyze_resid.py -- what exactly is left after the two-phase model (M23)?

Joins three tables produced by gen_resid_tb.py / gen/tb_resid.v:

    out/resid_node.csv  per node error count and first failing half cycle
    out/resid_half.csv  per half cycle error count
    out/resid_val.csv   our model's 1725 node values, one hex line per half cycle

against the golden transistor-level trace (out/m2.nodes, 216 bytes/sample) and
classifies every mismatch:

    behind   our[h] == gold[h-1]      we commit one half cycle late
    ahead    our[h] == gold[h+1]      we commit one half cycle early
    stuck    our[h] == our[h-1]       we hold while gold moves
    other    everything else

Outputs a summary table plus out/resid_class.csv (half,node,role,phase,class).
"""
import csv
import sys
from collections import Counter, defaultdict

NODES = 1725
BYTES = 216
GOLD = 'out/m2.nodes'


def load_gold(path=GOLD):
    d = open(path, 'rb').read()
    n = len(d) // BYTES
    samples = []
    for k in range(n):
        blk = d[k * BYTES:(k + 1) * BYTES]
        bits = 0
        for i in range(NODES):
            if (blk[i >> 3] >> (i & 7)) & 1:
                bits |= 1 << i
        samples.append(bits)
    return samples[1:]                      # sample 0 is the initial state


def load_ours(path='out/resid_val.csv'):
    out = []
    for line in open(path):
        line = line.strip()
        if not line:
            continue
        v = int(line, 16)
        out.append(v & ((1 << NODES) - 1))
    return out


def roles():
    import re
    role, name = {}, {}
    txt = open('gen/nl6502_flat.v').read()
    for m in re.finditer(r'assign nd\[(\d+)\] = .*?;\s*// (latch|buf|cloud|pad|residual|rail)\s*(\S*)',
                         txt):
        role[int(m.group(1))] = m.group(2)
        name[int(m.group(1))] = m.group(3)
    # the 1055 cloud equations are double counted above, but a node that is
    # *only* an input to the cloud (a leaf, printed with no owner comment) had
    # no role before; give it its own bucket so the table adds up.
    for m in re.finditer(r'assign nd\[(\d+)\] = .*?;\s*// (\S*)', txt):
        n = int(m.group(1))
        if n not in role:
            role[n] = 'leaf'
            name.setdefault(n, m.group(2))
    return role, name


def latch_phase():
    """q_index -> phi group, keyed by node."""
    ph = {}
    for r in csv.DictReader(open('gen/latch_phase.csv')):
        n = int(r['node'])
        ph[n] = 'phi2' if float(r['concentration']) >= 0.9 else 'phi1'
    return ph


def loop_nodes():
    s = set()
    for r in csv.DictReader(open('gen/loop_rule.csv')):
        s.add(int(r['node']))
    return s


def main():
    gold = load_gold()
    ours = load_ours()
    role, name = roles()
    ph = latch_phase()
    dyn = loop_nodes()
    H = min(len(gold), len(ours))
    print('half cycles compared: %d' % H)

    cat = Counter()
    pernode = defaultdict(Counter)
    rows = []
    total = 0
    for h in range(H):
        g, o = gold[h], ours[h]
        x = g ^ o
        if not x:
            continue
        for n in range(NODES):
            if not (x >> n) & 1:
                continue
            total += 1
            gp = gold[h - 1] if h else g
            gn = gold[h + 1] if h + 1 < len(gold) else g
            op = ours[h - 1] if h else o
            if h and ((o >> n) & 1) == ((gp >> n) & 1):
                c = 'behind'
            elif h + 1 < len(gold) and ((o >> n) & 1) == ((gn >> n) & 1):
                c = 'ahead'
            elif ((o >> n) & 1) == ((op >> n) & 1):
                c = 'stuck'
            else:
                c = 'other'
            d = 'dyn' if n in dyn else ('rail' if n in (558, 657) else role.get(n, '?'))
            if n in ph and d == 'latch':
                d = 'latch-' + ph[n]
            cat[c] += 1
            pernode[n][c] += 1
            rows.append((h + 1, n, d, c))

    print('\n== mismatch classification ==')
    for c, k in cat.most_common():
        print('  %-7s %6d  %5.1f%%' % (c, k, 100.0 * k / max(total, 1)))
    print('  total   %6d' % total)

    print('\n== by role ==')
    by = Counter()
    for h, n, d, c in rows:
        by[d] += 1
    tot_role = Counter()
    for n in range(NODES):
        d = 'dyn' if n in dyn else ('rail' if n in (558, 657) else role.get(n, '?'))
        if n in ph and d == 'latch':
            d = 'latch-' + ph[n]
        tot_role[n] = d
    pop = Counter(tot_role.values())
    for d, k in by.most_common():
        print('  %-12s errors %6d   (nodes in class %4d, mean %5.1f)'
              % (d, k, pop[d], k / max(pop[d], 1)))

    with open('out/resid_class.csv', 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['half', 'node', 'name', 'role', 'class'])
        for h, n, d, c in rows:
            w.writerow([h, n, name.get(n, ''), d, c])
    print('\nwrote out/resid_class.csv (%d rows)' % len(rows))


if __name__ == '__main__':
    main()
