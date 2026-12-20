#!/usr/bin/env python3
"""Run the PCL/PCH slice (slice2) through ngspice and score it against the trace.

The instrument is the one SPEC 9.15 already used on the address chain: every
boundary node is teacher-forced from the golden record, every solved node
starts at its record-0 level, the clock is a PWL from the trace, and each
half cycle is sampled at its end.  Only the *set of solved nodes* is new.

Scoring has two answers, because they are different questions:
  * bit accuracy at the contract's own threshold (VDD/2), per half cycle,
    split by the phi2 sample gate -- the number that has to match SPICE's
    behaviour on the address chain;
  * level populations (high / low / intermediate at 0.9*VDD and 0.1*VDD), so a
    "correct bit that is really a 3.2 V decision" cannot hide.

    python3 work/spice/pc_run.py              # m2, 80 halves, hops=1
    python3 work/spice/pc_run.py --trace=work/out/m1.nodes --tag=pc_m1
    python3 work/spice/pc_run.py --hops=2 --tag=pc2
"""
import argparse
import collections
import os
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_deck as G
import slice2 as SL2
import spicenet as S

T_HALF = 500e-9
VDD = 5.0
HI, LO = 0.9 * VDD, 0.1 * VDD
PHI2 = 421
SPICEOUT = os.path.join(S.REPO, 'work/out/spice')


def ngspice_ok():
    try:
        subprocess.run(['ngspice', '-v'], capture_output=True)
        return True
    except OSError:
        return False


def emit_and_run(b, tag, rec_path, nrec, save_nodes):
    deck, n = G.emit(force_prev=True, nrec_want=nrec, build=b, rec_path=rec_path,
                     save_nodes=save_nodes, tag_prefix=tag)
    cmd = ['ngspice', '-n', '-b', '-o', '/tmp/pc_%s.log' % tag,
           os.path.basename(deck)]
    if not ngspice_ok():
        cmd = ['nix-shell', '-p', 'ngspice', '--run', ' '.join(cmd)]
    r = subprocess.run(cmd, cwd=os.path.dirname(deck), capture_output=True, text=True)
    print('  ngspice %-16s rc=%d' % (os.path.basename(deck), r.returncode))
    if r.returncode:
        print(r.stdout[-2000:], r.stderr[-2000:])
    return deck, n


def read_wrdata(path):
    rows, names = [], None
    for ln in open(path):
        p = ln.split()
        if not p:
            continue
        if names is None:
            names = p
            continue
        rows.append([float(x) for x in p])
    return [x.strip() for x in names], rows


def sample(rows, nrec):
    idx = {round(r[0] / 1e-9): i for i, r in enumerate(rows)}
    out = []
    for h in range(1, nrec + 1):
        k = round(h * T_HALF / 1e-9)
        if k not in idx:
            raise SystemExit('sample point %d ns missing from the tran grid' % k)
        out.append(rows[idx[k]])
    return out


def cls(v):
    if v > HI:
        return 'H'
    if v < LO:
        return 'L'
    return 'M'


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--trace', default='work/out/m2.nodes')
    ap.add_argument('--tag', default='pc')
    ap.add_argument('--halves', type=int, default=80)
    ap.add_argument('--hops', type=int, default=1)
    ap.add_argument('--no-run', action='store_true')
    ap.add_argument('--save', default='pc', choices=('pc', 'adh', 'both'),
                    help='pc = the 48 PC nodes, adh = the address-high bus that '
                         'SPEC 7.5 blames for the 196 group errors, both = union')
    a = ap.parse_args()

    b = SL2.build(hops=a.hops, verbose=True)
    rec_path = os.path.join(S.REPO, a.trace)
    pc = sorted(b['seeds'])
    adh = sorted(nd for nd, nm in b['id2name'].items()
                 if nm.lower() in tuple('adh%d' % i for i in range(8))
                 and nd in b['solve'])
    watch = {'pc': pc, 'adh': adh, 'both': pc + adh}[a.save]
    if a.save in ('adh', 'both'):
        print('  saving the adh bus too: %d nodes (%d of 8 are in the slice)'
              % (len(adh), len(adh)))
    deck, nrec = emit_and_run(b, a.tag, rec_path, a.halves, watch)
    dat = os.path.join(SPICEOUT, 'ratio_probe_%s.dat' % a.tag)
    if a.no_run:
        return 0
    names, rows = read_wrdata(dat)
    recs = G.read_records(rec_path)
    smp = sample(rows, nrec)
    nm = G.deck_names(b)
    seeds = watch
    col = {nd: names.index('v(%s)' % nm[nd]) for nd in seeds}

    rows_out = []
    per = collections.Counter()          # (node, class) counts
    bad12 = collections.Counter()        # (node) mismatches on phi2 halves
    bad11 = collections.Counter()
    level_hi, level_lo = [], []
    for h in range(1, nrec + 1):
        phi2 = recs[h][PHI2]
        r = smp[h - 1]
        for nd in seeds:
            v = r[col[nd]]
            bit = recs[h][nd]
            c = cls(v)
            per[(nd, c)] += 1
            got = 1 if v > VDD / 2 else 0
            if got != bit:
                (bad12 if phi2 else bad11)[nd] += 1
            if bit:
                level_hi.append(v)
            else:
                level_lo.append(v)
        rows_out.append(dict(h=h, phi2=phi2))

    tot2 = sum(1 for h in range(1, nrec + 1) if recs[h][PHI2])
    tot1 = nrec - tot2
    print('\n%s: %d solved nodes, %d devices, %d forced; %d halves (%d phi2 / %d phi1)'
          % (os.path.basename(deck), len(b['solve']), len(b['dev']),
             len(b['forced']), nrec, tot2, tot1))
    print('  seeds scored: %d' % len(seeds))
    print('  bit errors  phi2 halves: %d of %d   phi1 halves: %d of %d'
          % (sum(bad12.values()), len(seeds) * tot2,
             sum(bad11.values()), len(seeds) * tot1))
    if bad12 or bad11:
        allbad = collections.Counter(bad12)
        allbad.update(bad11)
        print('  nodes with errors (worst first):')
        for nd, c in allbad.most_common(12):
            print('    %-10s id=%-4d %2d phi2 + %2d phi1   classes %s'
                  % (b['id2name'][nd], nd, bad12[nd], bad11[nd],
                     dict((k[1], v) for k, v in per.items() if k[0] == nd)))
    hi = [v for v in level_hi if v > VDD / 2]
    lo = [v for v in level_lo if v <= VDD / 2]
    print('  level populations over all samples:')
    print('    bits that are 1: %6d samples, V in [%.3f, %.3f]' %
          (len(hi), min(hi) if hi else 0, max(hi) if hi else 0))
    print('    bits that are 0: %6d samples, V in [%.3f, %.3f]' %
          (len(lo), min(lo) if lo else 0, max(lo) if lo else 0))
    hist = collections.Counter()
    for (nd, k), n in per.items():
        hist[k] += n
    print('  string-level classes: %s'
          % ', '.join('%s=%d' % (k, hist[k]) for k in ('H', 'L', 'M')))
    return 0


if __name__ == '__main__':
    sys.exit(main())
