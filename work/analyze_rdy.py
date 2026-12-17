#!/usr/bin/env python3
"""analyze_rdy.py -- read the trace_rdy.c traces and answer the five RDY questions.

Everything printed here is decoded from the files in out/ (plus the node lists in
src/perfect6502/netlist_6502.h and gen/latch_slot.csv); nothing is assumed.

Traces are produced by (from work/):

  cc -O3 -I../src/perfect6502 -o /tmp/trace_rdy trace_rdy.c \
     ../src/perfect6502/perfect6502.o ../src/perfect6502/netlist_sim.o

  #                  image base cycles prefix                      records stall half len
  /tmp/trace_rdy      -    0x4000 200  out/trace_rdy_base          500   -   0
  /tmp/trace_rdy      -    0x4000 200  out/trace_rdy_s1_phi1_read  500  20  10
  /tmp/trace_rdy      -    0x4000 200  out/trace_rdy_s2_phi2_read  500  21  10
  /tmp/trace_rdy      -    0x4000 200  out/trace_rdy_s3_phi1_write 500  26  10
  /tmp/trace_rdy      -    0x4000 200  out/trace_rdy_s4_phi2_write 500  27  10
  /tmp/trace_rdy      -    0x4000 200  out/trace_rdy_s5_phi1_incwr 500  34  10
  /tmp/trace_rdy      -    0x4000 200  out/trace_rdy_s6_phi2_incwr 500  35  10
  /tmp/trace_rdy      -    0x4000 200  out/trace_rdy_s7_phi1_fetch 500  16  10
  /tmp/trace_rdy      -    0x4000 200  out/trace_rdy_s8_phi2_fetch 500  17  10
  /tmp/trace_rdy      -    0x4000 200  out/trace_rdy_s9_long_read  500  21  40
  # poke runs: the harness pokes memory[] like a peripheral changing RAM would
  /tmp/trace_rdy - 0x4000 200 out/trace_rdy_p0_poke     500 -  0  gen/latch_slot.csv 20:16:153
  /tmp/trace_rdy - 0x4000 200 out/trace_rdy_p1_poke_mid 500 21 10 gen/latch_slot.csv 25:16:153
  /tmp/trace_rdy - 0x4000 200 out/trace_rdy_p2_poke_rel 500 21 10 gen/latch_slot.csv 30:16:153
  # 32-cycle runs for "did the store land?" -- they end while rdy is still low
  /tmp/trace_rdy - 0x4000 32 out/trace_rdy_w0_nowrite  70  -  0
  /tmp/trace_rdy - 0x4000 32 out/trace_rdy_w1_phi1_wr  70  26 60
  /tmp/trace_rdy - 0x4000 32 out/trace_rdy_w2_phi2_wr  70  27 60
  /tmp/trace_rdy - 0x4000 32 out/trace_rdy_w3_phi1_inc 70  34 60
  /tmp/trace_rdy - 0x4000 32 out/trace_rdy_w4_phi2_inc 70  35 60

  python3 analyze_rdy.py            # prints everything below

Measured on the 400-half traces in out/ (200 cycles of the loop), 10-half stalls
unless noted (s9 = 40 halves):

  * RDY is honoured at phi1.  rdy=0 applied before the phi1 step stops that very
    half from latching the next address (s1: AB stays 4001, s3: 4003, s7: FFFD),
    so the cycle that was about to be presented never appears on the bus.
  * rdy=0 applied before a phi2 step does not abort the access: the read/write
    happens on the bus in that same half (s2: read of $0010 -> $33, s4: write of
    $0011 <- $33) and the CPU stops at the next phi1.
  * While stalled the address bus is frozen (one AB value for the whole stall)
    and the same (AB, R/W) pair is presented once per phi2.  clk1out/clk2out keep
    toggling: RDY does not stop the clock, it stops the state advance.
  * The 410 latch bits of gen/latch_slot.csv do not change while frozen except
    for clock-phase nodes and the RDY chain (notRdy0.delay_559, q_n1170_661,
    n387); in s1/s3/s4/s6/s7/s8 the whole 1725-node record is identical between
    the first and the last half of the freeze.  No PC/IR/AB/R-W bit moves.
  * A write cycle is never aborted by rdy=0.  rdy=0 first applied in the write's
    own phi2 leaves the CPU running 3 more halves (s4) before it halts; for the
    two writes of INC zp (s6) it runs 5 more halves and both writes complete.  A
    stall that starts at phi1 before the write (s3) simply defers it: no spurious
    write reaches the bus.
  * On release the interrupted cycle is presented once more, with whatever data
    the bus has at that time (TABLE 5: a poke during the stall is what the CPU
    ends up using), then the CPU advances on the next phi1.  The next opcode
    fetch follows 1-3 half cycles after rdy=1 depending on where the freeze sat.

usage: python3 analyze_rdy.py [outdir]
"""
import csv
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, 'out')
GEN = os.path.join(HERE, 'gen')

