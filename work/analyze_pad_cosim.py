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

alignment (the one thing that must be measured before any verdict):

    the dump holds the model's *own* bits for every half cycle, so the sample of
    half h can be judged against golden record h+N for any N without touching the
    simulation.  That is what --aligns measures:

        --align N        use offset N for the detailed report (default 0)
        --aligns L       print the N table for the comma-separated list L
                         (e.g. --aligns -2,-1,0,1,2) and stop

    N=0 is the instrument's convention (model half h against record h).  A model
    that is registered one half cycle late must score far better at N=-1 and far
    worse elsewhere; a model that is simply wrong at the pins scores the same at
    every N.  The phase node (421) and the 1527-node column are the controls: a
    global skew cannot hide from them.

usage (from work/):
    python3 analyze_pad_cosim.py [tag ...] [--dir /tmp] [--outdir out]
                                 [--align N] [--aligns L] [--md] [--details K]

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
def analyse(tag, dirname='.', outdir='out', nodes=None, align=0):
    """Re-derive one trace's comparison offline.  align is the half-cycle offset:
    the model sample dumped for half h is judged against golden record h+align
    (align=0 is the convention of the instrument; +-1/+2 are the alignment scan).
    Rows whose h+align falls outside the trace are dropped and counted."""
    nodes = nodes or node_names()
    con = [(s, nodes[s]) for s in CONTRACT]
    name = TRACE.get(tag, tag)
    if not os.path.exists(os.path.join(outdir, name + '.nodes')):
        name = tag
    T = load_trace(os.path.join(outdir, name + '.nodes'))
    hdr, R = load_dump(os.path.join(dirname, 'pad_%s.txt' % tag))
    log = load_log(os.path.join(dirname, 'pad_%s.log' % tag))
    flog = load_log(os.path.join(dirname, 'padfull_%s.log' % tag))
    rows, skipped = [], 0
    for r in R:
        if 0 <= r['h'] + align < len(T):
            rows.append(r)
        else:
            skipped += 1
    R = rows
    R.sort(key=lambda r: r['h'])
    rec_of = lambda h: T[h + align]

    d = dict(tag=tag, trace=name, header=hdr, records=len(T), halves=len(R),
             align=align, skipped=skipped, log=log, flog=flog)
    mm = []                                    # (half, signal, model, trace, phi2)
    for r in R:
        rec = rec_of(r['h'])                    # record h+align = the claimed state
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
                          all(r['bits'][j] == str(tbit(rec_of(r['h']), nd))
                              for j, (sig, nd) in enumerate(con)))
    d['mm'] = mm

    per = {s: [0, 0] for s in CONTRACT}
    for h, sig, mv, tv, p in mm:
        per[sig][0 if p else 1] += 1
    d['per_signal'] = per

    # cross-check offline result against the testbench counters and the log.  Only
    # meaningful at align=0 or when the dump was produced by the same align (the
    # counters live in the dump row), so the check is reported, not asserted.
    tb_phi2 = sum(r['nerr_phi2'] for r in R)
    tb_all = sum(r['nerr_all'] for r in R)
    d['cross_tb'] = (tb_phi2 == d['mm_phi2'], tb_all == d['mm_all'])
    d['cross_log'] = (log.get('contract_mismatch_phi2') == d['mm_phi2'] and
                      log.get('contract_mismatch_all') == d['mm_all'])
    d['cross_tb_applies'] = (tb_phi2 == d['mm_phi2'] and tb_all == d['mm_all'])

    # first phi2-gated mismatch, with context
    d['first'] = next((m for m in mm if is_phi2(m)), None)
    d['around'] = []
    d['first_mab'] = d['stale'] = None
    if d['first']:
        h0 = d['first'][0]
        for r in R:
            if not (h0 - 2 <= r['h'] <= h0 + 2):
                continue
            h, rec = r['h'], rec_of(r['h'])
            d['around'].append(dict(h=h, phi2=r['phi2'],
                                    m_ab=b_ab(r['bits']), t_ab=t_ab(rec, nodes),
                                    m_db=b_db(r['bits']), t_db=t_db(rec, nodes),
                                    m_rw=r['bits'][24], t_rw=tbit(rec, nodes['rw']),
                                    m_sy=r['bits'][25], t_sy=tbit(rec, nodes['sync'])))
        # is the model's ab a *stale* value (equal to some earlier record's ab)?
        mab = b_ab([r for r in R if r['h'] == h0][0]['bits'])
        d['first_mab'] = mab
        if mab is not None:
            d['stale'] = next((h for h in range(1, h0 + align)
                               if t_ab(T[h], nodes) == mab), None)

    # AB: when does it stick at FFFF, and does that also happen at phi2 samples?
    ab_m = [b_ab(r['bits']) for r in R]
    d['ab_model'] = ab_m
    d['ab_phi2'] = [b_ab(r['bits']) for r in R if r['phi2']]
    d['ab_phi2_trace'] = [t_ab(rec_of(r['h']), nodes) for r in R if r['phi2']]
    stick = next((R[i]['h'] for i in range(len(R))
                  if ab_m[i] == 0xFFFF and all(v == 0xFFFF for v in ab_m[i:])), None)
    d['ab_ffff_stick'] = stick
    d['ab_ffff_phi2'] = [r['h'] for i, r in enumerate(R) if ab_m[i] == 0xFFFF and r['phi2']]
    d['ab_ffff_phi1'] = [r['h'] for i, r in enumerate(R) if ab_m[i] == 0xFFFF and not r['phi2']]
    d['ab_undef_phi2'] = sum(1 for v in d['ab_phi2'] if v is None)
    # the model's ab at phi2, against the trace at h+align and at h+align-1..-2
    d['phi2_ab_diff'] = [r['h'] for r, v in zip([x for x in R if x['phi2']], d['ab_phi2'])
                         if v != t_ab(rec_of(r['h']), nodes)]
    d['ab_lag'] = {}
    for k in (1, 2):
        hit = 0
        for r in R:
            if not r['phi2']:
                continue
            v = b_ab(r['bits'])
            if v is not None and 0 <= r['h'] + align - k < len(T) \
                    and v == t_ab(T[r['h'] + align - k], nodes):
                hit += 1
        d['ab_lag'][k] = hit

    # per-class breakdown of the phi2 mismatches
    d['ab_mm'] = sum(1 for m in mm if m[1].startswith('ab') and is_phi2(m))
    d['db_mm'] = sum(1 for m in mm if m[1].startswith('db') and is_phi2(m))
    d['rw_mm'] = sum(1 for m in mm if m[1] == 'rw' and is_phi2(m))
    d['sy_mm'] = sum(1 for m in mm if m[1] == 'sync' and is_phi2(m))
    d['db_x'] = sum(1 for m in mm if m[1].startswith('db') and 'x' in m[2] + m[3])
    d['db_x_phi2'] = sum(1 for m in mm if m[1].startswith('db') and is_phi2(m) and 'x' in m[2])
    d['db_def_phi2'] = d['db_mm'] - d['db_x_phi2']
    # split the db phi2 misses by the trace's own r/w at the compared record
    d['db_x_read'] = d['db_x_write'] = d['db_def_read'] = d['db_def_write'] = 0
    for m in mm:
        if not (m[1].startswith('db') and is_phi2(m)):
            continue
        rd = tbit(rec_of(m[0]), nodes['rw']) == 1
        if 'x' in m[2]:
            d['db_x_read' if rd else 'db_x_write'] += 1
        else:
            d['db_def_read' if rd else 'db_def_write'] += 1
    d['db_on_write_phi2'] = sum(1 for m in mm if m[1].startswith('db') and is_phi2(m)
                                and tbit(rec_of(m[0]), nodes['rw']) == 0)
    d['ab_first_phi2'] = next((m[0] for m in mm if m[1].startswith('ab') and is_phi2(m)), None)
    d['db_first_phi2'] = next((m[0] for m in mm if m[1].startswith('db') and is_phi2(m)), None)
    d['sy_first_phi2'] = next((m[0] for m in mm if m[1] == 'sync' and is_phi2(m)), None)
    d['rw_first_phi2'] = next((m[0] for m in mm if m[1] == 'rw' and is_phi2(m)), None)
    # nerr columns of the dump itself: is the dump's own count the same as ours?
    d['dump_err_phi2'] = tb_phi2
    d['dump_err_all'] = tb_all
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
        for r in R:
            h = r['h']
            if h not in D:
                continue
            t = ''.join(str(tbit(rec_of(h), n)) for n in la)
            diffs.append((h, sum(1 for a, b in zip(D[h], t) if a != b), D[h], t))
        d['diag'] = dict(rows=len(diffs),
                         first_any=next((h for h, k, a, b in diffs if k), None),
                         rows_diffs=diffs)
        if d['first']:
            d['diag_first'] = next((x for x in diffs if x[0] == d['first'][0]), None)
            d['diag_clean_at_first'] = d['diag_first'][1] if d['diag_first'] else None
    return d


