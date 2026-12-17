#!/usr/bin/env python3
"""Build the 256-opcode golden table: documented NMOS 6502 semantics vs.
the netlist's own measurement (gen/measure_256.txt, produced by
perfect6502/measure.c -- the upstream authors' tool, run over all 256 opcodes).

Output: gen/opcode_doc_check.csv  + a printed mismatch report.
"""
import csv, os, sys

# ---------------------------------------------------------------- documented
# (mnemonic, mode, bytes, cycles, R/W kind, flags)  -- standard NMOS matrix,
# illegal opcodes included (oxyron/NoMoreSecrets numbering).
# kind: 'R' read-only, 'W' writes memory, '-' no bus data access
T = {}


def row(base, entries):
    for i, e in enumerate(entries):
        T[base + i] = e


EMPTY = ('NOP', 'imp', 1, 2, '-')

row(0x00, [
    ('BRK', 'imp', 1, 7, 'W'), ('ORA', 'izx', 2, 6, 'R'),
    ('JAM', 'imp', 1, 2, '-'), ('SLO', 'izx', 2, 8, 'W'),
    ('NOP', 'zp', 2, 3, 'R'), ('ORA', 'zp', 2, 3, 'R'),
    ('ASL', 'zp', 2, 5, 'W'), ('SLO', 'zp', 2, 5, 'W'),
    ('PHP', 'imp', 1, 3, 'W'), ('ORA', 'imm', 2, 2, '-'),
    ('ASL', 'acc', 1, 2, '-'), ('ANC', 'imm', 2, 2, '-'),
    ('NOP', 'abs', 3, 4, 'R'), ('ORA', 'abs', 3, 4, 'R'),
    ('ASL', 'abs', 3, 6, 'W'), ('SLO', 'abs', 3, 6, 'W'),
])
row(0x10, [
    ('BPL', 'rel', 2, 2, '-'), ('ORA', 'izy', 2, 5, 'R'),
    ('JAM', 'imp', 1, 2, '-'), ('SLO', 'izy', 2, 8, 'W'),
    ('NOP', 'zpx', 2, 4, 'R'), ('ORA', 'zpx', 2, 4, 'R'),
    ('ASL', 'zpx', 2, 6, 'W'), ('SLO', 'zpx', 2, 6, 'W'),
    ('CLC', 'imp', 1, 2, '-'), ('ORA', 'absy', 3, 4, 'R'),
    ('NOP', 'imp', 1, 2, '-'), ('SLO', 'absy', 3, 7, 'W'),
    ('NOP', 'absx', 3, 4, 'R'), ('ORA', 'absx', 3, 4, 'R'),
    ('ASL', 'absx', 3, 7, 'W'), ('SLO', 'absx', 3, 7, 'W'),
])
row(0x20, [
    ('JSR', 'abs', 3, 6, 'W'), ('AND', 'izx', 2, 6, 'R'),
    ('JAM', 'imp', 1, 2, '-'), ('RLA', 'izx', 2, 8, 'W'),
    ('BIT', 'zp', 2, 3, 'R'), ('AND', 'zp', 2, 3, 'R'),
    ('ROL', 'zp', 2, 5, 'W'), ('RLA', 'zp', 2, 5, 'W'),
    ('PLP', 'imp', 1, 4, 'R'), ('AND', 'imm', 2, 2, '-'),
    ('ROL', 'acc', 1, 2, '-'), ('ANC', 'imm', 2, 2, '-'),
    ('BIT', 'abs', 3, 4, 'R'), ('AND', 'abs', 3, 4, 'R'),
    ('ROL', 'abs', 3, 6, 'W'), ('RLA', 'abs', 3, 6, 'W'),
])
row(0x30, [
    ('BMI', 'rel', 2, 2, '-'), ('AND', 'izy', 2, 5, 'R'),
    ('JAM', 'imp', 1, 2, '-'), ('RLA', 'izy', 2, 8, 'W'),
    ('NOP', 'zpx', 2, 4, 'R'), ('AND', 'zpx', 2, 4, 'R'),
    ('ROL', 'zpx', 2, 6, 'W'), ('RLA', 'zpx', 2, 6, 'W'),
    ('SEC', 'imp', 1, 2, '-'), ('AND', 'absy', 3, 4, 'R'),
    ('NOP', 'imp', 1, 2, '-'), ('RLA', 'absy', 3, 7, 'W'),
    ('NOP', 'absx', 3, 4, 'R'), ('AND', 'absx', 3, 4, 'R'),
    ('ROL', 'absx', 3, 7, 'W'), ('RLA', 'absx', 3, 7, 'W'),
])
row(0x40, [
    ('RTI', 'imp', 1, 6, 'R'), ('EOR', 'izx', 2, 6, 'R'),
    ('JAM', 'imp', 1, 2, '-'), ('SRE', 'izx', 2, 8, 'W'),
    ('NOP', 'zp', 2, 3, 'R'), ('EOR', 'zp', 2, 3, 'R'),
    ('LSR', 'zp', 2, 5, 'W'), ('SRE', 'zp', 2, 5, 'W'),
    ('PHA', 'imp', 1, 3, 'W'), ('EOR', 'imm', 2, 2, '-'),
    ('LSR', 'acc', 1, 2, '-'), ('ALR', 'imm', 2, 2, '-'),
    ('JMP', 'abs', 3, 3, '-'), ('EOR', 'abs', 3, 4, 'R'),
    ('LSR', 'abs', 3, 6, 'W'), ('SRE', 'abs', 3, 6, 'W'),
])
row(0x50, [
    ('BVC', 'rel', 2, 2, '-'), ('EOR', 'izy', 2, 5, 'R'),
    ('JAM', 'imp', 1, 2, '-'), ('SRE', 'izy', 2, 8, 'W'),
    ('NOP', 'zpx', 2, 4, 'R'), ('EOR', 'zpx', 2, 4, 'R'),
    ('LSR', 'zpx', 2, 6, 'W'), ('SRE', 'zpx', 2, 6, 'W'),
    ('CLI', 'imp', 1, 2, '-'), ('EOR', 'absy', 3, 4, 'R'),
    ('NOP', 'imp', 1, 2, '-'), ('SRE', 'absy', 3, 7, 'W'),
    ('NOP', 'absx', 3, 4, 'R'), ('EOR', 'absx', 3, 4, 'R'),
    ('LSR', 'absx', 3, 7, 'W'), ('SRE', 'absx', 3, 7, 'W'),
])
row(0x60, [
    ('RTS', 'imp', 1, 6, 'R'), ('ADC', 'izx', 2, 6, 'R'),
    ('JAM', 'imp', 1, 2, '-'), ('RRA', 'izx', 2, 8, 'W'),
    ('NOP', 'zp', 2, 3, 'R'), ('ADC', 'zp', 2, 3, 'R'),
    ('ROR', 'zp', 2, 5, 'W'), ('RRA', 'zp', 2, 5, 'W'),
    ('PLA', 'imp', 1, 4, 'R'), ('ADC', 'imm', 2, 2, '-'),
    ('ROR', 'acc', 1, 2, '-'), ('ARR', 'imm', 2, 2, '-'),
    ('JMP', 'ind', 3, 5, '-'), ('ADC', 'abs', 3, 4, 'R'),
    ('ROR', 'abs', 3, 6, 'W'), ('RRA', 'abs', 3, 6, 'W'),
])
row(0x70, [
    ('BVS', 'rel', 2, 2, '-'), ('ADC', 'izy', 2, 5, 'R'),
    ('JAM', 'imp', 1, 2, '-'), ('RRA', 'izy', 2, 8, 'W'),
    ('NOP', 'zpx', 2, 4, 'R'), ('ADC', 'zpx', 2, 4, 'R'),
    ('ROR', 'zpx', 2, 6, 'W'), ('RRA', 'zpx', 2, 6, 'W'),
    ('SEI', 'imp', 1, 2, '-'), ('ADC', 'absy', 3, 4, 'R'),
    ('NOP', 'imp', 1, 2, '-'), ('RRA', 'absy', 3, 7, 'W'),
    ('NOP', 'absx', 3, 4, 'R'), ('ADC', 'absx', 3, 4, 'R'),
    ('ROR', 'absx', 3, 7, 'W'), ('RRA', 'absx', 3, 7, 'W'),
])
row(0x80, [
    ('NOP', 'imm', 2, 2, '-'), ('STA', 'izx', 2, 6, 'W'),
    ('NOP', 'imm', 2, 2, '-'), ('SAX', 'izx', 2, 6, 'W'),
    ('STY', 'zp', 2, 3, 'W'), ('STA', 'zp', 2, 3, 'W'),
    ('STX', 'zp', 2, 3, 'W'), ('SAX', 'zp', 2, 3, 'W'),
    ('DEY', 'imp', 1, 2, '-'), ('NOP', 'imm', 2, 2, '-'),
    ('TXA', 'imp', 1, 2, '-'), ('ANE', 'imm', 2, 2, '-'),
    ('STY', 'abs', 3, 4, 'W'), ('STA', 'abs', 3, 4, 'W'),
    ('STX', 'abs', 3, 4, 'W'), ('SAX', 'abs', 3, 4, 'W'),
])
row(0x90, [
    ('BCC', 'rel', 2, 2, '-'), ('STA', 'izy', 2, 6, 'W'),
    ('JAM', 'imp', 1, 2, '-'), ('SHA', 'izy', 2, 6, 'W'),
    ('STY', 'zpx', 2, 4, 'W'), ('STA', 'zpx', 2, 4, 'W'),
    ('STX', 'zpy', 2, 4, 'W'), ('SAX', 'zpy', 2, 4, 'W'),
    ('TYA', 'imp', 1, 2, '-'), ('STA', 'absy', 3, 5, 'W'),
    ('TXS', 'imp', 1, 2, '-'), ('TAS', 'absy', 3, 5, 'W'),
    ('SHY', 'absx', 3, 5, 'W'), ('STA', 'absx', 3, 5, 'W'),
    ('SHX', 'absy', 3, 5, 'W'), ('SHA', 'absy', 3, 5, 'W'),
])
row(0xA0, [
    ('LDY', 'imm', 2, 2, '-'), ('LDA', 'izx', 2, 6, 'R'),
    ('LDX', 'imm', 2, 2, '-'), ('LAX', 'izx', 2, 6, 'R'),
    ('LDY', 'zp', 2, 3, 'R'), ('LDA', 'zp', 2, 3, 'R'),
    ('LDX', 'zp', 2, 3, 'R'), ('LAX', 'zp', 2, 3, 'R'),
    ('TAY', 'imp', 1, 2, '-'), ('LDA', 'imm', 2, 2, '-'),
    ('TAX', 'imp', 1, 2, '-'), ('LAX', 'imm', 2, 2, '-'),
    ('LDY', 'abs', 3, 4, 'R'), ('LDA', 'abs', 3, 4, 'R'),
    ('LDX', 'abs', 3, 4, 'R'), ('LAX', 'abs', 3, 4, 'R'),
])
row(0xB0, [
    ('BCS', 'rel', 2, 2, '-'), ('LDA', 'izy', 2, 5, 'R'),
    ('JAM', 'imp', 1, 2, '-'), ('LAX', 'izy', 2, 5, 'R'),
    ('LDY', 'zpx', 2, 4, 'R'), ('LDA', 'zpx', 2, 4, 'R'),
    ('LDX', 'zpy', 2, 4, 'R'), ('LAX', 'zpy', 2, 4, 'R'),
    ('CLV', 'imp', 1, 2, '-'), ('LDA', 'absy', 3, 4, 'R'),
    ('TSX', 'imp', 1, 2, '-'), ('LAS', 'absy', 3, 4, 'R'),
    ('LDY', 'absx', 3, 4, 'R'), ('LDA', 'absx', 3, 4, 'R'),
    ('LDX', 'absy', 3, 4, 'R'), ('LAX', 'absy', 3, 4, 'R'),
])
row(0xC0, [
    ('CPY', 'imm', 2, 2, '-'), ('CMP', 'izx', 2, 6, 'R'),
    ('NOP', 'imm', 2, 2, '-'), ('DCP', 'izx', 2, 8, 'W'),
    ('CPY', 'zp', 2, 3, 'R'), ('CMP', 'zp', 2, 3, 'R'),
    ('DEC', 'zp', 2, 5, 'W'), ('DCP', 'zp', 2, 5, 'W'),
    ('INY', 'imp', 1, 2, '-'), ('CMP', 'imm', 2, 2, '-'),
    ('DEX', 'imp', 1, 2, '-'), ('SBX', 'imm', 2, 2, '-'),
    ('CPY', 'abs', 3, 4, 'R'), ('CMP', 'abs', 3, 4, 'R'),
    ('DEC', 'abs', 3, 6, 'W'), ('DCP', 'abs', 3, 6, 'W'),
])
row(0xD0, [
    ('BNE', 'rel', 2, 2, '-'), ('CMP', 'izy', 2, 5, 'R'),
    ('JAM', 'imp', 1, 2, '-'), ('DCP', 'izy', 2, 8, 'W'),
    ('NOP', 'zpx', 2, 4, 'R'), ('CMP', 'zpx', 2, 4, 'R'),
    ('DEC', 'zpx', 2, 6, 'W'), ('DCP', 'zpx', 2, 6, 'W'),
    ('CLD', 'imp', 1, 2, '-'), ('CMP', 'absy', 3, 4, 'R'),
    ('NOP', 'imp', 1, 2, '-'), ('DCP', 'absy', 3, 7, 'W'),
    ('NOP', 'absx', 3, 4, 'R'), ('CMP', 'absx', 3, 4, 'R'),
    ('DEC', 'absx', 3, 7, 'W'), ('DCP', 'absx', 3, 7, 'W'),
])
row(0xE0, [
    ('CPX', 'imm', 2, 2, '-'), ('SBC', 'izx', 2, 6, 'R'),
    ('NOP', 'imm', 2, 2, '-'), ('ISC', 'izx', 2, 8, 'W'),
    ('CPX', 'zp', 2, 3, 'R'), ('SBC', 'zp', 2, 3, 'R'),
    ('INC', 'zp', 2, 5, 'W'), ('ISC', 'zp', 2, 5, 'W'),
    ('INX', 'imp', 1, 2, '-'), ('SBC', 'imm', 2, 2, '-'),
    ('NOP', 'imp', 1, 2, '-'), ('SBC', 'imm', 2, 2, '-'),
    ('CPX', 'abs', 3, 4, 'R'), ('SBC', 'abs', 3, 4, 'R'),
    ('INC', 'abs', 3, 6, 'W'), ('ISC', 'abs', 3, 6, 'W'),
])
row(0xF0, [
    ('BEQ', 'rel', 2, 2, '-'), ('SBC', 'izy', 2, 5, 'R'),
    ('JAM', 'imp', 1, 2, '-'), ('ISC', 'izy', 2, 8, 'W'),
    ('NOP', 'zpx', 2, 4, 'R'), ('SBC', 'zpx', 2, 4, 'R'),
    ('INC', 'zpx', 2, 6, 'W'), ('ISC', 'zpx', 2, 6, 'W'),
    ('SED', 'imp', 1, 2, '-'), ('SBC', 'absy', 3, 4, 'R'),
    ('NOP', 'imp', 1, 2, '-'), ('ISC', 'absy', 3, 7, 'W'),
    ('NOP', 'absx', 3, 4, 'R'), ('SBC', 'absx', 3, 4, 'R'),
    ('INC', 'absx', 3, 7, 'W'), ('ISC', 'absx', 3, 7, 'W'),
])