# ---- node numbers: src/perfect6502/netlist_6502.h (sync_ is commented out
# there, its number comes from gen/name_table.csv = visual6502 "sync_")
AB   = [268, 451, 1340, 211, 435, 736, 887, 1493,
        230, 148, 1443, 399, 1237, 349, 672, 195]
DB   = [1005, 82, 945, 650, 1393, 175, 1591, 1349]
A    = [737, 1234, 978, 162, 727, 858, 1136, 1653]
X    = [1216, 98, 1, 1648, 85, 589, 448, 777]
Y    = [64, 1148, 573, 305, 989, 615, 115, 843]
S    = [1403, 183, 81, 1532, 1702, 1098, 1212, 1435]
P    = [687, 1444, 1421, 439, 1119, 0, 77, 1370]
PCL  = [1139, 1022, 655, 1359, 900, 622, 377, 1611]
PCH  = [1670, 292, 502, 584, 948, 49, 1551, 205]
NOTIR = [194, 702, 1182, 1125, 26, 1394, 895, 1320]
RW, SYNC, RDY, CLK0 = 1156, 539, 89, 1171
CP1, CLK1, CLK2 = 710, 1163, 421

SCEN = [                                  # (label, prefix, stall_half, stall_len)
    ('base',          'trace_rdy_base',          None, None),
    ('s1_phi1_read',  'trace_rdy_s1_phi1_read',   20, 10),
    ('s2_phi2_read',  'trace_rdy_s2_phi2_read',   21, 10),
    ('s3_phi1_write', 'trace_rdy_s3_phi1_write',  26, 10),
    ('s4_phi2_write', 'trace_rdy_s4_phi2_write',  27, 10),
    ('s5_phi1_incwr', 'trace_rdy_s5_phi1_incwr',  34, 10),
    ('s6_phi2_incwr', 'trace_rdy_s6_phi2_incwr',  35, 10),
    ('s7_phi1_fetch', 'trace_rdy_s7_phi1_fetch',  16, 10),
    ('s8_phi2_fetch', 'trace_rdy_s8_phi2_fetch',  17, 10),
    ('s9_long_read',  'trace_rdy_s9_long_read',   21, 40),
]
WRITE_RUNS = [
    ('w0_nostall',        'trace_rdy_w0_nowrite',  None, None),
    ('w1_phi1_before_wr', 'trace_rdy_w1_phi1_wr',  26, 60),
    ('w2_phi2_the_wr',    'trace_rdy_w2_phi2_wr',  27, 60),
    ('w3_phi1_before_inc','trace_rdy_w3_phi1_inc', 34, 60),
    ('w4_phi2_inc_wr',    'trace_rdy_w4_phi2_inc', 35, 60),
]
POKE_RUNS = [
    ('no poke (baseline)',              'trace_rdy_base'),
    ('poke $0010=$99 at 20, no stall',  'trace_rdy_p0_poke'),
    ('poke $0010=$99 at 25, mid-stall', 'trace_rdy_p1_poke_mid'),
    ('poke $0010=$99 at 30, pre-release', 'trace_rdy_p2_poke_rel'),
]


