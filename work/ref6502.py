#!/usr/bin/env python3
"""A binary-mode NMOS 6502 reference interpreter (documented + illegal opcodes),
used to check the netlist opcode-by-opcode.

The memory image, the preamble and the stopping rule are byte-identical to
work/probe.c, so the two runs can be compared field by field.
"""
import sys

# (mnemonic, mode) per opcode, from the documented NMOS matrix
from sweep_gold import T

def _lens():
    out = []
    for op in range(256):
        mn, mode, b, c, k = T[op]
        if mn == 'BRK':
            b = 1
        out.append(b)
    for op, L in [(0x20, 3), (0x40, 1), (0x4C, 3), (0x60, 1), (0x6C, 3)]:
        out[op] = L
    return out


LEN = _lens()

JAM = {0x02, 0x12, 0x22, 0x32, 0x42, 0x52, 0x62, 0x72, 0x92, 0xB2, 0xD2, 0xF2}
MAXCYC = 200


def build_memory(op, pinit, seed):
    mem = bytearray([0xEA]) * 65536
    for i in range(0x100):
        mem[i] = (i * 7 + 13 + seed * 41) & 0xFF
    for i in range(0x2000, 0x2100):
        mem[i] = (i * 7 + 13 + seed * 41) & 0xFF
    mem[0xFFFC] = 0x00
    mem[0xFFFD] = 0x04
    mem[0xFFFE] = 0x00
    mem[0xFFFF] = 0xFC
    mem[0x0000] = 0x00
    prog = [0xA2, 0x7F, 0x9A, 0xA9, pinit, 0x48, 0xA9, 0x55, 0x28,
            0xA0, 0x27, 0x4C, 0x00, 0x08]
    mem[0x0400:0x0400 + len(prog)] = bytes(prog)
    mem[0x0800] = op
    for i in range(1, 8):
        mem[0x0800 + i] = 0x00
    imm1 = (op * 7 + 3) & 0xFF
    imm2 = (op * 11 + 0x20) & 0xFF
    if (op & 0x1F) == 0x10:
        imm1 = 0
    L = LEN[op]
    if L >= 2:
        mem[0x0801] = imm1
    if L >= 3:
        mem[0x0802] = imm2
    mem[0x0800 + L] = 0x00
    for i in range(L + 1, 8):
        mem[0x0800 + i] = 0x00
    mem[0xFC00] = 0xEA
    return mem


