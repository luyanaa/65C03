#!/usr/bin/env python3
"""branch_probe.py -- why `FEAT=blt` (signed conditional branches) cannot be built here.

SPEC.md §9 asks for BLT/BGE/BLE/BGT (condition = N xor V, plus Z for BLE/BGT) as a
`FEAT=` patch.  A `FEAT=` patch may only replace netlist node equations (§9.1), so the
question is whether there are nodes whose replacement changes the *program counter*
when the branch condition differs.  This script answers that, from the extracted model,
and it is the record of the finding: **the branch-taken node has no consumer that the
model resolves**, so a patch on it is a functional no-op, and neither a legal-branch
opcode nor an illegal 2-byte opcode can be turned into a signed branch.

    python3 branch_probe.py            # A-D (static + gates, no C netlist needed)
    python3 branch_probe.py --trace    # + E (needs cc and src/perfect6502, ~1 min)

A  the condition network          flag nodes, the 4:1 select, the polarity, the
                                  branch-taken node (#BRtaken = node 1544, active low)
B  the decode class               which opcodes the PLA branch rows can fire for
C  the consumer map               every reader of the decision; all dead ends
D  gates                          FEAT= byte-identical, undeclared FEAT is an error,
                                  the two yardsticks (17244 free / 1966 teacher-forced)
E  dynamic proof (--trace)        run the model on real netlist traces: force #BRtaken
                                  to "taken" and diff all 1725 nodes

Node ids (visual6502 names, from gen/name_table.csv and src/v6502/nodenames.js):

    p7 = 69   N flag (status register latch, q[20])
    p1 = 627  Z flag (latch q[150])
    p0 = 32   C flag (latch q[8])
    p6 = 1625 V flag (latch q[389])
    ir0..ir7 = 328 1626 1384 1576 1112 1329 337 1328
    irline3  = 996  = ir1 | ir0            (the PLA's shared IR line)
    z_1293/1433/307/1371  the four (ir7,ir6) flag selects
    z_620                  the selected flag
    z_270 = notir5        the polarity
    BRtaken = 1544        #BRtaken, **active low**: 0 = branch taken

See SPEC.md §9.1 (mechanism) and MEMORY.md §2 (the two yardsticks).
"""
import csv
import os
import re
import shutil
import subprocess
import sys
import tempfile

CLOUD = 'gen/nl_cloud.v'
FLAT = 'gen/nl6502_flat.v'
FF = 'gen/nl6502_synth_ff.v'
NAMES = 'gen/name_table.csv'
PLA = 'gen/pla_table.csv'
PLA_LIT = 'gen/pla_literals.csv'
BASE_RTL = 'gen/nl6502_seq.v'
WANT_FREE, WANT_FORCED = 17244, 1966

# node ids this script proves (asserted below, so a different extraction fails loudly)
IR = {'ir0': 328, 'ir1': 1626, 'ir2': 1384, 'ir3': 1576,
      'ir4': 1112, 'ir5': 1329, 'ir6': 337, 'ir7': 1328}
FLAG = {'N': 69, 'Z': 627, 'C': 32, 'V': 1625}          # p7 p1 p0 p6 (latch outputs)
P_NAME = {'N': 'p7', 'Z': 'p1', 'C': 'p0', 'V': 'p6'}    # visual6502 names of the bits
N_SEL, N_POL = 620, 270                                  # selected flag, notir5
N_TAKEN = 1544                                           # #BRtaken, active low
N_SEL_GATES = {0b00: 1371, 0b01: 1433, 0b10: 307, 0b11: 1293}   # by (ir7,ir6)
ROWS = {'op-T2-branch': 1239, 'op-T3-branch': 660, 'op-branch-done': 1721,
        'op-branch-bit6': 840, 'op-branch-bit7': 1174}
BRANCH_CLASS = [0x10, 0x30, 0x50, 0x70, 0x90, 0xB0, 0xD0, 0xF0]


# ---------------------------------------------------------------- helpers
def run(cmd, env=None):
    p = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, env=env)
    return p.returncode, p.stdout.decode('utf-8', 'replace')


def sh(cmd):
    rc, out = run(cmd)
    if rc:
        sys.exit('FAILED: %s\n%s' % (' '.join(cmd), out[-2000:]))
    return out


def load_names():
    names, q = {}, {}
    for line in open(NAMES):
        p = line.strip().split(',')
        if len(p) >= 2 and p[0].isdigit():
            names[int(p[0])] = p[1]
    return names