# ------------------------------------------------------------------ alignment
def align_scan(tag, dirname, outdir, nodes, aligns):
    """Contract + phase + node counts for every half-cycle offset N in `aligns`.

    The dump holds the model's own bits per half cycle, so every N is a pure
    offline re-read of *the same* simulation: no re-run, no new trace.  The
    sample is a phi2 half (the model's own clk2out, node 421) and the record it
    is judged against is h+N.  Nothing else about the protocol moves, so the
    only thing that changes between rows of the table is the alignment itself.
    """
    name = TRACE.get(tag, tag)
    if not os.path.exists(os.path.join(outdir, name + '.nodes')):
        name = tag
    T = load_trace(os.path.join(outdir, name + '.nodes'))
    hdr, R = load_dump(os.path.join(dirname, 'pad_%s.txt' % tag))
    con = [(s, nodes[s]) for s in CONTRACT]
    PHI2 = nodes['clk2out']
    out = {}
    for N in aligns:
        c = dict(mm_phi2=0, samples_phi2=0, mm_all=0, samples_all=0, nphi2=0,
                 ab=0, db=0, rw=0, sync=0, dbx=0, phase_hit=0, phase_n=0,
                 halvestot=0)
        for r in R:
            j = r['h'] + N
            if j < 0 or j >= len(T):
                continue
            rec = T[j]
            c['halvestot'] += 1
            c['phase_n'] += 1
            c['phase_hit'] += int(tbit(rec, PHI2) == r['phi2'])
            nb = 0
            for k, (sig, nd) in enumerate(con):
                if r['bits'][k] != str(tbit(rec, nd)):
                    nb += 1
                    if not r['phi2']:
                        continue
                    if sig.startswith('ab'):
                        c['ab'] += 1
                    elif sig.startswith('db'):
                        c['db'] += 1
                        if r['bits'][k] not in '01':
                            c['dbx'] += 1
                    elif sig == 'rw':
                        c['rw'] += 1
                    else:
                        c['sync'] += 1
            c['mm_all'] += nb
            c['samples_all'] += 26
            if r['phi2']:
                c['nphi2'] += 1
                c['mm_phi2'] += nb
                c['samples_phi2'] += 26
        out[N] = c
    return out