class CPU:
    def __init__(self, mem):
        self.m = mem
        self.pc = 0x0400
        self.a = self.x = self.y = 0x00
        self.s = 0xFD
        self.p = 0x24          # I set; A/X/Y/S are all written by the preamble
        self.cycles = 0
        self.hang = False

    # ---------------------------------------------------------------- helpers
    def rd(self, a):
        return self.m[a & 0xFFFF]

    def wr(self, a, v):
        self.m[a & 0xFFFF] = v & 0xFF

    def fetch(self):
        v = self.rd(self.pc)
        self.pc = (self.pc + 1) & 0xFFFF
        return v

    def rd16(self):
        lo = self.fetch()
        hi = self.fetch()
        return lo | (hi << 8)

    # flags
    @property
    def C(self):
        return 1 if self.p & 0x01 else 0

    @C.setter
    def C(self, v):
        self.p = (self.p & ~0x01) | (1 if v else 0)

    @property
    def Z(self):
        return 1 if self.p & 0x02 else 0

    @Z.setter
    def Z(self, v):
        self.p = (self.p & ~0x02) | (2 if v else 0)

    @property
    def I(self):
        return 1 if self.p & 0x04 else 0

    @I.setter
    def I(self, v):
        self.p = (self.p & ~0x04) | (4 if v else 0)

    @property
    def D(self):
        return 1 if self.p & 0x08 else 0

    @D.setter
    def D(self, v):
        self.p = (self.p & ~0x08) | (8 if v else 0)

    @property
    def V(self):
        return 1 if self.p & 0x40 else 0

    @V.setter
    def V(self, v):
        self.p = (self.p & ~0x40) | (0x40 if v else 0)

    @property
    def N(self):
        return 1 if self.p & 0x80 else 0

    @N.setter
    def N(self, v):
        self.p = (self.p & ~0x80) | (0x80 if v else 0)

    def setzn(self, v):
        self.Z = (v & 0xFF) == 0
        self.N = (v & 0x80) != 0
        return v & 0xFF

    # stack
    def push(self, v):
        self.wr(0x0100 + self.s, v)
        self.s = (self.s - 1) & 0xFF

    def pull(self):
        self.s = (self.s + 1) & 0xFF
        return self.rd(0x0100 + self.s)

    # arithmetic
    def adc(self, v):
        if self.D:
            raise RuntimeError('decimal mode not modelled')
        a = self.a
        t = a + v + self.C
        r = t & 0xFF
        self.V = ((~(a ^ v) & (a ^ r)) & 0x80) != 0
        self.C = t > 0xFF
        self.a = self.setzn(r)

    def sbc(self, v):
        self.adc(v ^ 0xFF)

    def cmp(self, reg, v):
        t = reg - v
        self.C = reg >= v
        self.setzn(t)

    # addressing -----------------------------------------------------------
    def ea(self, mode, extra=0):
        """returns (address, page_crossed)"""
        if mode == 'imm':
            return self.pc, 0
        if mode == 'zp':
            return self.fetch(), 0
        if mode == 'zpx':
            return (self.fetch() + self.x) & 0xFF, 0
        if mode == 'zpy':
            return (self.fetch() + self.y) & 0xFF, 0
        if mode == 'abs':
            return self.rd16(), 0
        if mode == 'absx':
            b = self.rd16()
            return (b + self.x) & 0xFFFF, 1 if (b & 0xFF00) != ((b + self.x) & 0xFF00) else 0
        if mode == 'absy':
            b = self.rd16()
            return (b + self.y) & 0xFFFF, 1 if (b & 0xFF00) != ((b + self.y) & 0xFF00) else 0
        if mode == 'izx':
            p = (self.fetch() + self.x) & 0xFF
            return self.rd(p) | (self.rd((p + 1) & 0xFF) << 8), 0
        if mode == 'izy':
            p = self.fetch()
            b = self.rd(p) | (self.rd((p + 1) & 0xFF) << 8)
            return (b + self.y) & 0xFFFF, 1 if (b & 0xFF00) != ((b + self.y) & 0xFF00) else 0
        if mode == 'rel':
            o = self.fetch()
            return (o ^ 0x80) - 0x80, 0
        if mode == 'ind':
            p = self.rd16()
            return self.rd(p) | (self.rd((p & 0xFF00) | ((p + 1) & 0xFF)) << 8), 0
        raise RuntimeError(mode)

    # one instruction ------------------------------------------------------
    def step(self):
        if self.pc == 0xFC00:
            return
        op_pc = self.pc
        op = self.fetch()
        self.cycles += 1
        if op in JAM:
            self.hang = True
            self.pc = (op_pc + 2) & 0xFFFF     # netlist: address counter frozen there
            return
        mn, mode = T[op][0], T[op][1]

        # ---- control transfer / stack (any addressing mode)
        if mn in ('BRK', 'JMP', 'JSR', 'RTS', 'RTI', 'PHA', 'PHP', 'PLA', 'PLP'):
            self.implied(mn, op)
            return

        if mode == 'acc':
            self.a = self.rmw(mn, self.a)
            return

        # ---- implied / accumulator / transfers / flags / stack / control
        if mode in ('imp', 'acc'):
            self.implied(mn, op)
            return

        if mode == 'rel':
            off, _ = self.ea('rel')
            if mn in ('BPL', 'BMI', 'BVC', 'BVS', 'BCC', 'BCS', 'BNE', 'BEQ'):
                cond = {'BPL': not self.N, 'BMI': self.N, 'BVC': not self.V,
                        'BVS': self.V, 'BCC': not self.C, 'BCS': self.C,
                        'BNE': not self.Z, 'BEQ': self.Z}[mn]
                if cond:
                    self.pc = (self.pc + off) & 0xFFFF
            return

        # ---- memory forms
        if mn in ('LDA', 'LDX', 'LDY', 'ORA', 'AND', 'EOR', 'ADC', 'SBC',
                  'CMP', 'CPX', 'CPY', 'BIT', 'LAX', 'NOP'):
            if mode == 'imm':
                v = self.fetch()
            else:
                addr, _ = self.ea(mode)
                v = self.rd(addr)
            if mn == 'LDA':
                self.a = self.setzn(v)
            elif mn == 'LDX':
                self.x = self.setzn(v)
            elif mn == 'LDY':
                self.y = self.setzn(v)
            elif mn == 'LAX':
                if op == 0xAB:          # LXA: A = X = A & imm (netlist constant 0)
                    self.a = self.x = self.setzn(self.a & v)
                else:
                    self.a = self.x = self.setzn(v)
            elif mn == 'ORA':
                self.a = self.setzn(self.a | v)
            elif mn == 'AND':
                self.a = self.setzn(self.a & v)
            elif mn == 'EOR':
                self.a = self.setzn(self.a ^ v)
            elif mn == 'ADC':
                self.adc(v)
            elif mn == 'SBC':
                self.sbc(v)
            elif mn == 'CMP':
                self.cmp(self.a, v)
            elif mn == 'CPX':
                self.cmp(self.x, v)
            elif mn == 'CPY':
                self.cmp(self.y, v)
            elif mn == 'BIT':
                self.Z = (self.a & v) == 0
                self.N = (v & 0x80) != 0
                self.V = (v & 0x40) != 0
            return

        if mn in ('STA', 'STX', 'STY', 'SAX', 'SHA', 'SHX', 'SHY', 'TAS'):
            addr, _ = self.ea(mode)
            if mn == 'STA':
                self.wr(addr, self.a)
            elif mn == 'STX':
                self.wr(addr, self.x)
            elif mn == 'STY':
                self.wr(addr, self.y)
            elif mn == 'SAX':
                self.wr(addr, self.a & self.x)
            elif mn == 'SHA':
                # netlist: plain address, value = A & X & (base_hi + 1)
                hi = ((addr >> 8) + 1) & 0xFF
                self.wr(addr, self.a & self.x & hi)
            elif mn == 'SHX':
                hi = ((addr >> 8) + 1) & 0xFF
                self.wr(addr, self.x & hi)
            elif mn == 'SHY':
                hi = ((addr >> 8) + 1) & 0xFF
                self.wr(addr, self.y & hi)
            elif mn == 'TAS':
                self.s = self.a & self.x
                hi = ((addr >> 8) + 1) & 0xFF
                self.wr(addr, self.s & hi)
            return

        if mn in ('ASL', 'ROL', 'LSR', 'ROR', 'INC', 'DEC',
                  'SLO', 'RLA', 'SRE', 'RRA', 'DCP', 'ISC'):
            addr, _ = self.ea(mode)
            v = self.rd(addr)
            self.cycles += 1
            nv = self.rmw(mn, v)
            self.wr(addr, nv)
            return

        if mn == 'LAS':
            m = self.rd(self.ea(mode)[0])
            self.a = self.setzn((m & self.s) | 0x11)
            return

        if mn in ('ANC', 'ALR', 'ARR', 'SBX', 'ANE', 'LXA'):
            imm = self.fetch()
            v = imm
            if op in (0x0B, 0x2B, 0x4B, 0x6B):
                v = self.a          # netlist: B-side = A, immediate unused
            if mn == 'ANC':
                self.a = self.setzn(self.a & v)
                self.C = self.N
            elif mn == 'ALR':
                t = self.a & v
                self.C = (self.a & imm) & 1   # netlist: carry from the AND, data from A
                self.a = self.setzn(t >> 1)
            elif mn == 'ARR':
                t = self.a & v
                r = (t >> 1) | (self.C << 7)
                self.a = self.setzn(r)
                self.C = (r >> 6) & 1
                self.V = (((r >> 6) ^ (r >> 5)) & 1) != 0
            elif mn == 'SBX':
                t = (self.a & self.x) - v
                self.C = (self.a & self.x) >= v
                self.x = self.setzn(t)
            elif mn == 'ANE':
                self.a = self.setzn(self.a & self.x & v)
            elif mn == 'LXA':
                self.a = self.x = self.setzn(self.a & v)
            return

        raise RuntimeError('unhandled %s %s' % (mn, mode))

    def rmw(self, mn, v):
        if mn == 'ASL':
            self.C = (v >> 7) & 1
            r = (v << 1) & 0xFF
        elif mn == 'LSR':
            self.C = v & 1
            r = v >> 1
        elif mn == 'ROL':
            r = ((v << 1) | self.C) & 0xFF
            self.C = (v >> 7) & 1
        elif mn == 'ROR':
            r = (v >> 1) | (self.C << 7)
            self.C = v & 1
        elif mn == 'INC':
            r = (v + 1) & 0xFF
        elif mn == 'DEC':
            r = (v - 1) & 0xFF
        elif mn == 'SLO':
            self.C = (v >> 7) & 1
            r = (v << 1) & 0xFF
            self.a = self.setzn(self.a | r)
        elif mn == 'RLA':
            t = ((v << 1) | self.C) & 0xFF
            self.C = (v >> 7) & 1
            r = t
            self.a = self.setzn(self.a & r)
        elif mn == 'SRE':
            self.C = v & 1
            r = v >> 1
            self.a = self.setzn(self.a ^ r)
        elif mn == 'RRA':
            t = (v >> 1) | (self.C << 7)
            self.C = v & 1
            r = t
            self.adc(r)
            return r
        elif mn == 'DCP':
            t = (v - 1) & 0xFF
            self.cmp(self.a, t)
            return t
        elif mn == 'ISC':
            t = (v + 1) & 0xFF
            self.sbc(t)
            return t
        else:
            raise RuntimeError(mn)
        if mn not in ('RRA', 'SLO', 'RLA', 'SRE', 'DCP', 'ISC'):
            self.setzn(r)
        return r

    def implied(self, mn, op):
        if mn == 'NOP':
            return
        if mn == 'BRK':
            self.fetch()                     # signature byte
            r = self.pc & 0xFFFF              # BRK pushes PC+2 (pc is now op+2)
            self.push(r >> 8)
            self.push(r & 0xFF)
            self.push(self.p | 0x30)
            self.I = 1
            self.pc = self.rd(0xFFFE) | (self.rd(0xFFFF) << 8)
            return
        if mn == 'JSR':
            lo = self.fetch()
            self.push((self.pc) >> 8)
            self.push(self.pc & 0xFF)
            hi = self.fetch()
            self.pc = lo | (hi << 8)
            return
        if mn == 'RTS':
            lo = self.pull()
            hi = self.pull()
            self.pc = ((hi << 8) | lo) + 1 & 0xFFFF
            return
        if mn == 'RTI':
            self.p = self.pull() & 0xEF
            lo = self.pull()
            hi = self.pull()
            self.pc = (hi << 8) | lo
            return
        if mn == 'JMP':
            self.pc = self.ea('abs' if op == 0x4C else 'ind')[0]
            return
        if mn == 'PHA':
            self.push(self.a)
            return
        if mn == 'PHP':
            self.push(self.p | 0x30)
            return
        if mn == 'PLA':
            self.a = self.setzn(self.pull())
            return
        if mn == 'PLP':
            self.p = self.pull() & 0xEF
            return

        def F(bit, v):
            setattr(self, bit, v)

        sets = {'CLC': ('C', 0), 'SEC': ('C', 1), 'CLI': ('I', 0), 'SEI': ('I', 1),
                'CLD': ('D', 0), 'SED': ('D', 1), 'CLV': ('V', 0)}
        if mn in sets:
            F(*sets[mn])
            return
        tr = {'TAX': ('a', 'x'), 'TAY': ('a', 'y'), 'TXA': ('x', 'a'),
              'TYA': ('y', 'a'), 'TSX': ('s', 'x'), 'TXS': ('x', 's')}
        if mn in tr:
            src, dst = tr[mn]
            v = getattr(self, src)
            if dst != 's':
                v = self.setzn(v)
            setattr(self, dst, v)
            return
        inc = {'INX': 'x', 'INY': 'y', 'DEX': 'x', 'DEY': 'y'}
        if mn in inc:
            r = inc[mn]
            v = getattr(self, r)
            v = (v + 1) & 0xFF if mn.startswith('IN') else (v - 1) & 0xFF
            setattr(self, r, self.setzn(v))
            return
        raise RuntimeError('unhandled implied %s' % mn)

    def run(self):
        while self.cycles < MAXCYC:
            if self.pc == 0xFC00 or self.hang:
                break
            self.step()
        if self.pc != 0xFC00:
            self.hang = True


def memhash(mem):
    h = 2166136261
    for b in mem:
        h = ((h ^ b) * 16777619) & 0xFFFFFFFF
    return h


def main():
    pinit = int(sys.argv[1], 0) if len(sys.argv) > 1 else 0x24
    seed = int(sys.argv[2], 0) if len(sys.argv) > 2 else 0
    print('op,pc,a,x,y,s,p,memhash,halves')
    for op in range(256):
        mem = build_memory(op, pinit, seed)
        c = CPU(mem)
        c.run()
        print('%d,%04X,%02X,%02X,%02X,%02X,%02X,%08X,%d' % (
            op, c.pc, c.a, c.x, c.y, c.s, c.p & 0xCF, memhash(mem),
            0 if c.hang else 1))


if __name__ == '__main__':
    main()
