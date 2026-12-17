#!/usr/bin/env python3
"""l1_ab_probe.py -- the contract class breakdown and the AB-chain first divergence.

Consumes one contract-gate run directory (what /tmp/l1ab/run_gate.sh writes) and
re-derives, for each trace, offline:

  * the phi2 contract counts per class (ab / db / rw / sync) -- the same
    comparison analyze_pad_cosim.py does, from the model's own dumped bits
    (pad_<tag>.txt, columns ab0..ab15, db0..db7, rw, sync) against the golden
    netlist record dump (out/<trace>.nodes, node -> bit n>>3 / n&7), alignment
    N=0, phi2 halves only (the dump's phi2 column is the model's own node 421);
  * for the 16 address-latch bits (paddiag_<tag>.txt: ABL0..7, ABH0..7, i.e. the
    --diag dump of gen_pad_cosim.py) the first half where a bit leaves the
    golden trace, how many of the sampled halves are wrong, and the model's
    level in the last recorded half (the "collapse to zero" claim).

It does not trust the testbench counters: it recomputes and then asserts its own
total equals the `pad:` log line, so the numbers in the report are checkable by
two independent paths.

usage: python3 l1_ab_probe.py DIR [tag ...]      (default tags: m2 klaus sweep256)
"""
import csv
import os
import re
import sys

TRACE = {'m2': 'm2', 'klaus': 'pad_klaus', 'sweep256': 'pad_sweep256'}
LAT = ['ABL%d' % i for i in range(8)] + ['ABH%d' % i for i in range(8)]
CLASS = (['ab'] * 16) + (['db'] * 8) + ['rw', 'sync']
CONTRACT = (['ab%d' % i for i in range(16)] +
            ['db%d' % i for i in range(8)] + ['rw', 'sync'])


def nodes_by_name():
    return {r['name']: int(r['id']) for r in csv.DictReader(open('gen/name_table.csv'))}


def load_trace(path):
    data = open(path, 'rb').read()
    assert len(data) % 216 == 0, '%s: record size is not 216' % path
    return [data[i:i + 216] for i in range(0, len(data), 216)]


def tbit(rec, n):
    return (rec[n >> 3] >> (n & 7)) & 1


def load_pad(path):
    """h -> dict(phi2, bits) for one pad_<tag>.txt"""
    out = {}
    for line in open(path):
        if line.startswith('#'):
            continue
        f = line.split()
        if len(f) < 6:
            continue
        out[int(f[0])] = dict(phi2=int(f[1]), bits=f[-1])
    return out


def load_diag(path):
    out = {}
    if not os.path.exists(path):
        return out
    for line in open(path):
        f = line.split()
        if len(f) >= 3:
            out[int(f[0])] = f[2]
    return out


def log_line(path):
    for line in open(path):
        if line.startswith('pad: '):
            return {kv.split('=')[0]: int(kv.split('=')[1])
                    for kv in line[5:].split() if '=' in kv
                    and kv.split('=')[1].lstrip('-').isdigit()}
    return {}