# MODE column of measure output uses lowercase mode names
MODE_ALIAS = {'imp': '__', 'acc': '__', 'imm': '__', 'rel': '__'}
RMW = {'ASL', 'ROL', 'LSR', 'ROR', 'DEC', 'INC', 'SLO', 'RLA', 'SRE', 'RRA', 'DCP', 'ISC'}
STORE = {'STA', 'STX', 'STY', 'SAX', 'SHA', 'SHX', 'SHY', 'TAS'}
PUSH = {'PHA', 'PHP'}
CTL = {'BRK', 'RTS', 'RTI', 'JSR', 'JMP', 'TAS'}
UNSTABLE = {'8B': 'ANE/XAA: A = (A|const)&X, const 逐片变化',
            '93': 'SHA (zp),Y: 高字节 = A&X&(H+1)',
            '9F': 'SHA abs,Y: 同上',
            '9B': 'TAS abs,Y: S = A&X, 地址高字节同 SHA',
            '9C': 'SHY abs,X: 高字节 = Y&(H+1)',
            '9E': 'SHX abs,Y: 高字节 = X&(H+1)',
            'AB': 'LXA/ATX: A = X = (A|const)&imm, const 逐片变化',
            'BB': 'LAS abs,Y: A=X=S = mem&S',
            '6B': 'ARR: 十进制模式 +V 由 (A&imm)+(A|imm) 的 bit6/bit7 决定'}