# --------------------------------------------------------------------- loading
def io_int(prefix):
    with open(os.path.join(OUT, prefix + '.io')) as f:
        out = []
        for r in csv.DictReader(f):
            out.append(dict(half=int(r['half']), clkb=int(r['clk_before']),
                            clka=int(r['clk_after']), mem=int(r['mem']),
                            ab=r['ab'], db=r['db'], rw=int(r['rw']),
                            sync=int(r['sync']), pc=r['pc'], ir=r['ir'],
                            rdy=int(r['rdy']), cp1=int(r['cp1']),
                            clk1=int(r['clk1']), clk2=int(r['clk2']),
                            notrdy=int(r['notrdy']), stalled=int(r['stalled'])))
    return out


def latch_lines(prefix):
    with open(os.path.join(OUT, prefix + '.latch')) as f:
        return [l.rstrip('\n') for l in f]


def sum_file(prefix):
    d = {}
    with open(os.path.join(OUT, prefix + '.sum')) as f:
        for line in f:
            k, _, v = line.strip().partition('=')
            d[k] = v
    return d


def records(prefix):
    data = open(os.path.join(OUT, prefix + '.nodes'), 'rb').read()
    assert len(data) % 216 == 0, 'record size is not 216 bytes'
    return [data[i:i + 216] for i in range(0, len(data), 216)]


def bit(rec, node):
    return (rec[node >> 3] >> (node & 7)) & 1


def field(rec, nodes, xor=0):
    v = 0
    for i, n in enumerate(nodes):
        v |= bit(rec, n) << i
    return v ^ xor


def decode(rec):
    return dict(ab=field(rec, AB), db=field(rec, DB), rw=field(rec, [RW]),
                sync=field(rec, [SYNC]), rdy=field(rec, [RDY]),
                a=field(rec, A), x=field(rec, X), y=field(rec, Y),
                s=field(rec, S), p=field(rec, P),
                pc=field(rec, PCL) | (field(rec, PCH) << 8),
                ir=field(rec, NOTIR, 0xFF))


LATCH = [int(r['node']) for r in csv.DictReader(open(os.path.join(GEN, 'latch_slot.csv')))]
NAME = {int(r['id']): r['name']
        for r in csv.DictReader(open(os.path.join(GEN, 'name_table.csv')))}


def phase(row):
    return 'phi1' if row['clkb'] == 1 else 'phi2'


# --------------------------------------------------------------- table 1 and 3
def table1():
    print('=' * 120)
    print('TABLE 1 -- where rdy=0 takes effect.  half h = the state after h step() calls')
    print('  phi1 = the step in which clk0 goes 1->0 (clk1out high, no bus access)')
    print('  phi2 = the step in which clk0 goes 0->1 (clk2out high; perfect6502 does the memory')
    print('         access exactly here -- step() calls handleMemory() when the old clk0 was 0)')
    print()
    print('%-15s %6s %5s %-17s %-9s %10s %5s %8s %s' % (
        'scenario', 'rdy=0@', 'phase', 'AB at that step', 'advances', 'AB while',
        'rw', 'stable', 'bus cycles while frozen'))
    d1 = {}
    for label, prefix, sh, sl in SCEN:
        if sh is None:
            continue
        rows = io_int(prefix)
        recs = records(prefix)
        rel = sh + sl
        # last half cycle in the stall window that advanced PC/IR/AB/RW
        last = None
        for h in range(sh, rel):
            a, b = decode(recs[h]), decode(recs[h + 1])
            if (a['pc'], a['ir'], a['ab'], a['rw']) != (b['pc'], b['ir'], b['ab'], b['rw']):
                last = h
        stop = (last + 1) if last is not None else sh
        win = rows[stop:rel]
        abset = sorted(set(r['ab'] for r in win))
        rwset = sorted(set(r['rw'] for r in win))
        sy = sorted(set(r['sync'] for r in win))
        acc = [r for r in win if r['mem'] == 1]
        kinds = sorted(set('%s/%s' % (r['ab'], 'R' if r['rw'] else 'W') for r in acc))
        print('%-15s %6d %5s %-17s %-9s %10s %5s %8s %d x %s (sync=%s)' % (
            label, sh, phase(rows[sh]),
            '%s->%s' % ('%04X' % decode(recs[sh])['ab'],      # state after half sh-1
                        '%04X' % decode(recs[sh + 1])['ab']),  # state after half sh
            'stop after %d' % last if last is not None else 'none', ','.join(abset),
            rwset[0], 'yes' if len(abset) == 1 else 'NO', len(acc), ','.join(kinds),
            ','.join(map(str, sy))))
        d1[label] = dict(sh=sh, sl=sl, rel=rel, freeze=stop, rows=rows)
    print()
    print('  "advances: none" means PC/IR/AB/R-W did not change in any half cycle of the stall.')
    print('  "bus cycles while frozen" = the half cycles in which perfect6502 performed the memory')
    print('  access: the same (address, R/W) pair is presented once per phi2, i.e. once per cycle.')
    return d1


