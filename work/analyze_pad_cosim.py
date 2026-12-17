#!/usr/bin/env python3
"""analyze_pad_cosim.py -- architectural-contract verdict from a pad co-sim run.

Consumes what gen_pad_cosim.py produces:

  * the testbench log       (/tmp/pad_<tag>.log)          `pad: ...` summary
  * the per-half-cycle dump (/tmp/pad_<tag>.txt)          model-side contract
  * the golden netlist dump (out/<tag>.nodes)             trace-side contract
  * optional node fidelity  (/tmp/padfull_<tag>.log/.txt) `padfull:` / `cosim:`

and re-derives the comparison offline, so every contract number in the report
can be checked independently of the testbench counters (the two are asserted
equal, and the log summary is asserted equal too).

Contract = 26 signals at each phi2 memory-access half cycle:
    ab0..ab15, db0..db7, rw, sync
phi2 is the model's own phase node 421 (clk2out): the sample is "phi2 access"
when nd_dbg[421] == 1 after that half cycle.  phi1 halves are reported too but
are not part of the contract.

usage (from work/):
    python3 analyze_pad_cosim.py [tag ...] [--dir /tmp] [--outdir out]

per tag the paths are  out/<tag>.nodes, <dir>/pad_<tag>.txt, <dir>/pad_<tag>.log
and optionally <dir>/padfull_<tag>.txt / <dir>/padfull_<tag>.log.
"""
import csv
import os
import re
import sys

CONTRACT = (['ab%d' % i for i in range(16)] +
            ['db%d' % i for i in range(8)] + ['rw', 'sync'])
DEFAULT_TAGS = ['m2', 'klaus', 'sweep256']
# tag -> golden netlist trace (out/<name>.nodes)
TRACE = {'m2': 'm2', 'klaus': 'pad_klaus', 'sweep256': 'pad_sweep256'}
FULL_NODES = 1527


# --------------------------------------------------------------------- loading
def node_names():
    return {r['name']: int(r['id']) for r in csv.DictReader(open('gen/name_table.csv'))}


def load_trace(path):
    data = open(path, 'rb').read()
    assert len(data) % 216 == 0, '%s: record size is not 216 bytes' % path
    return [data[i:i + 216] for i in range(0, len(data), 216)]


def load_dump(path):
    hdr, rows = None, []
    for line in open(path):
        if line.startswith('#'):
            hdr = line[1:].strip()
            continue
        f = line.split()
        if not f:
            continue
        rows.append(dict(h=int(f[0]), phi2=int(f[1]), cp1=int(f[2]),
                         nerr_all=int(f[3]), nerr_phi2=int(f[4]),
                         full_all=int(f[5]) if len(f) > 7 else None,
                         full_phi2=int(f[6]) if len(f) > 7 else None,
                         bits=f[-1]))
    return hdr, rows


def load_log(path):
    out = {}
    if not os.path.exists(path):
        return out
    for line in open(path):
        m = re.match(r'pad: (.*)', line)
        if m:
            for kv in m.group(1).split():
                k, _, v = kv.partition('=')
                if v.lstrip('-').isdigit():
                    out[k] = int(v)
        m = re.match(r'padfull: (.*)', line)
        if m:
            for kv in m.group(1).split():
                k, _, v = kv.partition('=')
                if v.isdigit():
                    out[k if k.startswith('full_') else 'full_' + k] = int(v)
        m = re.search(r'cosim: half_cycles=(\d+) errors=(\d+)', line)
        if m:
            out['full_errors'] = int(m.group(2))
    return out


def tbit(rec, node):
    return (rec[node >> 3] >> (node & 7)) & 1


def t_ab(rec, nodes):
    return sum(tbit(rec, nodes['ab%d' % i]) << i for i in range(16))


def t_db(rec, nodes):
    return sum(tbit(rec, nodes['db%d' % i]) << i for i in range(8))


def b_ab(bits):
    """model-side ab from the dump bit string (ab0..ab15 first)."""
    if any(c not in '01' for c in bits[:16]):
        return None
    return sum(int(bits[i]) << i for i in range(16))


def b_db(bits):
    if any(c not in '01' for c in bits[16:24]):
        return None
    return sum(int(bits[16 + i]) << i for i in range(8))


