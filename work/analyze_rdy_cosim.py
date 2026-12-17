#!/usr/bin/env python3
"""analyze_rdy_cosim.py -- decode the RDY co-simulation runs.

Reads what gen_rdy_cosim_tb.py produced:
  * the testbench's own log   (`cosim: half_cycles=... errors=...`)
  * the per-half-cycle dump   (`+rtl=<file>`)
and compares them with the golden traces in out/.

Dump line: h clk_before rdy_in rw sync errors_this_half <ab bits 0..15> <q bits 0..409>

  * every dump field is a single-bit or small-integer read of the RTL.  Icarus
    12.0 mis-reports very wide vectors (a 1725/1728-bit %h, or a variable
    part-select of one, comes back with X where the individual bits read
    0/1 -- verified with a 1-record run), so the record is printed bit by bit.
  * `rw` is the RTL's `we` port = netlist node 1156 = R/W, **1 = read**
    (`assign we = nd[1156]`; trace_rdy.c logs the same node as `rw`).
  * `q_dbg` is the 410-bit latch state, q index -> netlist node from
    gen/map_synth.csv (dir=out).
  * record h of a .nodes file is the state after h steps = exactly what the
    testbench compares after its h-th half cycle, so RTL row h <-> record h.

The decisive comparison is split in two, because the L2 model is a
*teacher-forced* free-running cosim and its address latches are part of the
5.99% inexact state (README §5.1: adh/adl are bus latches):

  1. address bus: per half cycle, RTL `ab` vs the trace's 16 ab nodes.
     Reported because it is what RDY freezes, with the caveat that in the
     baseline run (no stall at all) the model's AB already leaves the trace at
     half 7 and sticks at FFFF from half 14 -- identically in out/m2.nodes.
  2. state advance: how many of the 410 latches change from one half cycle to
     the next, over the trace's frozen window.  The switch-level measurement
     (SPEC §9.9.1) says 0 of 410 change while RDY is low (4 in two scenarios,
     all clock-phase/RDY-chain bits).  A model that honours RDY must show the
     same; a model that ignores RDY keeps clocking.

usage:
    python3 analyze_rdy_cosim.py <coretag> [logdir] [dumpprefix]
      e.g. python3 analyze_rdy_cosim.py seq   # /tmp/rdy_seq_<trace>.log, /tmp/rtl_seq_<trace>.txt
           python3 analyze_rdy_cosim.py flat
"""
import csv
import os
import re
import sys

AB = [268, 451, 1340, 211, 435, 736, 887, 1493,
      230, 148, 1443, 399, 1237, 349, 672, 195]
RW, RDY = 1156, 89

SCEN = [('base',          'trace_rdy_base'),
        ('s1_phi1_read',  'trace_rdy_s1_phi1_read'),
        ('s2_phi2_read',  'trace_rdy_s2_phi2_read'),
        ('s3_phi1_write', 'trace_rdy_s3_phi1_write'),
        ('s4_phi2_write', 'trace_rdy_s4_phi2_write'),
        ('s5_phi1_incwr', 'trace_rdy_s5_phi1_incwr'),
        ('s6_phi2_incwr', 'trace_rdy_s6_phi2_incwr'),
        ('s7_phi1_fetch', 'trace_rdy_s7_phi1_fetch'),
        ('s8_phi2_fetch', 'trace_rdy_s8_phi2_fetch'),
        ('s9_long_read',  'trace_rdy_s9_long_read')]

Q2NODE = {}
for _r in csv.DictReader(open('gen/map_synth.csv')):
    if _r['dir'] == 'out':
        Q2NODE[int(_r['index'])] = int(_r['node'])
QLIST = [Q2NODE[i] for i in sorted(Q2NODE)]


# --------------------------------------------------------------------- loading
def load_trace(prefix, outdir='out'):
    data = open(os.path.join(outdir, prefix + '.nodes'), 'rb').read()
    assert len(data) % 216 == 0, 'record size is not 216 bytes'
    return [data[i:i + 216] for i in range(0, len(data), 216)]