def table3(d1):
    print()
    print('=' * 120)
    print('TABLE 3 -- after rdy=1: how long until the bus moves again and until the next fetch')
    print('  sync=1 is the SYNC line (node 539) = T1 of an instruction;')
    print('  "opcode read" = a half cycle with mem=1 and sync=1 = the opcode byte on the bus')
    print()
    print('%-15s %8s %6s %10s %12s %14s %12s' % (
        'scenario', 'release@', 'phase', 'AB@release', 'next sync=1',
        'next opcode read', 'AB moves at'))
    for label, prefix, sh, sl in SCEN:
        if sh is None:
            continue
        rows = d1[label]['rows']
        rel = sh + sl
        after = [r for r in rows if rel <= r['half']]
        s = [r for r in after if r['sync'] == 1]
        o = [r for r in after if r['sync'] == 1 and r['mem'] == 1]
        mv = [r for r in after if r['ab'] != rows[rel - 1]['ab']]
        fmt = lambda r: '%d (+%d)' % (r['half'], r['half'] - rel)
        print('%-15s %8d %6s %10s %12s %14s %12s' % (
            label, rel, phase(rows[rel]), rows[rel - 1]['ab'],
            fmt(s[0]) if s else '-', fmt(o[0]) if o else '-',
            fmt(mv[0]) if mv else '-'))
    print()
    print('  for s4/s7/s8 the CPU is frozen inside an opcode fetch, so SYNC is already high')
    print('  while it is stalled and the "next sync=1" row is that frozen cycle itself.')