def load_eq():
    """cloud equations n[..] = ... and the flat file's reader maps"""
    cloud = open(CLOUD).read()
    eq = {int(m.group(1)): m.group(2).strip()
          for m in re.finditer(r'assign\s+n\[(\d+)\]\s*=\s*(.*?);', cloud)}
    flat = open(FLAT).read()
    maps = {}
    maps['gin'] = {int(a): int(b) for a, b in re.findall(r'assign g_in\[(\d+)\] = nd\[(\d+)\]', flat)}
    maps['b_in'] = {int(a): int(b) for a, b in re.findall(r'assign b_in\[(\d+)\] = nd\[(\d+)\]', flat)}
    maps['ab'] = {int(a): int(b) for a, b in re.findall(r'assign ab\[(\d+)\] = nd\[(\d+)\]', flat)}
    maps['out'] = [int(x) for x in re.findall(r'assign (?:we|sync) = nd\[(\d+)\]', flat)]
    maps['latch'] = {int(a): int(b) for a, b in
                     re.findall(r'assign nd\[(\d+)\] = q\[(\d+)\];\s*// latch', flat)}
    maps['resid'] = {int(a): int(b) for a, b in
                     re.findall(r'assign nd\[(\d+)\] = resid_in\[(\d+)\];', flat)}
    return eq, maps


def refs(expr):
    return sorted({int(x) for x in re.findall(r'n\[(\d+)\]', expr or '')})


def latch_users(syn, gin, node):
    """latch indices whose en/dn/up reads nd[node] (via g_in)"""
    idx = [i for i, n in gin.items() if n == node]
    out = []
    for m in re.finditer(r'wire en(\d+) = (.*?);\n  wire dn\1 = (.*?);\n  wire up\1 = (.*?);', syn):
        if any('gin[%d]' % i in m.group(0) for i in idx):
            out.append(int(m.group(1)))
    return out, idx


def bit(v, n):
    return (v >> n) & 1


# ---------------------------------------------------------------- A: condition net
# The cone of the branch condition, as the extraction emits it.  Evaluating it
# symbolically is the only honest way to state the truth table: the netlist's
# gate polarity is easy to get wrong by hand (two of the four selects are
# `ir6&Z&ir7`-shaped NOR terms, the polarity comes in as notir5, and node 1544
# is active low).
CONE_LEAVES = {'ir%d' % i: v for i, v in enumerate([328, 1626, 1384, 1576, 1112, 1329, 337, 1328])}
CONE_LEAVES.update({'p0': 32, 'p1': 627, 'p6': 1625, 'p7': 69})
CONE = [840, 1174, 201, 846, 1045, 318, 31, 90, 1293, 1433, 307, 1371,
        620, 1115, 1544]
# charge/clock terms inside the IR inverters (see the `notirX` form): during the
# phase that evaluates the condition they are inactive, so they are forced 0.
CONE_OFF = {541, 1609, 927, 1620, 1300, 119, 310, 1675, 540, 710, 879, 943}


def ev(node, eq, val):
    """value of node in the extracted cloud equations (unknowns = 0)"""
    if node in val:
        return val[node]
    e = eq.get(node)
    if e is None or node in CONE_OFF or 'st[' in e:
        val[node] = 0
        return 0
    e = re.sub(r'n\[(\d+)\]', lambda m: str(ev(int(m.group(1)), eq, val)), e)
    v = 1 if eval(e.replace('~', ' not ').replace('|', ' or ').replace('&', ' and ')
                  .replace('not ', ' not '), {}, {}) else 0
    val[node] = v
    return v


def condition(eq, op, n, z, c, v):
    val = dict(CONE_LEAVES)
    val.update({CONE_LEAVES['ir0']: bit(op, 0), CONE_LEAVES['ir1']: bit(op, 1),
                CONE_LEAVES['ir2']: bit(op, 2), CONE_LEAVES['ir3']: bit(op, 3),
                CONE_LEAVES['ir4']: bit(op, 4), CONE_LEAVES['ir5']: bit(op, 5),
                CONE_LEAVES['ir6']: bit(op, 6), CONE_LEAVES['ir7']: bit(op, 7),
                CONE_LEAVES['p7']: n, CONE_LEAVES['p1']: z,
                CONE_LEAVES['p0']: c, CONE_LEAVES['p6']: v})
    taken = 1 - ev(N_TAKEN, eq, val)          # #BRtaken is active low
    return taken, ev(N_SEL, eq, val)