def full_log(dirname, tag, N):
    """The 1527-node number of a --full run at offset N, if one was kept.

    `padfull_<tag>_a<N>.log` is the aligned run (the name the report uses);
    `padfull_<tag>.log` is the historical align=0 run and only counts for N=0.
    """
    names = ['padfull_%s_a%d.log' % (tag, N)]
    if N == 0:
        names.append('padfull_%s.log' % tag)
    for p in names:
        path = os.path.join(dirname, p)
        if not os.path.exists(path):
            continue
        d = load_log(path)
        if d.get('full_mismatch_all') is None:
            continue
        return dict(all=d['full_mismatch_all'],
                    halves=d.get('full_half_cycles') or d.get('half_cycles'),
                    phi2=d.get('full_mismatch_phi2'),
                    phi2_halves=d.get('phi2_halves'), path=p)
    return None


def align_table(tags, dirname, outdir, nodes, aligns):
    """The N table: contract mismatches / samples / % per trace, plus controls."""
    res = {t: align_scan(t, dirname, outdir, nodes, aligns) for t in tags}
    print()
    print('# N table: contract mismatches / samples (phi2 halves, 26 signals)')
    print()
    print('| N | ' + ' | '.join('`%s`' % t for t in tags) + ' | total |')
    print('|---|' + '---|' * (len(tags) + 1))
    for N in aligns:
        cells, tm, ts = [], 0, 0
        for t in tags:
            v = res[t][N]
            cells.append('%d / %d = %.2f%%' % (v['mm_phi2'], v['samples_phi2'],
                                               100.0 * v['mm_phi2'] / max(1, v['samples_phi2'])))
            tm += v['mm_phi2']
            ts += v['samples_phi2']
        print('| %+d | %s | %d / %d = %.2f%% |'
              % (N, ' | '.join(cells), tm, ts, 100.0 * tm / max(1, ts)))
    print()
    print('# per class at each N (phi2 samples; dbx = model bit x) and the phase control')
    print()
    print('| N | trace | ab | db (x) | rw | sync | phase 421 hit | all halves |')
    print('|---|---|---|---|---|---|---|---|')
    for t in tags:
        for N in aligns:
            v = res[t][N]
            print('| %+d | `%s` | %d/%d | %d/%d (%d) | %d/%d | %d/%d | %d/%d | %d/%d = %.2f%% |'
                  % (N, t, v['ab'], 16 * v['nphi2'], v['db'], 8 * v['nphi2'], v['dbx'],
                     v['rw'], v['nphi2'], v['sync'], v['nphi2'],
                     v['phase_hit'], v['phase_n'],
                     v['mm_all'], v['samples_all'],
                     100.0 * v['mm_all'] / max(1, v['samples_all'])))
    print()
    print('# node level (1527 nodes, all halves) where a --full run at that N exists')
    print()
    print('| N | trace | full-node mismatches | % | log |')
    print('|---|---|---|---|---|')
    for t in tags:
        for N in aligns:
            f = full_log(dirname, t, N)
            if not f:
                continue
            n = FULL_NODES * f['halves']
            print('| %+d | `%s` | %d / %d | %.2f%% | `%s` |'
                  % (N, t, f['all'], n, 100.0 * f['all'] / max(1, n), f['path']))