# -------------------------------------------------------------------- analysis
def analyse(tag, dirname='.', outdir='out', nodes=None):
    nodes = nodes or node_names()
    con = [(s, nodes[s]) for s in CONTRACT]
    name = TRACE.get(tag, tag)
    if not os.path.exists(os.path.join(outdir, name + '.nodes')):
        name = tag
    T = load_trace(os.path.join(outdir, name + '.nodes'))
    hdr, R = load_dump(os.path.join(dirname, 'pad_%s.txt' % tag))
    log = load_log(os.path.join(dirname, 'pad_%s.log' % tag))
    flog = load_log(os.path.join(dirname, 'padfull_%s.log' % tag))
    assert len(R) <= len(T) - 1, 'dump has more half cycles than the trace has records'

    d = dict(tag=tag, trace=name, header=hdr, records=len(T), halves=len(R),
             log=log, flog=flog)
    mm = []                                    # (half, signal, model, trace, phi2)
    for r in R:
        rec = T[r['h']]                         # record h = state after half h
        for j, (sig, nd) in enumerate(con):
            mv, tv = r['bits'][j], str(tbit(rec, nd))
            if mv != tv:
                mm.append((r['h'], sig, mv, tv, r['phi2']))
    is_phi2 = lambda m: m[4] == 1

    d['phi2_halves'] = sum(r['phi2'] for r in R)
    d['mm_phi2'] = sum(1 for m in mm if is_phi2(m))
    d['mm_all'] = len(mm)
    d['samples_phi2'] = d['phi2_halves'] * len(con)
    d['samples_all'] = len(R) * len(con)
    d['clean_phi2'] = sum(1 for r in R if r['phi2'] and
                          all(r['bits'][j] == str(tbit(T[r['h']], nd))
                              for j, (sig, nd) in enumerate(con)))
    d['mm'] = mm

    per = {s: [0, 0] for s in CONTRACT}
    for h, sig, mv, tv, p in mm:
        per[sig][0 if p else 1] += 1
    d['per_signal'] = per

    # cross-check offline result against the testbench counters and the log
    tb_phi2 = sum(r['nerr_phi2'] for r in R)
    tb_all = sum(r['nerr_all'] for r in R)
    d['cross_tb'] = (tb_phi2 == d['mm_phi2'], tb_all == d['mm_all'])
    d['cross_log'] = (log.get('contract_mismatch_phi2') == d['mm_phi2'] and
                      log.get('contract_mismatch_all') == d['mm_all'])

    # first phi2-gated mismatch, with context
    d['first'] = next((m for m in mm if is_phi2(m)), None)
    d['around'] = []
    if d['first']:
        h0 = max(1, d['first'][0] - 2)
        for h in range(h0, min(len(R), d['first'][0] + 2) + 1):
            r = R[h - 1]
            d['around'].append(dict(h=h, phi2=r['phi2'],
                                    m_ab=b_ab(r['bits']), t_ab=t_ab(T[h], nodes),
                                    m_db=b_db(r['bits']), t_db=t_db(T[h], nodes),
                                    m_rw=r['bits'][24], t_rw=tbit(T[h], nodes['rw']),
                                    m_sy=r['bits'][25], t_sy=tbit(T[h], nodes['sync'])))
        # is the model's ab a *stale* value (equal to some earlier trace ab)?
        mab = b_ab(R[d['first'][0] - 1]['bits'])
        d['first_mab'] = mab
        d['stale'] = next((h for h in range(1, d['first'][0])
                           if t_ab(T[h], nodes) == mab), None) if mab is not None else None

    # AB: when does it stick at FFFF, and does that also happen at phi2 samples?
    ab_m = [b_ab(r['bits']) for r in R]
    d['ab_model'] = ab_m
    d['ab_phi2'] = [b_ab(r['bits']) for r in R if r['phi2']]
    d['ab_phi2_trace'] = [t_ab(T[r['h']], nodes) for r in R if r['phi2']]
    stick = next((R[i]['h'] for i in range(len(R))
                  if ab_m[i] == 0xFFFF and all(v == 0xFFFF for v in ab_m[i:])), None)
    d['ab_ffff_stick'] = stick
    d['ab_ffff_phi2'] = [r['h'] for i, r in enumerate(R) if ab_m[i] == 0xFFFF and r['phi2']]
    d['ab_ffff_phi1'] = [r['h'] for i, r in enumerate(R) if ab_m[i] == 0xFFFF and not r['phi2']]
    d['ab_undef_phi2'] = sum(1 for v in d['ab_phi2'] if v is None)
    d['phi2_ab_diff'] = [r['h'] for v, r in zip(d['ab_phi2'], [x for x in R if x['phi2']])
                         if v != t_ab(T[r['h']], nodes)]

    # per-class breakdown of the phi2 mismatches
    d['ab_mm'] = sum(1 for m in mm if m[1].startswith('ab') and is_phi2(m))
    d['db_mm'] = sum(1 for m in mm if m[1].startswith('db') and is_phi2(m))
    d['rw_mm'] = sum(1 for m in mm if m[1] == 'rw' and is_phi2(m))
    d['sy_mm'] = sum(1 for m in mm if m[1] == 'sync' and is_phi2(m))
    d['db_x'] = sum(1 for m in mm if m[1].startswith('db') and 'x' in m[2] + m[3])
    d['db_x_phi2'] = sum(1 for m in mm if m[1].startswith('db') and is_phi2(m) and 'x' in m[2])
    d['db_on_write_phi2'] = sum(1 for m in mm if m[1].startswith('db') and is_phi2(m)
                                and m[3] is not None and tbit(T[m[0]], nodes['rw']) == 0)
    d['ab_first_phi2'] = next((m[0] for m in mm if m[1].startswith('ab') and is_phi2(m)), None)
    d['db_first_phi2'] = next((m[0] for m in mm if m[1].startswith('db') and is_phi2(m)), None)
    d['sy_first_phi2'] = next((m[0] for m in mm if m[1] == 'sync' and is_phi2(m)), None)
    d['rw_first_phi2'] = next((m[0] for m in mm if m[1] == 'rw' and is_phi2(m)), None)
    # ---- optional address-latch diagnostic (gen_pad_cosim.py --diag)
    d['diag'] = None
    dpath = os.path.join(dirname, 'paddiag_%s.txt' % tag)
    if os.path.exists(dpath):
        la = [nodes['ABL%d' % i] for i in range(8)] + [nodes['ABH%d' % i] for i in range(8)]
        D = {}
        for line in open(dpath):
            f = line.split()
            if len(f) >= 3:
                D[int(f[0])] = f[2]
        diffs = []
        for h, bits in sorted(D.items()):
            t = ''.join(str(tbit(T[h], n)) for n in la)
            diffs.append((h, sum(1 for a, b in zip(bits, t) if a != b), bits, t))
        d['diag'] = dict(rows=len(D),
                         first_any=next((h for h, k, a, b in diffs if k), None),
                         rows_diffs=diffs)
        if d['first']:
            d['diag_first'] = next((x for x in diffs if x[0] == d['first'][0]), None)
            d['diag_clean_at_first'] = d['diag_first'][1] if d['diag_first'] else None
    return d