def part_a(eq, maps, names):
    print('A  the branch-condition network (from %s)' % CLOUD)
    bad = [k for k, v in IR.items() if names.get(v) != k]
    bad += [k for k, v in FLAG.items() if names.get(v) != P_NAME[k]]
    assert not bad, 'node ids moved: %s' % bad
    for k, v in sorted(IR.items()):
        print('     %-4s = %-5d %s' % (k, v, names.get(v)))
    for k, v in FLAG.items():
        print('     %-4s = %-5d %-10s latch q[%d]' % (k, v, names.get(v), maps['latch'][v]))
    print('     %-8s = %-5d %-10s = ir1|ir0 (the PLA line the branch rows need low)'
          % ('irline3', 996, names.get(996)))
    for sel, n in sorted(N_SEL_GATES.items()):
        print('     (ir7,ir6)=%d%d selects %s: n[%d] = %s'
              % (sel >> 1, sel & 1, ('NVCZ'[sel]), n, eq[n]))
    print('     n[%d] = %s   (the selected flag, inverted)' % (N_SEL, eq[N_SEL]))
    print('     n[%d] = %s   (polarity: notir5)' % (N_POL, eq[N_POL]))
    print('     n[%d] = %s   (#BRtaken, active LOW: 0 = branch taken)' % (N_TAKEN, eq[N_TAKEN]))
    print('     condition mux evaluated on the extracted equations (C=Z=0):')
    print('       op   ir7 ir6 ir5   taken for N,V = 00 01 10 11')
    for op in BRANCH_CLASS:
        row = [condition(eq, op, n, 0, 0, v)[0] for n in (0, 1) for v in (0, 1)]
        print('       %02X    %d   %d   %d     %s' % (op, bit(op, 7), bit(op, 6), bit(op, 5),
                                                     '        '.join(str(x) for x in row)))
    print('     => the four selects are N (ir7,ir6=00), V (01), C (10), Z (11); there is')
    print('        no N xor V term anywhere in the cone: a signed branch needs a new one.')
    print('     what BLT would need: taken == (N xor V) == n[%d] ^ n[%d]; BLE: (N xor V) | Z'
          % (FLAG['N'], FLAG['V']))


# ---------------------------------------------------------------- B: decode class
def part_b(names):
    print('B  which opcodes the PLA branch rows can fire for')
    rows = {}
    for line in open(PLA).read().splitlines()[1:]:
        p = line.split(',')
        if len(p) >= 5 and p[1] in ROWS:
            rows[p[1]] = (int(p[0]), [int(x) for x in p[4].split()])
    for name in ('op-branch-bit7', 'op-branch-bit6', 'op-T2-branch', 'op-T3-branch',
                 'op-branch-done'):
        lid, lits = rows[name]
        print('     %-15s n[%d]  literals %s' % (name, lid, ' '.join(str(x) for x in lits)))
    # the class: notir4 low, ir3/ir2/irline3 low  -> ir4=1 ir3=0 ir2=0 ir1=ir0=0
    inclass = [o for o in range(256)
               if ((o >> 4) & 1) and not ((o >> 3) & 1) and not ((o >> 2) & 1) and not (o & 3)]
    print('     class members : %s' % ' '.join('%02X' % o for o in inclass))
    print('     all legal     : %s' % (sorted(inclass) == BRANCH_CLASS))
    # the candidate pool of SPEC.md §9.2's constraint: 2 bytes (one offset byte),
    # illegal, and not covered by the golden vector corpus
    gold = {int(r['op'], 16): r for r in csv.DictReader(open('gen/opcode_gold.csv'))}
    gvec = set(int(r['op'], 16) for r in
               csv.DictReader(open('gen/golden_opcode_vectors.csv')))
    print('     golden_opcode_vectors.csv covers %d illegal opcodes (%d rows):' %
          (len(gvec), len(gvec) * 8))
    print('       %s' % ' '.join('%02X' % o for o in sorted(gvec)))
    free = [o for o in range(256)
            if gold[o]['bytes'] == '2' and gold[o]['mode'] == 'imm'
            and o not in gvec and gold[o]['mnem'] == 'NOP']
    print('     free 2-byte immediate NOPs (no bus access, not in the corpus): %s'
          % ' '.join('%02X' % o for o in free))
    print('     -> shape-compatible, but none of them is in the branch class above,')
    print('        so the PLA rows and the T-state pipeline would have to be rebuilt.')
    return inclass


