"""M4: learn the next-state function of every state bit.

For each of the 566 state bits q we look for a small support S (including q itself)
such that  q[k+1] = f(S[k])  for every sampled half cycle.  A consistent function
means the bit can be emitted as an explicit latch/register with a derived enable;
an inconsistent one needs the event-level (intra-phase) treatment.

Consistency test uses bincount over the code space, so it is O(samples) per
candidate instead of a sort.
"""
import csv
import sys
import collections
import numpy as np
import nl

NODES = 1725
MAX_K = 8


def main(prefix, table, out_csv):
    p = nl.load_perfect6502()
    names = nl.load_v6502_names()
    nm = lambda i: names.get(i, ['n_%d' % i])[0]
    vcc, vss = p['vcc'], p['vss']

    rows = list(csv.DictReader(open(table)))
    state = [int(r['id']) for r in rows]
    phase = {int(r['id']): r['phase'] for r in rows}

    raw = np.fromfile(prefix + '.nodes', dtype=np.uint8)
    X = np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES].astype(np.int64)

    # candidate supports: gates around q, gates around its 1-hop neighbours, clocks
    chan = collections.defaultdict(list)
    gate_of = collections.defaultdict(set)
    for g, a, b in p['transistors']:
        chan[a].append((g, b))
        chan[b].append((g, a))
        gate_of[a].add(g)
        gate_of[b].add(g)
    clocks = [p['named'][c] for c in ('clk0', 'cp1', 'clk1', 'clk2') if c in p['named']]

    out = []
    dist = collections.Counter()
    fails = []
    for q in state:
        cand = []
        for g, other in chan[q]:
            if g not in (vcc, vss) and g != q:
                cand.append(g)
            for g2, _ in chan[other]:
                if g2 not in (vcc, vss) and g2 != q:
                    cand.append(g2)
        cand = sorted(set(cand) | set(clocks))
        if len(cand) > 14:
            cand = cand[:14]
        S = [q]
        ok = False
        for _ in range(MAX_K - 1):
            y = X[1:, q]
            if len(S) == 1:
                code = X[:-1, q]
            else:
                code = np.zeros(X.shape[0] - 1, dtype=np.int64)
                for k in S:
                    code = (code << 1) | X[:-1, k]
            n = 1 << len(S)
            cnt = np.bincount(code, minlength=n)
            tot = np.bincount(code, weights=y, minlength=n)
            conflict = int(((tot > 0) & (tot < cnt)).sum())
            if conflict == 0:
                ok = True
                break
            best, bestc = None, conflict
            for c in cand:
                if c in S:
                    continue
                code2 = (code << 1) | X[:-1, c]
                cnt2 = np.bincount(code2, minlength=n * 2)
                tot2 = np.bincount(code2, weights=y, minlength=n * 2)
                cf = int(((tot2 > 0) & (tot2 < cnt2)).sum())
                if cf < bestc:
                    best, bestc = c, cf
            if best is None:
                break
            S.append(best)
        dist[len(S) if ok else -1] += 1
        if not ok:
            fails.append(q)
        out.append({'id': q, 'name': nm(q), 'phase': phase.get(q, ''),
                    'support_size': len(S) if ok else 0,
                    'consistent': int(ok),
                    'support': ' '.join(nm(x) for x in S)})

    with open(out_csv, 'w', newline='') as f:
        w = csv.DictWriter(f, fieldnames=list(out[0].keys()))
        w.writeheader()
        w.writerows(out)

    total = len(out)
    good = sum(1 for r in out if r['consistent'])
    print('state bits: %d, next-state function found: %d (%.1f%%), unresolved: %d'
          % (total, good, 100.0 * good / total, total - good))
    print('support size distribution (0 = unresolved):',
          dict(sorted((k, v) for k, v in dist.items() if k >= 0)))
    print('by phase (resolved/total):')
    for ph in ('phi1', 'phi2', 'both', 'static'):
        ids = [r for r in out if r['phase'] == ph]
        print('   %-6s %d / %d' % (ph, sum(1 for r in ids if r['consistent']), len(ids)))
    print('first unresolved:', [nm(q) for q in fails[:10]])


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'out/a20k',
         sys.argv[2] if len(sys.argv) > 2 else 'gen/state_table.csv',
         sys.argv[3] if len(sys.argv) > 3 else 'gen/nextstate.csv')