# ---------------------------------------------------------------------- table 2
def table2(d1):
    print()
    print('=' * 120)
    print('TABLE 2 -- the 410 latch bits of gen/latch_slot.csv, and all 1725 nodes, around the stall')
    print('  A: phase-aligned, last half before rdy=0 vs last half of the stall')
    print('  B: phase-aligned, first half of the freeze (control state stopped) vs last stall half')
    print()
    recs = {label: records(prefix) for label, prefix, sh, sl in SCEN if sh is not None}

    # baseline flip rate per latch: separates clock-phase-driven nodes from storage
    bl = latch_lines('trace_rdy_base')
    rate = [0] * len(LATCH)
    for h in range(1, len(bl)):
        for i in range(len(LATCH)):
            if bl[h][i] != bl[h - 1][i]:
                rate[i] += 1
    rate = [r / (len(bl) - 1) for r in rate]

    print('%-15s %-11s %-10s %-9s %s' % (
        'scenario', 'A halves', 'A bits/410', 'B bits/410', 'B: the 410-latch nodes that moved'))
    moved = {}
    for label, prefix, sh, sl in SCEN:
        if sh is None:
            continue
        rel = sh + sl
        L = latch_lines(prefix)
        a_lo, a_hi = sh - 1, rel - 1
        da = sum(1 for i in range(len(LATCH)) if L[a_lo][i] != L[a_hi][i])
        f = d1[label]['freeze']
        fb = f if f % 2 == 0 else f + 1
        b_hi = rel - 1 if (rel - 1) % 2 == 0 else rel - 2
        db_ = [i for i in range(len(LATCH)) if L[fb][i] != L[b_hi][i]]
        for i in db_:
            moved.setdefault(i, set()).add(label)
        nm = ', '.join(NAME.get(LATCH[i], '?') for i in db_)
        print('%-15s %-11s %-10d %-9d %s' % (
            label, '%d vs %d' % (a_lo, a_hi), da, len(db_), nm if db_ else '(none)'))
    print()
    print('  every latch that moved in a comparison B also moves in the unstalled baseline')
    print('  (flip rate = fraction of half cycles in which the node changes there):')
    for i in sorted(moved, key=lambda i: -rate[i]):
        print('     %-24s node %4d   baseline flip rate %.2f' % (
            NAME.get(LATCH[i], '?'), LATCH[i], rate[i]))
    print()
    print('  same comparison over ALL 1725 nodes of the record (not just the 410 latches):')
    print('  nodes that change while the CPU is frozen, and whether any of them is control state')
    ctrl = set(PCL) | set(PCH) | set(NOTIR) | set(AB) | set(S) | set(P)
    for k, v in NAME.items():
        if v.startswith(('adl', 'adh')):
            ctrl.add(k)
    for label, prefix, sh, sl in SCEN:
        if sh is None:
            continue
        rel = sh + sl
        f = d1[label]['freeze']
        fa = f if f % 2 == 0 else f + 1
        hi = rel - 1 if (rel - 1) % 2 == 0 else rel - 2
        ra, rb = recs[label][fa + 1], recs[label][hi + 1]
        ch = [i for i in range(1725) if bit(ra, i) != bit(rb, i)]
        bad = [i for i in ch if i in ctrl]
        print('     %-15s halves %2d vs %2d: %2d of 1725 nodes change; control-state nodes '
              'among them: %s' % (label, fa, hi, len(ch),
                                  ', '.join(NAME.get(i, '?') for i in bad) if bad else 'none'))
    print()
    print('  model view (readA/readX/readY/readSP/readP/readPC/readIR equivalents) decoded from the')
    print('  records at the two phase-aligned halves of comparison A:')
    for label, prefix, sh, sl in SCEN:
        if sh is None:
            continue
        rel = sh + sl
        r1, r2 = decode(recs[label][sh]), decode(recs[label][rel])
        diffs = [k for k in ('a', 'x', 'y', 's', 'p', 'pc', 'ir', 'ab', 'rw')
                 if r1[k] != r2[k]]
        print('     %-15s A=%02X X=%02X Y=%02X S=%02X P=%02X PC=%04X IR=%02X AB=%04X rw=%d'
              '  changes: %s' % (
                  label, r1['a'], r1['x'], r1['y'], r1['s'], r1['p'], r1['pc'],
                  r1['ir'], r1['ab'], r1['rw'], ','.join(diffs) if diffs else 'none'))
    print()
    print('  note: a0..a7, x0..x7, y0..y7, p0..p7 are NOT in gen/latch_slot.csv -- in this model')
    print('  they are bus views, not storage latches, so their value follows the repeated read.')


# ---------------------------------------------------------------------- table 4
def table4():
    print()
    print('=' * 120)
    print('TABLE 4 -- did the store land?  32-cycle runs that end while rdy is still low')
    print('  RAM starts $10=$33 $11=$00; loop LDA $10 / STA $11 / INC $10, so the STA writes $33')
    print('  to $11 and the INC turns $10 into $34.  If the write is aborted the byte keeps $00.')
    print()
    print('%-20s %8s %5s %6s %9s %9s  %s' % (
        'run', 'rdy=0@', 'len', 'rel@', 'mem[$10]', 'mem[$11]',
        'write cycles presented while rdy=0'))
    for label, prefix, sh, sl in WRITE_RUNS:
        s = sum_file(prefix)
        rows = io_int(prefix)
        if sh is None:
            w, rel = '-', '-'
        else:
            rel = sh + sl
            win = [r for r in rows if sh <= r['half'] < rel and r['mem'] == 1 and r['rw'] == 0]
            w = '%d x %s<-%s' % (len(win), win[0]['ab'], win[0]['db']) if win else 'none'
        print('%-20s %8s %5s %6s %9s %9s  %s' % (
            label, '-' if sh is None else sh, '-' if sl is None else sl, rel,
            '$' + s['mem_0010'], '$' + s['mem_0011'], w))