# ---------------------------------------------------------------- C: consumer map
def part_c(eq, maps, names):
    print('C  what reads the branch decision (cloud fanout / latch enables / ports)')
    syn = open(FF).read()
    users = {}
    for node in (N_SEL, N_TAKEN, 1115, 586, 1085, 1172, 1365, 922):
        cf = sorted(t for t, e in eq.items() if node in refs(e))
        lu, gidx = latch_users(syn, maps['gin'], node)
        inbuf = node in maps['b_in'].values()
        inab = node in maps['ab'].values()
        inp = node in maps['out']
        print('     n[%-5d] %-9s cloud->%-18s latch users %-8s buf=%d ab=%d port=%d'
              % (node, names.get(node, '?'), cf or '-', lu or '-', inbuf, inab, inp))
        users[node] = (cf, lu)
    dead = [922, 1365, 586, 1172]
    for d in dead:
        cf = sorted(t for t, e in eq.items() if d in refs(e))
        lu, _ = latch_users(syn, maps['gin'], d)
        assert not cf and not lu and d not in maps['b_in'].values() \
            and d not in maps['ab'].values() and d not in maps['out'], d
    assert users[N_TAKEN][1] == [230], users[N_TAKEN]
    assert users[N_SEL][1] == [230], users[N_SEL]
    print('     => the decision reaches exactly two latches:')
    m = re.search(r'wire en230 = (.*?);\n  wire dn230 = (.*?);\n  wire up230 = (.*?);', syn)
    print('        latch 230 (n[922]): en = %s' % m.group(1))
    print('                             dn = %s' % m.group(2))
    print('                             up = %s' % m.group(3))
    m = re.search(r'wire en321 = (.*?);\n  wire dn321 = (.*?);\n  wire up321 = (.*?);', syn)
    print('        latch 321 (n[1365]): en = %s' % m.group(1))
    print('                             up = %s' % m.group(3))
    print('     => n[922] and n[1365] have no reader at all: the extracted model has')
    print('        no path from the branch condition to the program counter.')


# ---------------------------------------------------------------- D: gates
def part_d(tmp):
    print('D  gates')
    env = dict(os.environ)
    env.pop('FEAT', None)
    f1, f2 = tmp + '/a.v', tmp + '/b.v'
    for out in (f1, f2):
        e = dict(env, SEQ_OUT=os.path.abspath(out))
        rc, log = run([sys.executable, 'gen_seq.py'], env=e)
        assert rc == 0, log[-500:]
    same = open(f1, 'rb').read() == open(f2, 'rb').read()
    print('     [%s] FEAT= regenerates byte for byte (cmp %s %s)'
          % ('PASS' if same else 'FAIL', os.path.basename(f1), os.path.basename(f2)))
    e = dict(env, FEAT='blt', SEQ_OUT=os.path.abspath(tmp + '/c.v'))
    rc, log = run([sys.executable, 'gen_seq.py'], env=e)
    assert rc != 0 and 'not in FEATURES' in log
    print('     [PASS] FEAT=blt is a hard error: %s' % log.strip().splitlines()[-1])
    sh(['iverilog', '-g2012', '-o', tmp + '/c.vvp', '-s', 'tb', 'gen/tb_cosim.v', BASE_RTL])
    free = re.search(r'cosim: half_cycles=\d+ errors=(\d+)', sh(['vvp', tmp + '/c.vvp']))
    sh(['iverilog', '-g2012', '-o', tmp + '/f.vvp', '-s', 'tb', 'gen/tb_force.v', BASE_RTL])
    forced = re.search(r'force: records=\d+ latch_transitions=\d+ errors=(\d+)',
                       sh(['vvp', tmp + '/f.vvp', '+dump=out/m2.nodes']))
    ok = free and forced and int(free.group(1)) == WANT_FREE and int(forced.group(1)) == WANT_FORCED
    print('     [%s] rulers: free %s (want %d), teacher-forced %s (want %d)'
          % ('PASS' if ok else 'FAIL', free.group(1) if free else '?', WANT_FREE,
             forced.group(1) if forced else '?', WANT_FORCED))
    print('     [n/a] yosys area delta: no RTL change exists to synthesise')


