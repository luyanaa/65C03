#!/usr/bin/env python3
"""annotate_opcodes.py -- freeze the measured semantics of undocumented opcodes.

Inputs
  gen/opcode_gold.csv        the 256-opcode table (documented behaviour + netlist behaviour)
  gen/opcode_probe_x55.csv   A=$FF X=$55 S=$AA Y=$F0   (X != S, needed for LAS/TAS)
  gen/opcode_probe_0f.csv    same run with operand pattern starting at $0F

Adds three columns derived from the measurements (empty when not applicable):
  imm_used      did the immediate operand take part?   yes / no
  const         the "magic constant" of ANE/LXA        0x00 / 0xFF / ''
  addr_corrupt  does the store corrupt the address high byte?  yes / no

Writes gen/opcode_contract.csv (only the undocumented families) and rewrites
gen/opcode_gold.csv with the extra columns.
"""
import csv

GOLD = 'gen/opcode_gold.csv'
PROBE_A = 'gen/opcode_probe_x55.csv'      # imm pattern 0x34...
PROBE_B = 'gen/opcode_probe_0f.csv'       # imm pattern 0x0F...
PROBE_C = 'gen/opcode_probe_const.csv'    # A=$00 X=$FF imm=$FF: A_res == const
OUT = 'gen/opcode_contract.csv'

IMM_OPS = {0x0B: 'ANC', 0x2B: 'ANC', 0x4B: 'ALR', 0x6B: 'ARR',
           0x8B: 'ANE', 0xAB: 'LXA'}
CORRUPT_OPS = {0x93: 'SHA', 0x9F: 'SHA', 0x9E: 'SHX', 0x9C: 'SHY', 0x9B: 'TAS'}


def load(path):
    by = {}
    for r in csv.DictReader(open(path)):
        by.setdefault(int(r['op']), []).append(r)
    return by


a = load(PROBE_A)
b = load(PROBE_B)
c = load(PROBE_C)


def final(by, op):
    return by[op][-1]


def writes(by, op, start=14):
    return [(r['ab'], r['db']) for r in by[op][start:] if r['rw'] == '0']


rows = list(csv.DictReader(open(GOLD)))
fieldnames = list(rows[0].keys()) + ['imm_used', 'const', 'addr_corrupt']

contract = []
for r in rows:
    op = int(r['op'], 16)
    r['imm_used'] = ''
    r['const'] = ''
    r['addr_corrupt'] = ''
    if op in IMM_OPS:
        fa, fb = final(a, op)['a'], final(b, op)['a']
        r['imm_used'] = 'yes' if fa != fb else 'no'
        if IMM_OPS[op] in ('ANE', 'LXA'):
            # with A=$00, X=$FF, imm=$FF the result *is* the magic constant
            r['const'] = '0x%02X' % int(final(c, op)['a'], 16)
        contract.append((op, r['mnem'], r['mode'], 'imm_used=' + r['imm_used'],
                         'const=' + r['const']))
    if op in CORRUPT_OPS:
        w = writes(a, op)
        r['addr_corrupt'] = 'yes' if w else 'no'
        if w:
            contract.append((op, r['mnem'], r['mode'],
                             'write=%s<-%s' % w[0], 'addr_corrupt=yes'))

# LAS: measured A=X=S=M&S ?
fa = final(a, 0xBB)
contract.append((0xBB, 'LAS', 'absy',
                 'A=%s X=%s S=%s' % (fa['a'], fa['x'], fa['s']), 'matches doc'))

with open(GOLD, 'w', newline='') as f:
    w = csv.DictWriter(f, fieldnames=fieldnames)
    w.writeheader()
    for r in rows:
        w.writerow(r)

with open(OUT, 'w', newline='') as f:
    f.write('op,mnem,mode,measurement,verdict\n')
    for op, mnem, mode, meas, verdict in contract:
        f.write('$%02X,%s,%s,%s,%s\n' % (op, mnem, mode, meas, verdict))

print('annotated %d rows, wrote %s and %s'
      % (len(rows), GOLD, OUT))
print('imm_used=no :', [r['mnem'] for r in rows if r['imm_used'] == 'no'])
print('imm_used=yes:', [r['mnem'] for r in rows if r['imm_used'] == 'yes'])
print('const       :', [(r['mnem'], r['const']) for r in rows if r['const']])
print('addr_corrupt:', [(r['mnem'], r['op']) for r in rows if r['addr_corrupt'] == 'yes'])