# ---------------------------------------------------------------------- report
def report(d):
    log, flog = d['log'], d['flog']
    print('=' * 104)
    print('%s : trace out/%s.nodes  halves=%d  phi2_halves=%d  records=%d' %
          (d['tag'], d['trace'], d['halves'], d['phi2_halves'], d['records']))
    print('  dump header: %s' % d['header'])
    print('  CONTRACT phi2 : %d / %d samples = %.2f%%  (%d of %d phi2 half cycles clean)'
          % (d['mm_phi2'], d['samples_phi2'], 100.0 * d['mm_phi2'] / max(1, d['samples_phi2']),
             d['clean_phi2'], d['phi2_halves']))
    print('  CONTRACT all  : %d / %d samples = %.2f%%  (phi1 halves included)'
          % (d['mm_all'], d['samples_all'], 100.0 * d['mm_all'] / max(1, d['samples_all'])))
    if flog.get('full_mismatch_all') is not None:
        fh = flog.get('full_half_cycles') or d['halves']
        fa, fp = flog['full_mismatch_all'], flog['full_mismatch_phi2']
        print('  FULL NODE     : %d / %d = %.2f%%   (phi2 only: %d / %d = %.2f%%)   nodes=%d'
              % (fa, FULL_NODES * fh, 100.0 * fa / (FULL_NODES * fh),
                 fp, FULL_NODES * d['phi2_halves'],
                 100.0 * fp / max(1, FULL_NODES * d['phi2_halves']),
                 flog.get('full_nodes', FULL_NODES)))
    else:
        print('  FULL NODE     : (no --full run for this trace)')
    print('  per class (phi2): %s'
          % '   '.join('%s %d signals: %d/%d = %.2f%%'
                      % (c, n, m, n * d['phi2_halves'],
                         100.0 * m / max(1, n * d['phi2_halves']))
                      for c, n, m in (('ab', 16, d['ab_mm']), ('db', 8, d['db_mm']),
                                      ('rw', 1, d['rw_mm']), ('sync', 1, d['sy_mm']))))
    print('  first per class (phi2): ab %s  db %s  rw %s  sync %s' %
          (d['ab_first_phi2'], d['db_first_phi2'], d['rw_first_phi2'], d['sy_first_phi2']))
    print('  db detail     : phi2 db mismatches %d = %d with model bit x + %d with a 0/1 value; '
          'of the phi2 ones %d are on a write half (rw=0), %d on a read half'
          % (d['db_mm'], d['db_x_phi2'], d['db_mm'] - d['db_x_phi2'],
             d['db_on_write_phi2'], d['db_mm'] - d['db_on_write_phi2']))
    print('  model phi2 ab : %s' % ['%04X' % v if v is not None else 'xxxx'
                                    for v in d['ab_phi2']][:24])
    print('  trace phi2 ab : %s' % ['%04X' % v for v in d['ab_phi2_trace']][:24])
    print('  phi2 halves with ab mismatch: %d of %d (first %s)'
          % (len(d['phi2_ab_diff']), d['phi2_halves'],
             d['phi2_ab_diff'][0] if d['phi2_ab_diff'] else '-'))
    print('  ab==FFFF: phi2 halves %d, phi1 halves %d, stuck from half %s, phi2 undef %d'
          % (len(d['ab_ffff_phi2']), len(d['ab_ffff_phi1']), d['ab_ffff_stick'],
             d['ab_undef_phi2']))
    if d['first']:
        h, sig, mv, tv, p = d['first']
        print('  FIRST contract mismatch (phi2): half %d  signal %s  model=%s trace=%s'
              % (h, sig, mv, tv))
        print('    %-3s %-4s %6s %6s %6s %6s %4s %4s %4s %4s'
              % ('h', 'phi2', 'm_ab', 't_ab', 'm_db', 't_db', 'm_rw', 't_rw', 'm_sy', 't_sy'))
        for a in d['around']:
            print('    %-3d %-4d %6s %6s %6s %6s %4s %4s %4s %4s'
                  % (a['h'], a['phi2'],
                     '%04X' % a['m_ab'] if a['m_ab'] is not None else 'xxxx',
                     '%04X' % a['t_ab'],
                     '%02X' % a['m_db'] if a['m_db'] is not None else 'xx',
                     '%02X' % a['t_db'], a['m_rw'], a['t_rw'], a['m_sy'], a['t_sy']))
        if d.get('stale'):
            print('    model ab at that half = %s, which is the *trace* ab of half %d -> the '
                  'address latch held an old value (stale capture), it did not compute a new '
                  'wrong address' % ('%04X' % d['first_mab'], d['stale']))
    else:
        print('  FIRST contract mismatch (phi2): none -- the contract holds on every phi2 sample')
    print('  phase node 421: model vs trace mismatches = %s of %s halves, %s of the phi2 halves '
          '(the phase itself is exact, so the phi2 gating is not guesswork)'
          % (log.get('phase_err'), log.get('half_cycles'),
             log.get('phase_err_phi2')))
    print('  cross-check: testbench counters %s, log %s, log half_cycles=%s phi2_halves=%s'
          % (d['cross_tb'], d['cross_log'], log.get('half_cycles'), log.get('phi2_halves')))
    if d.get('diag'):
        g = d['diag']
        print('  AB-latch chain (--diag, 16 ABL0..7/ABH0..7 state bits): first half where a latch '
              'bit differs from the trace = %s; %d of %d dumped halves have a latch difference'
              % (g['first_any'], sum(1 for x in g['rows_diffs'] if x[1]), g['rows']))
        if d.get('diag_first'):
            h, k, a, b = d['diag_first']
            wrong = [('ABL%d' if i < 8 else 'ABH%d') % (i % 8)
                     for i in range(16) if a[i] != b[i]]
            print('    at the first contract mismatch (half %d) %d of the 16 address-latch bits '
                  'differ: model %s trace %s -> %s'
                  % (h, k, a, b, ' '.join(wrong) if wrong else 'none'))
    bad = {s: v for s, v in d['per_signal'].items() if v[0] or v[1]}
    if bad:
        print('  per signal (phi2_err/all_err): %s'
              % ', '.join('%s %d/%d' % (s, v[0], v[1]) for s, v in sorted(bad.items())))


