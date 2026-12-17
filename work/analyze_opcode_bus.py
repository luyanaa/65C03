#!/usr/bin/env python3
"""analyze_opcode_bus.py -- are the NOP-family escape opcodes write-free, and
what do they really put on the bus?

Reads the files produced by work/opcode_bus.c:

  cc -O3 -I../src/perfect6502 -o /tmp/opcode_bus opcode_bus.c \
     ../src/perfect6502/perfect6502.o ../src/perfect6502/netlist_sim.o
  /tmp/opcode_bus out/opcode_bus                  # operand byte $34
  /tmp/opcode_bus out/opcode_bus_zp00 opnd=0x00   # operand byte $00
  /tmp/opcode_bus out/opcode_bus_run  copies=4    # four executions back to back

Per opcode the driver rebuilds memory, runs LDA #$5A / LDX #$AA / LDY #$55 and
then the opcode at $0106 with operand bytes $34,$12, and logs every half cycle
plus a full 64K RAM diff.  This script cuts the log at instruction boundaries
(the SYNC line) and prints one row per bus cycle.

usage: python3 analyze_opcode_bus.py [outdir]

Measured, all 8 candidates, one execution each and a run of 4:

  $04 $44 $64   3 bus cycles: opcode at $0106, operand at $0107 (=$34), then a
                READ of zero page $0034.  Never a write, never a RAM change.
  $80 $82 $89 $C2 $E2
                2 bus cycles: opcode at $0106, operand at $0107.  The operand
                is not used as an address; no $0034 access at all.
  Controls: $A5 (LDA zp) shows the same 3-cycle shape as $04, $85 (STA zp)
  writes ($0034 $99->$5A) and $E6 (INC zp) writes twice, so a write would have
  been seen.  With operand $00 the three zp escapes read $0000 instead of
  $0034, which proves the address comes from the operand byte.
"""
import csv
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, 'out')

CANDIDATES = ['04', '44', '64', '80', '82', '89', 'C2', 'E2']
CONTROLS = ['EA', 'A5', '85', 'A9', 'E6']
LABEL = {'04': 'NOP zp (cand)', '44': 'NOP zp (cand)', '64': 'NOP zp (cand)',
         '80': 'NOP # (cand)', '82': 'NOP # (cand)', '89': 'NOP # (cand)',
         'C2': 'NOP # (cand)', 'E2': 'NOP # (cand)',
         'EA': 'NOP imp (ref)', 'A5': 'LDA zp (ref)', '85': 'STA zp (ref)',
         'A9': 'LDA # (ref)', 'E6': 'INC zp (ref)'}


def load(prefix):
    rows = {}
    with open(os.path.join(OUT, prefix + '.csv')) as f:
        for r in csv.DictReader(f):
            rows.setdefault(r['op'], []).append(r)
    summ = {}
    with open(os.path.join(OUT, prefix + '.sum')) as f:
        for line in f:
            if line.startswith('#') or line.startswith('op,'):
                continue
            p = line.strip().split(',')
            summ[p[0]] = dict(bus=int(p[1]), rd=int(p[2]), wr=int(p[3]),
                              halves=int(p[4]), fetch=int(p[5]),
                              nxt=int(p[6]), diffs=int(p[7]))
    diff = {}
    with open(os.path.join(OUT, prefix + '.memdiff')) as f:
        for r in csv.DictReader(f):
            diff.setdefault(r['op'], []).append((r['addr'], r['old'], r['new']))
    return rows, summ, diff


def cycles(rows, op, fetch, nxt):
    """one entry per bus cycle: the half cycle in which the access happened"""
    out = []
    for r in rows[op]:
        h = int(r['half'])
        if h < fetch or (nxt > 0 and h >= nxt):
            continue
        if r['mem'] != '1':          # only the half cycle that does the access
            continue
        out.append(dict(half=h, ab=r['ab'], db=r['db'],
                        rw='R' if r['rw'] == '1' else 'W', sync=r['sync']))
    return out