def load_sum(prefix, outdir='out'):
    d = {}
    for line in open(os.path.join(outdir, prefix + '.sum')):
        k, _, v = line.strip().partition('=')
        d[k] = v
    return d


def load_rtl(path):
    rows = []
    for line in open(path):
        f = line.split()
        rows.append(dict(h=int(f[0]), clkb=int(f[1]), rdy=int(f[2]), rw=int(f[3]),
                         sync=f[4], errs=int(f[5]),
                         ab=(int(f[6][::-1], 2) if 'x' not in f[6].lower() else None),
                         q=f[7]))
    return rows


def load_log(path):
    out = {'errors': None, 'nodes': None, 'watch': {}}
    for line in open(path):
        m = re.search(r'half_cycles=(\d+) errors=(\d+)', line)
        if m:
            out['half_cycles'] = int(m.group(1))
            out['errors'] = int(m.group(2))
        m = re.search(r'nodes_with_errors=(\d+)', line)
        if m:
            out['nodes'] = int(m.group(1))
        m = re.search(r'watch (.*)', line)
        if m:
            for kv in m.group(1).split():
                k, _, v = kv.partition('=')
                out['watch'][k] = int(v)
    return out


def tbit(rec, node):
    return (rec[node >> 3] >> (node & 7)) & 1


def t_ab(rec):
    return sum(tbit(rec, n) << i for i, n in enumerate(AB))


def t_latches(rec):
    return ''.join(str(tbit(rec, n)) for n in QLIST)


def popdiff(a, b):
    """bits that differ between two bit strings ('x' counts as differing)."""
    return sum(1 for x, y in zip(a, b) if x != y)


def r_popdiff(a, b):
    n = x = 0
    for p, q in zip(a, b):
        if p != q:
            n += 1
            if q == 'x' or p == 'x':
                x += 1
    return n, x


# -------------------------------------------------------------------- analysis
def analyse(core, logdir, dumpprefix, verbose=True):
    res = {}
    for label, prefix in SCEN:
        log = load_log(os.path.join(logdir, 'rdy_%s_%s.log' % (core, label)))
        R = load_rtl(os.path.join(dumpprefix + '_%s.txt' % label))
        T = load_trace(prefix)
        sm = load_sum(prefix)
        n = len(R)

        first_ab = next((h for h in range(1, min(n, len(T) - 1) + 1)
                         if R[h - 1]['ab'] != t_ab(T[h])), None)
        first_err = next((R[i]['h'] for i in range(n) if R[i]['errs'] != 0), None)
        rdy0 = [R[i]['h'] for i in range(n) if R[i]['rdy'] == 0]

        d = dict(label=label, log=log, half=n, first_ab=first_ab, first_err=first_err,
                 rdy0=rdy0)
        sh = sm.get('stall_half', '-')
        if sh not in ('-', '') and rdy0:
            sh, sl = int(sh), int(sm['stall_len'])
            rel = sh + sl
            w0, w1 = rdy0[0], rdy0[-1]          # first/last half with rdy low
            # ---- the trace's own latches, as trace_rdy.c wrote them
            tl = [x.rstrip('\n') for x in open('out/%s.latch' % prefix)]
            rl = [R[i]['q'] for i in range(n)]
            # phase-aligned (one whole cycle = 2 halves) state change
            t2 = [popdiff(tl[h], tl[h - 2]) for h in range(w0, w1 + 1) if h >= 2]
            r2 = [r_popdiff(rl[h - 1], rl[h - 3])[0] for h in range(w0, w1 + 1) if h >= 2]
            # raw per-half change, for the clock-phase bits
            t1 = [popdiff(tl[h], tl[h - 1]) for h in range(w0, w1 + 1) if h >= 1]
            r1 = [r_popdiff(rl[h - 1], rl[h - 2])[0] for h in range(w0, w1 + 1) if h >= 1]
            d.update(stall=(sh, sl, rel), win=(w0, w1),
                     t_ab=sorted(set(t_ab(T[h]) for h in range(w0, w1 + 1))),
                     r_ab=sorted(set(R[h - 1]['ab'] for h in range(w0, min(w1, n) + 1)),
                                 key=lambda v: -1 if v is None else v),
                     t_phi2=sorted(set((t_ab(T[h]), tbit(T[h], RW))
                                       for h in range(w0, w1 + 1) if tbit(T[h], RDY) == 0)),
                     r_phi2=sorted(set((R[h - 1]['ab'], R[h - 1]['rw'])
                                       for h in range(w0, min(w1, n) + 1)
                                       if R[h - 1]['clkb'] == 0),
                                   key=lambda p: -1 if p[0] is None else p[0]),
                     t2=t2, r2=r2, t1=t1, r1=r1,
                     t2_zero=sum(1 for v in t2 if v == 0), r2_zero=sum(1 for v in r2 if v == 0),
                     t_resume=next((h for h in range(w1, len(T)) if t_ab(T[h]) != t_ab(T[w1])), None),
                     r_resume=next((h for h in range(w1, n + 1)
                                    if R[h - 1]['ab'] != R[w1 - 1]['ab']), None))
        res[label] = d
        if verbose:
            print_one(core, d)
    return res