# ---------------------------------------------------------------- E: dynamic proof
TB = """// generated by branch_probe.py -- one model edge per golden record
`timescale 1ns/1ps
module tb;
  reg clk = 0, rst = 1, clk0 = 1, load = 0;
  reg irq = 1, nmi = 1, rdy = 1, so = 0;
  reg [7:0] din;
  wire [7:0] dout, oe;
  wire [15:0] ab;
  wire we, sync;
  wire [409:0] q_dbg;
  wire [1724:0] nd_dbg;
  reg [182:0] resid_in;
  reg [409:0] q_init;
  reg [7:0] bytes [0:215];
  reg [7:0] nxt [0:215];
  integer fd, k, r, c;
  integer qn [0:409]; integer qb [0:409]; integer qbit [0:409];
  integer rn [0:182]; integer rb [0:182]; integer rbit [0:182];
  integer pn [0:7]; integer pb [0:7]; integer pbit [0:7];
  reg [255*8:1] dump;
  nl6502_flat dut(.clk(clk), .rst(rst), .load(load), .q_init(q_init),
                  .din(din), .dout(dout), .oe(oe), .ab(ab), .we(we), .sync(sync),
                  .clk0(clk0), .irq(irq), .nmi(nmi), .res(~rst), .rdy(rdy), .so(so),
                  .resid_in(resid_in), .q_dbg(q_dbg), .nd_dbg(nd_dbg));
  initial begin
    %(QTAB)s
    %(RTAB)s
    %(PTAB)s
    if (!$value$plusargs("dump=%%s", dump)) dump = "out/m2.nodes";
    r = 0; din = 8'h00; resid_in = 183'b0;
    fd = $fopen(dump, "rb");
    if (fd == 0) begin $display("cannot open trace"); $finish; end
    for (k = 0; k < 216; k = k + 1) begin c = $fgetc(fd); bytes[k] = c[7:0]; end
    begin : run
    while (1) begin
      for (k = 0; k < 216; k = k + 1) begin c = $fgetc(fd); nxt[k] = (c < 0) ? 8'h00 : c[7:0]; end
      if (c < 0) disable run;
      for (k = 0; k < 8; k = k + 1) din[k] = (bytes[pb[k]] >> pbit[k]) & 1;
      for (k = 0; k < 410; k = k + 1) q_init[k] = (bytes[qb[k]] >> qbit[k]) & 1;
      for (k = 0; k < 183; k = k + 1) resid_in[k] = (bytes[rb[k]] >> rbit[k]) & 1;
      load = 1; clk0 = ~clk0; clk = 1; #1 clk = 0; #1; load = 0; rst = 0;
      clk0 = ~clk0; clk = 1; #1 clk = 0; #1;
      $display("R %%0d %%h %%h", r + 1, nd_dbg, ab);
      for (k = 0; k < 216; k = k + 1) bytes[k] = nxt[k];
      r = r + 1;
    end
    end
    $finish;
  end
endmodule
"""