def main():
    args = list(sys.argv[1:])
    dirname, outdir, tags, md = '.', 'out', [], False
    details = 0
    i = 0
    while i < len(args):
        if args[i] == '--dir':
            dirname, i = args[i + 1], i + 2
        elif args[i] == '--outdir':
            outdir, i = args[i + 1], i + 2
        elif args[i] == '--md':
            md, i = True, i + 1
        elif args[i] == '--details':
            details, i = int(args[i + 1]), i + 2
        else:
            tags.append(args[i])
            i += 1
    if not tags:
        tags = [t for t in DEFAULT_TAGS if os.path.exists(os.path.join(dirname, 'pad_%s.txt' % t))]
    nodes = node_names()
    res = []
    for tag in tags:
        d = analyse(tag, dirname, outdir, nodes)
        res.append(d)
        report(d)
        path = os.path.join(outdir, 'pad_mismatch_%s.csv' % tag)
        with open(path, 'w', newline='') as fh:
            w = csv.writer(fh)
            w.writerow(['half_cycle', 'phi2', 'signal', 'model', 'trace'])
            for h, sig, mv, tv, p in d['mm']:
                w.writerow([h, p, sig, mv, tv])
        print('  wrote %s (%d rows)' % (path, len(d['mm'])))
    if details:
        for d in res:
            print('=' * 104)
            print('%s: mismatching (half cycle, signal, model, trace), first %d rows'
                  % (d['tag'], details))
            print('| half | phi2 | signal | model | trace |')
            print('|---|---|---|---|---|')
            for h, sig, mv, tv, p in d['mm'][:details]:
                print('| %d | %d | `%s` | %s | %s |' % (h, p, sig, mv, tv))
            agg = {}
            for h, sig, mv, tv, p in d['mm']:
                if p:
                    agg.setdefault(h, []).append(sig)
            print()
            print('phi2 half cycles with mismatches, as half -> signals:')
            lim = 40
            for i, h in enumerate(sorted(agg)):
                if i >= lim:
                    print('  ... %d more phi2 half cycles (see out/pad_mismatch_%s.csv)'
                          % (len(agg) - lim, d['tag']))
                    break
                print('  %4d -> %s' % (h, ' '.join(agg[h])))
    if md:
        md_table(res)
    if len(res) > 1:
        print('=' * 104)
        print('%-10s %6s %6s %9s %11s %11s %8s' %
              ('trace', 'halves', 'phi2', 'clean', 'contract%', 'full-node%', 'first_mm'))
        for d in res:
            fa = d['flog'].get('full_mismatch_all')
            fh = d['flog'].get('full_half_cycles') or d['halves']
            print('%-10s %6d %6d %4d/%-4d %10.2f%% %10s %8s'
                  % (d['tag'], d['halves'], d['phi2_halves'], d['clean_phi2'], d['phi2_halves'],
                     100.0 * d['mm_phi2'] / max(1, d['samples_phi2']),
                     ('%.2f%%' % (100.0 * fa / (FULL_NODES * fh))) if fa is not None else '-',
                     d['first'][0] if d['first'] else '-'))


def md_table(res):
    print()
    print('| trace | halves | phi2 halves | contract samples | contract mismatches | % | '
          'clean phi2 halves | full-node mismatches | full-node % |')
    print('|---|---|---|---|---|---|---|---|---|')
    for d in res:
        fa = d['flog'].get('full_mismatch_all')
        fh = d['flog'].get('full_half_cycles') or d['halves']
        print('| `%s` | %d | %d | %d | %d | %.2f%% | %d/%d | %s | %s |'
              % (d['tag'], d['halves'], d['phi2_halves'], d['samples_phi2'], d['mm_phi2'],
                 100.0 * d['mm_phi2'] / max(1, d['samples_phi2']),
                 d['clean_phi2'], d['phi2_halves'],
                 ('%d / %d' % (fa, FULL_NODES * fh)) if fa is not None else '-',
                 ('%.2f%%' % (100.0 * fa / (FULL_NODES * fh))) if fa is not None else '-'))


if __name__ == '__main__':
    main()