def print_one(core, d):
    lg = d['log']
    print('%-5s %-15s halves=%3d errors=%6s nodes_err=%4s  first_err_half=%s  first_AB_diff=%s'
          % (core, d['label'], d['half'], lg['errors'], lg['nodes'],
             d['first_err'], d['first_ab']))
    if 'stall' in d:
        sh, sl, rel = d['stall']
        w0, w1 = d['win']
        print('        rdy low at half %d..%d (%d halves); stall step window [%d,%d)'
              % (w0, w1, len(d['rdy0']), sh, rel))
        print('        AB in that window  trace %s   RTL %s'
              % (['%04X' % v for v in d['t_ab']],
                 [('%04X' % v) if v is not None else 'undefined' for v in d['r_ab']]))
        fmt_pair = lambda p: ('%04X,%d' % p) if p[0] is not None else ('undefined,%d' % p[1])
        print('        (AB,rw) per phi2   trace %s   RTL %s'
              % ([fmt_pair(p) for p in d['t_phi2']],
                 [fmt_pair(p) for p in d['r_phi2']]))
        print('        410 latches, phase-aligned (2-half) change per cycle:')
        print('           trace %s   -> %d/%d cycles with 0 bits changed'
              % (d['t2'], d['t2_zero'], len(d['t2'])))
        print('           RTL   %s   -> %d/%d cycles with 0 bits changed'
              % (d['r2'], d['r2_zero'], len(d['r2'])))
        print('        410 latches, raw per-half change: trace %s | RTL %s'
              % (d['t1'], d['r1']))
        print('        bus moves again at: trace %s, RTL %s' % (d['t_resume'], d['r_resume']))
    w = lg['watch']
    print('        watch: rdy89=%s notRdy0_248=%s n958=%s cp1=%s clk2out=%s sync539=%s rw1156=%s'
          % (w.get('rdy89'), w.get('notRdy0_248'), w.get('n958'), w.get('cp1_710'),
             w.get('clk2out_421'), w.get('sync539'), w.get('rw1156')))


def main():
    core = sys.argv[1] if len(sys.argv) > 1 else 'seq'
    logdir = sys.argv[2] if len(sys.argv) > 2 else '/tmp'
    dumpprefix = sys.argv[3] if len(sys.argv) > 3 else '/tmp/rtl_' + core
    res = analyse(core, logdir, dumpprefix)
    base = res['base']['log']['errors']
    print()
    print('%-15s %8s %6s %9s %7s %9s %10s' % (
        'trace', 'errors', 'nodes', 'delta', 'rdy=0', '1st_AB', '248_errs'))
    for label, prefix in SCEN:
        d = res[label]
        print('%-15s %8d %6d %+9d %7d %9s %10s' % (
            label, d['log']['errors'], d['log']['nodes'],
            d['log']['errors'] - base, len(d['rdy0']), d['first_ab'],
            d['log']['watch'].get('notRdy0_248')))


if __name__ == '__main__':
    main()