def parse_measure(path):
    out = {}
    for line in open(path, encoding='utf-8', errors='replace'):
        line = line.rstrip('\n')
        if not line.startswith('$'):
            continue
        op = int(line[1:3], 16)
        if 'CRASH' in line:
            out[op] = dict(crash=1)
            continue
        body = line[4:]                       # after "$XX: "
        left, right = body.split('=>')
        lf = left.split()
        b = lf[lf.index('bytes:') + 1]
        c = lf[lf.index('cycles:') + 1]
        ins = lf[-1]                          # e.g. A____
        rf = right.split()
        outs = rf[0]                          # e.g. ____P
        rw = rf[1] if len(rf) > 1 else '__'
        mode = rf[2] if len(rf) > 2 else '__'
        out[op] = dict(crash=0, bytes=b, cycles=c, ins=ins, outs=outs,
                       rw=rw, mode=mode)
    return out


def main():
    m = parse_measure('gen/measure_256.txt')
    rows = []
    mism = []
    for op in range(256):
        mn, mode, blen, cyc, kind = T[op]
        got = m.get(op, {})
        gl = got.get('bytes', '?')
        gc = got.get('cycles', '?')
        grw = got.get('rw', '?')
        gmode = got.get('mode', '?')
        exp_mode = MODE_ALIAS.get(mode, mode)
        if mn in RMW and mode != 'acc':
            exp_rw = 'RW'
        elif mn in STORE:
            exp_rw = 'RW'          # the store cycle is preceded by a dummy read
        elif mn in PUSH:
            exp_rw = '__'          # stack cycles are not "data accesses"
        elif mode in ('imp', 'acc', 'imm', 'rel'):
            exp_rw = '__'
        elif mn in ('PLA', 'PLP', 'RTI', 'RTS', 'JSR', 'JMP', 'BRK'):
            exp_rw = '__'
        else:
            exp_rw = 'R_'
        cyc_cmp = (mode != 'rel' and mn not in ('BRK', 'RTI', 'RTS', 'JSR',
                                               'JMP', 'TAS'))
        # BRK: measure's length is off by one (it subtracts the +2 push);
        # JAM: netlist "CRASH" is the documented hang.
        ok = True
        if mn == 'BRK':
            ok = grw == exp_rw
        elif got.get('crash'):
            ok = (mn == 'JAM')
        else:
            lenok = (gl == 'X') or (int(gl) == blen)
            ok = (lenok and (int(gc) == cyc or not cyc_cmp)
                  and gmode == exp_mode)
        if not ok:
            mism.append((op, mn, mode, blen, cyc, exp_rw, exp_mode,
                         gl, gc, grw, gmode, 'JAM/CRASH' if got.get('crash') else ''))
        note = UNSTABLE.get('%02X' % op, '')
        rows.append(dict(op='%02X' % op, mnem=mn, mode=mode,
                         doc_bytes=blen, doc_cycles=cyc, doc_rw=exp_rw,
                         nl_bytes=gl, nl_cycles=gc, nl_rw=grw, nl_mode=gmode,
                         nl_ins=got.get('ins', ''), nl_outs=got.get('outs', ''),
                         crash=got.get('crash', 0), match='OK' if ok else 'MISMATCH',
                         unstable=note))
    os.makedirs('gen', exist_ok=True)
    with open('gen/opcode_doc_check.csv', 'w', newline='') as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
        w.writeheader()
        w.writerows(rows)
    print('opcodes           : 256')
    print('match             : %d' % sum(1 for r in rows if r['match'] == 'OK'))
    print('mismatch          : %d' % len(mism))
    print('netlist CRASH     : %s' % ' '.join(r['op'] for r in rows if r['crash']))
    print()
    print('%-3s %-4s %-4s %-3s %-3s %-3s | %-3s %-3s %-3s %-4s %s' % (
        'op', 'mnem', 'mode', 'len', 'cyc', 'rw', 'nlen', 'ncyc', 'nrw', 'nmode', 'note'))
    for (op, mn, mode, blen, cyc, erw, emode, gl, gc, grw, gmode, jam) in mism:
        print('%02X  %-4s %-4s %-3d %-3d %-3s | %-4s %-4s %-3s %-5s %s' % (
            op, mn, mode, blen, cyc, erw, gl, gc, grw, gmode, jam))


if __name__ == '__main__':
    main()
