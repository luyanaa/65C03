#!/usr/bin/env python3
"""Fit and verify the L2 latch model for every state bit.

Model per charge node t:

    en(t)   = OR of the gates of the pass transistors touching t
    data(t) = AND over those transistors of ( ~gate | value(other) )
    value(k) = en(k) ? data(k) : value(k-1)

All gate/data values come from the same sample k: a sample is the settled state
at the end of a half cycle, so the gates that acted during that half cycle are
already visible there.  The retained value comes from sample k-1.

Output: pass/fail per node against per-half-cycle dumps, plus gen/latch_fit.csv
"""
import csv
import sys

import numpy as np

import nl

NODES = 1725


def load_dump(path):
    raw = np.fromfile(path, dtype=np.uint8)
    X = np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES]
    return X.astype(np.int8)


def main():
    dumps = sys.argv[1:] or ['out/opvec.nodes', 'out/a20k.nodes']
    p = nl.load_perfect6502()
    vss, vcc = p['vss'], p['vcc']
    names = nl.load_v6502_names()
    nm = lambda i: names.get(i, ['n_%d' % i])[0]
    rows = list(csv.DictReader(open('gen/state_table.csv')))
    state = {int(r['id']) for r in rows} | {297, 330, 854}
    cross = {int(r['id']) for r in rows if r['class'] == 'cross-coupled'}

    touch = {}
    for (g, c1, c2) in p['transistors']:
        touch.setdefault(c1, []).append((g, c2))
        touch.setdefault(c2, []).append((g, c1))
    cons = {}
    for t in sorted(state):
        cons[t] = [(g, o) for g, o in touch.get(t, [])
                   if g not in (vss, vcc) and g != t]

    stats = {t: dict(n=0, high=0, bad=0) for t in cons}
    for path in dumps:
        X = load_dump(path)
        n = X.shape[0] - 1
        for t, cs in cons.items():
            en = np.zeros(n, dtype=bool)
            pred = np.ones(n, dtype=bool)
            for g, other in cs:
                gv = X[1:, g].astype(bool)
                en |= gv
                if other == vss:
                    pred &= ~gv
                elif other == vcc:
                    pred &= gv
                else:
                    pred &= (~gv | X[1:, other].astype(bool))
            out = np.where(en, pred, X[:-1, t].astype(bool))
            bad = int(np.sum(out != X[1:, t].astype(bool)))
            stats[t]['n'] += n
            stats[t]['high'] += int(en.sum())
            stats[t]['bad'] += bad

    ok = [t for t in stats if stats[t]['bad'] == 0]
    tot_bad = sum(s['bad'] for s in stats.values())
    tot = sum(s['n'] for s in stats.values())
    print('state bits: %d (cross-coupled pairs handled separately: %d)'
          % (len(stats), len(cross)))
    print('exact with this rule: %d / %d' % (len(ok), len(stats)))
    print('sample-bit errors: %d / %d (%.3f%%)' % (tot_bad, tot, 100.0 * tot_bad / max(tot, 1)))
    print()
    bad = sorted((t for t in stats if stats[t]['bad']), key=lambda t: -stats[t]['bad'])
    print('%-6s %-16s %9s %9s %9s  %s' % ('node', 'name', 'samples', 'en_high', 'bad', 'gates'))
    for t in bad[:15]:
        s = stats[t]
        print('%-6d %-16s %9d %9d %9d  %s'
              % (t, nm(t), s['n'], s['high'], s['bad'],
                 ' '.join(nm(g) for g, _ in cons[t][:4])))
    with open('gen/latch_fit.csv', 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['id', 'name', 'n_gates', 'gates', 'samples', 'en_high', 'bad'])
        for t in sorted(cons):
            s = stats[t]
            w.writerow([t, nm(t), len(cons[t]),
                        ' '.join(nm(g) for g, _ in cons[t]), s['n'], s['high'], s['bad']])


if __name__ == '__main__':
    main()