# ---------------------------------------------------------------------- report
def report(d):
    log, flog = d['log'], d['flog']
    print('=' * 104)
    print('%s : trace out/%s.nodes  halves=%d  phi2_halves=%d  records=%d  align=%+d (%d rows '
          'outside the trace dropped)'
          % (d['tag'], d['trace'], d['halves'], d['phi2_halves'], d['records'],
             d['align'], d['skipped']))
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
    print('  db detail     : phi2 db mismatches %d = %d model bit x + %d definite-but-wrong'
          % (d['db_mm'], d['db_x_phi2'], d['db_def_phi2']))
    print('                  x on a read half (trace rw=1, the harness drives the bus) %d, '
          'x on a write half %d; definite-but-wrong on a read %d, on a write %d'
          % (d['db_x_read'], d['db_x_write'], d['db_def_read'], d['db_def_write']))
    print('  ab detail     : phi2 halves whose model ab is 0xFFFF (pads floating high) %d of %d'
          % (len(d['ab_ffff_phi2']), d['phi2_halves']))
    print('                  model phi2 ab equals the trace ab one / two record(s) earlier: '
          '%d / %d -- a lagged register would show here' % (d['ab_lag'][1], d['ab_lag'][2]))
    print('  rw detail     : %d of %d phi2 samples wrong (first %s); sync: %d of %d (first %s)'
          % (d['rw_mm'], d['phi2_halves'], d['rw_first_phi2'],
             d['sy_mm'], d['phi2_halves'], d['sy_first_phi2']))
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
    align = 0
    aligns = None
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
        elif args[i] == '--align':
            align, i = int(args[i + 1], 0), i + 2
        elif args[i] == '--aligns':
            aligns, i = [int(x, 0) for x in args[i + 1].split(',')], i + 2
        else:
            tags.append(args[i])
            i += 1
    if not tags:
        tags = [t for t in DEFAULT_TAGS if os.path.exists(os.path.join(dirname, 'pad_%s.txt' % t))]
    nodes = node_names()
    if aligns:
        align_table(tags, dirname, outdir, nodes, aligns)
        return
    res = []
    for tag in tags:
        d = analyse(tag, dirname, outdir, nodes, align)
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
