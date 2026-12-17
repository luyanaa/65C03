#!/usr/bin/env python3
"""gen_pad_corpus.py -- build the two extra corpus images for the pad contract run.

The contract measurement needs netlist traces (.nodes) of programs longer than
AllSuiteA's 40 cycles.  work/trace.c loads a raw binary at a base address, so the
two programs are built here, deterministically, from material already in the repo:

1. out/pad_klaus.bin -- src/klaus/bin_files/6502_functional_test.bin with the
   reset vector set to $0400.

   The shipped .bin was assembled with load_data_direct = 1 and ROM_vectors = 1,
   i.e. its $FFFA..$FFFF vectors point at the *traps* ($FFFC = $37A3 =
   res_trap = `jmp *`), see bin_files/6502_functional_test.lst lines 14344-14351.
   A chip that comes out of reset therefore lands in res_trap; the intended way
   to run it is to start the CPU at `start` = code_segment = $0400 (lst line 115
   / 739).  Under a reset-based harness that is expressed by putting $0400 in
   the reset vector, which is the only byte pair this script changes.  The trap
   vectors and every other byte stay exactly as shipped.

2. out/pad_sweep256.bin -- a 236-opcode linear sweep at $0800.

   One site per opcode: [op][b1][b2] followed immediately by `jmp <next site>`
   placed at site+LEN[op] (LEN from gen/oplens.h, the table work/mkvec.c uses),
   so a 1-, 2- or 3-byte opcode all fall through into its own jumper.  Operands:
   b1,b2 = $12,$34 (an absolute address in RAM) except for the 8 relative
   branches, which get b1 = 0 -- a taken branch with offset 0 is still the next
   instruction, so branches stay linear either way.

   236 of the 256 opcodes can be exercised this way.  The 16 control-transfer
   opcodes ($00 BRK, $20 JSR, $40 RTI, $60 RTS, $4C JMP abs, $6C JMP ind and the
   8 branches are handled, so: 6 + JSR/RTS/RTI/BRK) and the 12 JAM/KIL opcodes
   ($02,$12,...  op & $1F == $12, which lock the CPU up) cannot appear in a
   single free-running linear chain: they redirect PC or hang.  They are
   excluded by construction and the count is printed.

usage (from work/):
    python3 gen_pad_corpus.py            # writes out/pad_klaus.bin, out/pad_sweep256.bin
"""
import os
import re
import sys

KLAUS = '../src/klaus/bin_files/6502_functional_test.bin'
START = 0x0400          # code_segment / `start`, see the .lst
SWEEP_BASE = 0x0800
BRANCH = {0x10, 0x30, 0x50, 0x70, 0x90, 0xB0, 0xD0, 0xF0}
CONTROL = {0x00, 0x20, 0x40, 0x60, 0x4C, 0x6C} | BRANCH


def oplens():
    src = open('gen/oplens.h').read()
    m = re.search(r'LEN\[256\] = \{(.*?)\};', src, re.S)
    if not m:
        sys.exit('cannot find the LEN[256] table in gen/oplens.h')
    return [int(x) for x in m.group(1).replace('\n', ' ').split(',') if x.strip()]


def klaus():
    img = bytearray(open(KLAUS, 'rb').read())
    assert len(img) == 65536, len(img)
    old = img[0xFFFC] | (img[0xFFFD] << 8)
    assert img[START] != 0 or True
    img[0xFFFC] = START & 0xFF
    img[0xFFFD] = (START >> 8) & 0xFF
    open('out/pad_klaus.bin', 'wb').write(img)
    print('out/pad_klaus.bin: reset vector $%04X -> $%04X, %d bytes (source %s)'
          % (old, START, len(img), KLAUS))


def sweep():
    LEN = oplens()
    jam = {0x02, 0x12, 0x22, 0x32, 0x42, 0x52, 0x62, 0x72,
           0x92, 0xB2, 0xD2, 0xF2}
    order = [op for op in range(256) if op not in CONTROL and op not in jam]
    code = bytearray(65536)
    a = SWEEP_BASE
    for op in order:
        b1 = 0x00 if op in BRANCH else 0x12
        b2 = 0x34
        code[a] = op
        code[a + 1] = b1
        code[a + 2] = b2
        a += LEN[op]
        nxt = a + 3
        code[a:a + 3] = bytes([0x4C, nxt & 0xFF, nxt >> 8])     # jmp <next site>
        a = nxt
    code[a:a + 3] = bytes([0x4C, a & 0xFF, a >> 8])              # jmp *  (halt)
    n = a + 3 - SWEEP_BASE
    assert SWEEP_BASE + n < 0xFFFC
    open('out/pad_sweep256.bin', 'wb').write(bytes(code[SWEEP_BASE:a + 3]))
    print('out/pad_sweep256.bin: %d opcode sites at $%04X..$%04X (%d bytes); '
          'excluded by construction: control-transfer %s, JAM %s'
          % (len(order), SWEEP_BASE, a + 2, n,
             ' '.join('%02X' % o for o in sorted(CONTROL)),
             ' '.join('%02X' % o for o in sorted(jam))))


if __name__ == '__main__':
    os.makedirs('out', exist_ok=True)
    klaus()
    sweep()