def main():
    a = sys.argv[1:]
    if not a:
        sys.exit(__doc__)
    d = a[0]
    tags = a[1:] or ['m2', 'klaus', 'sweep256']
    N = nodes_by_name()
    tot = {c: [0, 0] for c in ('ab', 'db', 'rw', 'sync')}
    per_bit = {i: [0, 0] for i in range(16)}
    first_bit = {i: None for i in range(16)}
    fb_all = {i: {} for i in range(16)}
    lat_first = {b: {} for b in LAT}
    lat_wrong = {b: 0 for b in LAT}
    lat_last = {}
    T_last = {}
    rows = []
    for tag in tags:
        T = load_trace('out/%s.nodes' % TRACE[tag])
        P = load_pad(os.path.join(d, 'pad_%s.txt' % tag))
        D = load_diag(os.path.join(d, 'paddiag_%s.txt' % tag))
        log = log_line(os.path.join(d, 'pad_%s.log' % tag))
        c = {cl: [0, 0] for cl in ('ab', 'db', 'rw', 'sync')}
        fb = {}
        for h, r in sorted(P.items()):
            if not r['phi2']:
                continue
            rec = T[h]
            for j, sig in enumerate(CONTRACT):
                mine = r['bits'][j]
                gold = tbit(rec, N[sig])
                tot[CLASS[j]][1] += 1
                c[CLASS[j]][1] += 1
                if CLASS[j] == 'ab':
                    b = j
                    per_bit[b][1] += 1
                if mine not in '01' or int(mine) != gold:
                    tot[CLASS[j]][0] += 1
                    c[CLASS[j]][0] += 1
                    if CLASS[j] == 'ab':
                        per_bit[j][0] += 1
                        if fb.get(j) is None:
                            fb[j] = h
                            fb_all[j][tag] = h
                            if first_bit[j] is None:
                                first_bit[j] = (tag, h)
        rows.append((tag, c, len(P), log))
        # the 16 address-latch state bits, from the --diag dump
        for h, s in sorted(D.items()):
            if len(s) != 16:
                continue
            rec = T[h]
            for i, b in enumerate(LAT):
                gold = tbit(rec, N[b])
                if int(s[i]) != gold:
                    lat_wrong[b] += 1
                    if h not in lat_first[b]:
                        lat_first[b][h] = tag
            lat_last[tag] = (h, s)
        T_last[tag] = T

    # ---- report
    print('== contract gate, phi2 samples only, alignment N=0 ==')
    print('   %-8s %-13s %-13s %-13s %-13s %s'
          % ('trace', 'ab', 'db', 'rw', 'sync', 'total'))
    for tag, c, n, log in rows:
        n_tot = sum(v[1] for v in c.values())
        w_tot = sum(v[0] for v in c.values())
        print('   %-8s %-13s %-13s %-13s %-13s %d/%d = %.2f%%   [%d halves, tb=%s]'
              % (tag,
                 '%d/%d' % (c['ab'][0], c['ab'][1]),
                 '%d/%d' % (c['db'][0], c['db'][1]),
                 '%d/%d' % (c['rw'][0], c['rw'][1]),
                 '%d/%d' % (c['sync'][0], c['sync'][1]),
                 w_tot, n_tot, 100.0 * w_tot / n_tot, n,
                 log.get('contract_mismatch_phi2')))
        assert w_tot == log.get('contract_mismatch_phi2'), \
            '%s: own count %d != testbench %s' % (tag, w_tot,
                                                  log.get('contract_mismatch_phi2'))
    w = sum(v[0] for v in tot.values())
    n = sum(v[1] for v in tot.values())
    print('   %-8s %-13s %-13s %-13s %-13s %d/%d = %.2f%%'
          % ('ALL',
             '%d/%d' % (tot['ab'][0], tot['ab'][1]),
             '%d/%d' % (tot['db'][0], tot['db'][1]),
             '%d/%d' % (tot['rw'][0], tot['rw'][1]),
             '%d/%d' % (tot['sync'][0], tot['sync'][1]), w, n, 100.0 * w / n))
    print()
    print('== ab pad bits: phi2 misses (all traces) and the first half where the bit is wrong ==')
    print('   %-5s %-9s %-24s %s' % ('bit', 'misses', 'first half per trace',
                                     'earliest'))
    seen_t = {}
    for i in range(16):
        f = first_bit[i]
        per = fb_all[i]
        seen_t = ','.join('%s:%s' % (t, per.get(t, '-')) for t in tags)
        print('   ab%-3d %-9s %-24s %s'
              % (i, '%d/%d' % (per_bit[i][0], per_bit[i][1]), seen_t,
                 '%s half %d' % f if f else 'never'))
    print()
    print('== address-latch state bits (--diag dump: ABL0..7 / ABH0..7, model vs golden trace) ==')
    for b in LAT:
        hs = sorted(lat_first[b].items())
        print('   %-5s wrong in %3d halves   first: %s'
              % (b, lat_wrong[b],
                 ', '.join('%s half %d' % (t, h) for h, t in hs[:3]) if hs else 'never'))
    for tag in tags:
        if tag in lat_last:
            h, s = lat_last[tag]
            rec = T_last[tag][h]
            gold = ''.join(str(tbit(rec, N[b])) for b in LAT)
            print('   %-7s last dumped half %4d: model ABL0..7 %s  ABH0..7 %s   '
                  '(trace %s %s)'
                  % (tag, h, s[:8], s[8:], gold[:8], gold[8:]))


if __name__ == '__main__':
    main()