def table(prefix, nodes):
    return '\n    '.join('%sn[%d]=%d; %sb[%d]=%d; %sbit[%d]=%d;'
                         % (prefix, i, n, prefix, i, n // 8, prefix, i, n % 8)
                         for i, n in enumerate(nodes))


def build_tb(path, maps):
    qn = [n for _q, n in sorted((q, n) for n, q in maps['latch'].items())]
    rmap = {int(b): int(a) for a, b in
            re.findall(r'assign nd\[(\d+)\] = resid_in\[(\d+)\];', open(FLAT).read())}
    rn = [rmap[i] for i in range(len(rmap))]
    pad = {int(b): int(a) for a, b in
           re.findall(r"assign nd\[(\d+)\] = do_dn(\d) \? 1'b0", open(FLAT).read())}
    open(path, 'w').write(TB % {'QTAB': table('q', qn), 'RTAB': table('r', rn),
                                'PTAB': table('p', [pad[i] for i in sorted(pad)])})


def program(op, off, p):
    """$4000: LDA #P / PHA / PLP / <op> <off> / two distinguishable paths."""
    mem = bytearray(0x10000)
    a = 0x4000
    def emit(*bs):
        nonlocal a
        for b in bs:
            mem[a] = b
            a += 1
    emit(0xA9, p)                       # LDA #P
    emit(0x48)                          # PHA
    emit(0x28)                          # PLP
    emit(op, off & 0xFF)                # the branch under test, at $4004
    emit(0xA9, 0x11)                    # $4006 fall-through: LDA #$11
    emit(0x4C, 0x20, 0x40)              # JMP $4020
    emit(0xA9, 0x22)                    # $400B taken: LDA #$22
    emit(0x4C, 0x20, 0x40)              # JMP $4020
    a = 0x4020
    emit(0x85, 0x30)                    # STA $30
    emit(0x4C, 0x23, 0x40)              # JMP $4023
    mem[0xFFFC] = 0x00
    mem[0xFFFD] = 0x40
    return bytes(mem)


def part_e(tmp, maps):
    print('E  dynamic proof on real netlist traces (src/perfect6502 + work/trace.c)')
    if not os.path.exists('../src/perfect6502/perfect6502.o') or not os.path.exists('trace.c'):
        print('     [SKIP] src/perfect6502/perfect6502.o or trace.c missing')
        return
    sh(['cc', '-O3', '-I../src/perfect6502', '-o', tmp + '/trace', 'trace.c',
        'netlist_sim_i.c', '../src/perfect6502/perfect6502.o', '-lm'])
    build_tb(tmp + '/tb.v', maps)
    abn = maps['ab']
    for tag, p in (('taken', 0x00), ('notaken', 0x01)):
        # BCC (+5): C=0 -> taken, C=1 -> not taken (offset 5 -> $4006+5 = $400B)
        open(tmp + '/p_%s.bin' % tag, 'wb').write(program(0x90, 5, p))
        sh([tmp + '/trace', tmp + '/p_%s.bin' % tag, '0', '40', tmp + '/t_' + tag, '81'])
    data = {t: open(tmp + '/t_%s.nodes' % t, 'rb').read() for t in ('taken', 'notaken')}

    def gold_ab(t, rec):
        d = data[t]
        return sum(((d[rec * 216 + (abn[b] >> 3)] >> (abn[b] & 7)) & 1) << b for b in range(16))

    def walk(rtl, tag):
        sh(['iverilog', '-g2012', '-o', tmp + '/w.vvp', '-s', 'tb', tmp + '/tb.v', rtl])
        out = sh(['vvp', tmp + '/w.vvp', '+dump=' + tmp + '/t_%s.nodes' % tag])
        recs = []
        for line in out.splitlines():
            if line.startswith('R '):
                f = line.split()
                recs.append((int(f[1]), f[2], None if 'x' in f[3] else int(f[3], 16)))
        return recs

    base = walk(BASE_RTL, 'taken')
    # (1) the address bus the model reports is the trace's own, delayed one record
    bad = [k for k, _nd, ab in base if k - 1 >= 0 and gold_ab('taken', k - 1) != ab]
    print('     [%s] model ab == trace ab(k-1) on %d/%d records -> the PC is replayed,'
          ' not decided' % ('info', len(base) - len(bad), len(base)))
    # (2) force #BRtaken to "taken" on a trace where the netlist did *not* take it
    src = open(BASE_RTL).read()
    line = '        cn_1544 = ~((cn_1115) | (cn_270 & cn_620));'
    assert src.count(line) == 1
    open(tmp + '/forced.v', 'w').write(src.replace(line, "        cn_1544 = 1'b0;"))
    forced = walk(tmp + '/forced.v', 'notaken')
    plain = walk(BASE_RTL, 'notaken')
    diff_recs, ever = 0, {}
    for (k, a, aba), (_k, b, abb) in zip(plain, forced):
        if a != b:
            diff_recs += 1
            d = int(a, 16) ^ int(b, 16)
            for i in range(1725):
                if (d >> i) & 1:
                    ever[i] = ever.get(i, 0) + 1
        assert aba == abb
    names = load_names()
    print('     forced #BRtaken=0 on the not-taken trace: %d records changed, nodes %s'
          % (diff_recs, ', '.join('%d(%s)' % (k, names.get(k, '?')) for k in sorted(ever))))
    print('     [%s] the address bus is identical in every record -> patching the'
          ' branch-taken node cannot take a branch'
          % ('PASS' if set(ever) <= {1544, 586, 1085, 1172, 922} else 'FAIL'))


def main():
    names = load_names()
    eq, maps = load_eq()
    tmp = tempfile.mkdtemp(prefix='branchprobe.')
    part_a(eq, maps, names)
    part_b(names)
    part_c(eq, maps, names)
    part_d(tmp)
    if '--trace' in sys.argv:
        part_e(tmp, maps)
    shutil.rmtree(tmp, ignore_errors=True)
    print('\nverdict: BLT/BGE/BLE/BGT cannot be added as a node-equation patch: the'
          '\n         branch-taken node %d is a dead end in this extraction, and no'
          '\n         non-branch opcode is in the PLA branch class (ir4=1 ir3=0 ir2=0'
          '\n         ir1=ir0=0), so the fetch sequence cannot be given to one either.'
          % N_TAKEN)


if __name__ == '__main__':
    main()