def main():
    rows, summ, diff = load('opcode_bus')
    rows0, summ0, diff0 = load('opcode_bus_zp00')

    print('=' * 118)
    print('PER-OPCODE BUS CYCLES -- program: LDA #$5A / LDX #$AA / LDY #$55, then the opcode at')
    print('$0106 with operand bytes $34,$12 at $0107/$0108; $0034=$99, $0012=$77, $0000=$11')
    print('one row per bus cycle = the half cycle in which the memory access happened')
    print()
    for op in CANDIDATES + CONTROLS:
        s = summ[op]
        f, n = s['fetch'], s['nxt']
        cl = cycles(rows, op, f, n)
        head = '$%s  %-14s  %d bus cycles, %d write, RAM bytes changed: %d' % (
            op, LABEL.get(op, '?'), len(cl), sum(1 for c in cl if c['rw'] == 'W'),
            s['diffs'])
        print(head)
        for i, c in enumerate(cl, 1):
            print('    cycle %d  %s %s  data %s%s' % (
                i, c['rw'], c['ab'], c['db'],
                '   <- SYNC (opcode fetch)' if c['sync'] == '1' else ''))
        for a, o1, n1 in diff.get(op, []):
            print('    RAM changed: $%s  $%s -> $%s' % (a, o1, n1))
        print()

    print('=' * 118)
    print('SUMMARY -- write-free check for the eight candidates (and the reference opcodes)')
    print()
    print('%-4s %-14s %6s %6s %8s %7s  %s' % (
        'op', 'kind', 'cycles', 'writes', 'RAM diff', 'reads ZP?', 'addresses read on the bus'))
    for op in CANDIDATES + CONTROLS:
        s = summ[op]
        cl = cycles(rows, op, s['fetch'], s['nxt'])
        addrs = [c['ab'] for c in cl]
        zp = 'yes' if '0034' in addrs else 'no'
        print('%-4s %-14s %6d %6d %8d %7s  %s' % (
            op, LABEL.get(op, '?'), len(cl), s['wr'], s['diffs'], zp,
            ' '.join(addrs)))
    print()
    print('  "reads ZP?" = the bus carried a read of $0034, the zero page address that comes from')
    print('  the operand byte.  $A5 (LDA zp) and $85 (STA zp) are the controls for that shape,')
    print('  $A9 (LDA #) and $EA (NOP imp) are the controls for the 2-cycle immediate shape.')
    print()
    print('=' * 118)
    print('SAME RUN WITH OPERAND BYTE = $00 -- the ZP address follows the operand byte')
    print()
    print('%-4s %6s %8s  %s' % ('op', 'cycles', 'reads ZP?', 'addresses read on the bus'))
    for op in CANDIDATES:
        s = summ0[op]
        cl = cycles(rows0, op, s['fetch'], s['nxt'])
        addrs = [c['ab'] for c in cl]
        print('%-4s %6d %8s  %s' % (
            op, len(cl), 'yes ($0000)' if '0000' in addrs else 'no', ' '.join(addrs)))
    print()
    print('  with operand $00 the three zp escapes read $0000 instead of $0034, so the address')
    print('  really is taken from the operand byte; the five immediate escapes never read it.')
    runs()


def runs():
    rows, summ, diff = load('opcode_bus_run')
    with open(os.path.join(OUT, 'opcode_bus_run.sum')) as f:
        copies = int([l for l in f if l.startswith('#')][0].split('copies=')[1])
    print()
    print('=' * 118)
    print('RUN OF THE SAME OPCODE -- %d copies back to back from $0106, one row per instruction' % copies)
    print()
    print('%-4s %-14s %s' % ('op', 'kind', 'per instruction: addresses on the bus / writes'))
    print('  ($EA is a 1-byte instruction, so a 2-byte layout cannot line it up; it is left out.)')
    for op in CANDIDATES + [c for c in CONTROLS if c != 'EA']:
        fetch = [int(r['half']) for r in rows[op]
                 if r['sync'] == '1' and r['mem'] == '1'
                 and int(r['ab'], 16) >= 0x0106
                 and int(r['ab'], 16) < 0x0106 + 2 * copies]
        if not fetch:
            print('%-4s %-14s no fetch of this opcode in the window' % (op, LABEL.get(op, '?')))
            continue
        sled = [int(r['half']) for r in rows[op]
                if r['sync'] == '1' and r['mem'] == '1'
                and 0x0106 + 2 * copies <= int(r['ab'], 16) < 0x0200]
        parts = []
        total_w = 0
        for i, f in enumerate(fetch):
            hi = fetch[i + 1] if i + 1 < len(fetch) else (sled[0] if sled else 1 << 20)
            cl = cycles(rows, op, f, hi)
            w = sum(1 for c in cl if c['rw'] == 'W')
            total_w += w
            parts.append('%s%s' % (' '.join(c['ab'] for c in cl), ' [%dW]' % w if w else ''))
        print('%-4s %-14s %s   => total writes %d, RAM bytes changed %d' % (
            op, LABEL.get(op, '?'), ' | '.join(parts), total_w, summ[op]['diffs']))


if __name__ == '__main__':
    main()