# ------------------------------------------------------------------------- pokes
def pokes():
    print()
    print('=' * 120)
    print('TABLE 5 -- is the interrupted read re-executed?  harness pokes $0010 $33->$99')
    print('  the STA $11 write cycle carries A, so its data byte shows which $0010 value the CPU used')
    print()
    print('%-38s %-24s %s' % ('run', 'STA $11 writes (half:data)', 'reads of $0010 (half:data)'))
    for label, prefix in POKE_RUNS:
        rows = io_int(prefix)
        wr = [(r['half'], r['db']) for r in rows
              if r['mem'] == 1 and r['rw'] == 0 and r['ab'] == '0011'][:3]
        rd = [(r['half'], r['db']) for r in rows
              if r['mem'] == 1 and r['rw'] == 1 and r['ab'] == '0010'][:12]
        print('%-38s %-24s %s' % (label,
                                  ' '.join('%d:%s' % x for x in wr),
                                  ' '.join('%d:%s' % x for x in rd)))


# ---------------------------------------------------------------- record format
def records_check():
    print()
    print('=' * 120)
    print('RECORD CHECK -- out/trace_rdy_s2_phi2_read.nodes really is the normal .nodes format')
    recs = records('trace_rdy_s2_phi2_read')
    rows = io_int('trace_rdy_s2_phi2_read')
    bad = []
    for h, r in enumerate(rows):
        d = decode(recs[h + 1])            # record 0 is taken right after reset
        if ('%04X' % d['ab'] != r['ab'] or '%02X' % d['db'] != r['db'] or
                d['rw'] != r['rw'] or d['sync'] != r['sync'] or d['rdy'] != r['rdy']):
            bad.append(h)
    print('  %d records; decoding AB/DB/RW/SYNC/RDY from the bitmap and comparing with the .io'
          % len(recs))
    print('  rows: %d mismatches %s' % (len(bad), ('' if not bad else bad[:8])))
    for h in (20, 21, 30, 31, 32):
        rec = recs[h + 1]
        d = decode(rec)
        print('  half %-3d record %-3d AB=%04X D=%02X R/W=%d SYNC=%d RDY=%d  first 16 bytes %s'
              % (h, h + 1, d['ab'], d['db'], d['rw'], d['sync'], d['rdy'],
                 rec[:16].hex()))


def bus_table(prefix, lo, hi, title):
    print()
    print('-' * 120)
    print(title)
    print('%4s %5s %5s %4s %2s %2s %2s %4s %2s %3s %4s %4s %3s %s' % (
        'half', 'clk0b', 'clk0a', 'AB', 'D', 'RW', 'SY', 'PC', 'IR', 'rdy',
        'clk1', 'clk2', 'mem', 'st'))
    for r in io_int(prefix):
        if lo <= r['half'] <= hi:
            print('%4d %5d %5d %4s %2s %2d %2d %4s %2s %3d %4d %4d %3d %d' % (
                r['half'], r['clkb'], r['clka'], r['ab'], r['db'], r['rw'],
                r['sync'], r['pc'], r['ir'], r['rdy'], r['clk1'], r['clk2'],
                r['mem'], r['stalled']))


def main():
    if not os.path.isdir(OUT):
        sys.exit('no such directory: ' + OUT)
    d1 = table1()
    table2(d1)
    table3(d1)
    table4()
    pokes()
    records_check()
    bus_table('trace_rdy_s1_phi1_read', 18, 34,
              'bus: s1_phi1_read -- rdy=0 at half 20 (phi1, the step that would latch AB=0010)')
    bus_table('trace_rdy_s2_phi2_read', 19, 35,
              'bus: s2_phi2_read -- rdy=0 at half 21 (phi2, the read of $0010 itself)')
    bus_table('trace_rdy_s3_phi1_write', 24, 40,
              'bus: s3_phi1_write -- rdy=0 at half 26 (phi1, the step that would present the STA write)')
    bus_table('trace_rdy_s4_phi2_write', 24, 40,
              'bus: s4_phi2_write -- rdy=0 at half 27 (phi2, the STA write itself)')


if __name__ == '__main__':
    main()
