#!/usr/bin/env python3
"""zw_gate.py -- gate for FEAT=zw (zero-page windows), SPEC.md §9.6.

    python3 zw_gate.py            # every check, against out/zw.nodes (~3 min)
    python3 zw_gate.py --trace    # regenerate out/zw.nodes first (needs src/perfect6502)

The L2 model cannot free-run (the 183 residual inputs come from a trace and the
free-running errors accumulate), so the gate is teacher-forced: for every record
of a golden switch-level trajectory the 410 latch bits are loaded, one clock edge
is run, and the outputs are compared with what the window circuit must produce
for that state.

  1 baseline      FEAT= regenerates gen/nl6502_seq.v byte for byte
  2 rulers        free-running 17244 / teacher-forced 1966, with FEAT=zw
  3 transparency  every netlist node is bit-identical to the baseline run
  4 frame counter +1 per JSR, -1 per RTS (counted on the decode lines)
  5 mapping       {zw_sel, ab} == the Fenestra6502 formula for every record
  6 reset pin     the counter clears while res is low

Checks 7-10 are the synthesizable baseline (work/gen_flat.py: nl_cloud + nl_buf +
the latch array, which is what the yosys scripts synthesize):

  7 flat baseline  FEAT= regenerates the flat core, ASIC and FPGA flavour, byte
                   for byte
  8 flat wiring    the emitted block reads the netlist's own ab nodes and decode
                   lines, adds the zw_sel port, and changes no node driver line
  9 flat block     the block taken verbatim out of gen/nl6502_flat_zw.v, clocked
                   once per half cycle with the behavioural model's own nodes,
                   reproduces its fc / zw_sel / ab on every record, and a load
                   edge does not move the counter
 10 flat core      the same block inside the flat core, teacher forced over
                   records 40-47 (the flat core simulates at ~10 s per record, so
                   only the first JSR is replayed through it): core and block
                   agree with the formula, and the res pin clears the counter

Golden trace: out/zw.nodes = work/trace.c run on the nested-call program built by
build_image() below.  --trace rebuilds it with

    cc -O3 -I../src/perfect6502 -o /tmp/zw/trace trace.c netlist_sim_i.c \\
       ../src/perfect6502/perfect6502.o -lm
    /tmp/zw/trace /tmp/zw/zw_mem.bin 0 160 /tmp/zw/zw 321      # 2*160+1 dumps

The program is the Fenestra6502 bench test (three nested calls passing an
argument through $80 -> $00, a local in $40, the fixed section in $C0/$C1) plus
one more call from depth 0.  It is run on the plain netlist, so the trace is the
trajectory of a real 6502 executing JSR/RTS and touching the window.
"""
import os
import re
import shutil
import subprocess
import sys
import tempfile

FLAT = 'gen/nl6502_flat.v'
BASE_RTL, ZW_RTL, TB = 'gen/nl6502_seq.v', 'gen/nl6502_seq_zw.v', 'gen/tb_zw.v'
# synthesizable baseline (work/gen_flat.py): the flat core that the yosys
# scripts use as top, ASIC and FPGA flavour
FLAT_BASE, FLAT_ZW = 'gen/nl6502_flat.v', 'gen/nl6502_flat_zw.v'
FPGA_BASE, FPGA_ZW = 'gen/fpga/nl6502_fpga.v', 'gen/fpga/nl6502_fpga_zw.v'
RESID_BASE, RESID_ZW = 'gen/flat_residual.csv', 'gen/flat_residual_zw.csv'
BLOCK_TB, FLAT_TB = 'gen/tb_zw_block.v', 'gen/tb_zw_flat.v'
DUMP = 'out/zw.nodes'
CYCLES = 160
WANT_FREE, WANT_FORCED = 10826, 1829
# window of the full-core integration check: the flat core simulates at ~10 s
# per record, so only the records around the first JSR (pulse at record 43) are
# replayed through it; the whole trace is covered by the extracted block.
WINDOW = (40, 8)


# ------------------------------------------------------------------ test program
def build_image():
    """64K image: reset vector $4000, nested calls with args / locals / fixed."""
    org, pc, items, labels = 0x4000, [0x4000], [], {}

    def label(name):
        labels[name] = pc[0]

    def op(*bs):
        items.append((pc[0], list(bs)))
        pc[0] += len(bs)

    def jsr(target):
        items.append((pc[0], [0x20, ('lo', target), ('hi', target)]))
        pc[0] += 3

    op(0xA2, 0xFF)                 # LDX #$FF
    op(0x9A)                       # TXS
    op(0xA9, 0xA0)                 # LDA #$A0
    op(0x85, 0x80)                 # STA $80      parameter section: arg0 for f1
    jsr('f1')
    op(0xA5, 0x80)                 # LDA $80      still $A0 after f1 returned
    op(0x85, 0xC0)                 # STA $C0      fixed section
    jsr('leaf')
    op(0x4C, ('lo', 'done'), ('hi', 'done'))   # JMP done
    label('f1')
    op(0xA5, 0x00)                 # LDA $00      arg0 from the caller (its $80)
    op(0x85, 0x40)                 # STA $40      local0
    op(0xA9, 0xB0)                 # LDA #$B0
    op(0x85, 0x80)                 # STA $80      arg0 for f2
    jsr('f2')
    op(0xA5, 0x40)                 # LDA $40      local0 survived f2's frame
    op(0x85, 0x41)                 # STA $41      local1
    op(0x60)                       # RTS
    label('f2')
    op(0xA5, 0x00)                 # LDA $00      arg0 from f1 (its $80)
    op(0x85, 0x40)                 # STA $40      local0
    op(0xA9, 0xC0)                 # LDA #$C0
    op(0x85, 0x80)                 # STA $80      arg0 for f3
    jsr('f3')
    op(0xA5, 0x40)                 # LDA $40
    op(0x60)                       # RTS
    label('f3')
    op(0xA5, 0x00)                 # LDA $00      arg0 from f2 (its $80)
    op(0x85, 0xC1)                 # STA $C1      fixed section: same byte everywhere
    op(0x60)                       # RTS
    label('leaf')
    op(0xA9, 0xD0)                 # LDA #$D0
    op(0x85, 0x00)                 # STA $00
    op(0x60)                       # RTS
    label('done')
    op(0x4C, ('lo', 'done'), ('hi', 'done'))

    mem = bytearray(65536)
    for addr, bs in items:
        for i, b in enumerate(bs):
            if isinstance(b, tuple):
                t = labels[b[1]]
                mem[addr + i] = t & 0xFF if b[0] == 'lo' else t >> 8
            elif isinstance(b, str):
                mem[addr + i] = labels[b] & 0xFF
            else:
                mem[addr + i] = b
    mem[0xFFFC], mem[0xFFFD] = org & 0xFF, org >> 8
    return bytes(mem)


# ------------------------------------------------------------------ netlist maps
def netlist_maps():
    flat = open(FLAT).read()
    qn = [node for _q, node in sorted((int(b), int(a)) for a, b in
          re.findall(r'assign nd\[(\d+)\] = q\[(\d+)\];\s*// latch', flat))]
    assert len(qn) == 410, len(qn)
    rmap = {int(b): int(a) for a, b in re.findall(r'assign nd\[(\d+)\] = resid_in\[(\d+)\];', flat)}
    rn = [rmap[i] for i in range(len(rmap))]
    pn = {int(b): int(a) for a, b in re.findall(r"assign nd\[(\d+)\] = do_dn(\d) \? 1'b0", flat)}
    ab = {int(a): int(b) for a, b in re.findall(r'assign ab\[(\d+)\] = nd\[(\d+)\];', flat)}
    assert len(ab) == 16, sorted(ab)
    names = {}
    for line in open('gen/name_table.csv'):
        p = line.strip().split(',')
        if len(p) >= 2 and p[0].isdigit():
            names[p[1]] = int(p[0])
    return qn, rn, pn, ab, names


def table1(prefix, mapping):
    return '\n    '.join('%sn[%d]=%d; %sb[%d]=%d; %sbit[%d]=%d;'
                         % (prefix, i, n, prefix, i, n // 8, prefix, i, n % 8)
                         for i, n in sorted(mapping.items()))


def table(prefix, nodes):
    return '\n    '.join('%sn[%d]=%d; %sb[%d]=%d; %sbit[%d]=%d;'
                         % (prefix, i, n, prefix, i, n // 8, prefix, i, n % 8)
                         for i, n in enumerate(nodes))


TB_TEMPLATE = """// generated by zw_gate.py -- teacher-forced gate for FEAT=zw (SPEC.md §9.6)
// iverilog -g2012 [-DZW] -o /tmp/zw/x.vvp -s tb gen/tb_zw.v gen/nl6502_seq[_zw].v
// vvp /tmp/zw/x.vvp +dump=out/zw.nodes
`timescale 1ns/1ps
module tb;
  reg clk = 0, rst = 1, clk0 = 1, load = 0;
  reg irq = 1, nmi = 1, rdy = 1, so = 0;
  reg [7:0] din;
  wire [7:0] dout, oe;
  wire [15:0] ab;
  wire we, sync;
`ifdef ZW
  wire zw_sel;
`endif
  wire [409:0] q_dbg;
  wire [1724:0] nd_dbg;
  reg [182:0] resid_in;
  reg [409:0] q_init;
  reg [7:0] bytes [0:215];
  reg [7:0] nxt [0:215];
  integer fd, k, r, c;
%(DECL)s
  integer qn [0:409];
  integer qb [0:409];
  integer qbit [0:409];
  integer rn [0:182];
  integer rb [0:182];
  integer rbit [0:182];
  integer pn [0:7];
  integer pb [0:7];
  integer pbit [0:7];
  reg [255*8:1] dump;

  nl6502_flat dut(.clk(clk), .rst(rst), .load(load), .q_init(q_init),
                  .din(din), .dout(dout), .oe(oe), .ab(ab), .we(we), .sync(sync),
`ifdef ZW
                  .zw_sel(zw_sel),
`endif
                  .clk0(clk0), .irq(irq), .nmi(nmi), .res(~rst), .rdy(rdy), .so(so),
                  .resid_in(resid_in), .q_dbg(q_dbg), .nd_dbg(nd_dbg));

  initial begin
    %(QTAB)s
    %(RTAB)s
    %(PTAB)s
    if (!$value$plusargs("dump=%%s", dump)) dump = "%(DUMP)s";
%(PRE)s
    din = 8'h00; resid_in = 183'b0;
    fd = $fopen(dump, "rb");
    if (fd == 0) begin $display("cannot open trace"); $finish; end
    for (k = 0; k < 216; k = k + 1) begin c = $fgetc(fd); bytes[k] = c[7:0]; end
%(SKIP)s
    begin : run
    while (%(LOOP)s) begin
      for (k = 0; k < 216; k = k + 1) begin c = $fgetc(fd); nxt[k] = (c < 0) ? 8'h00 : c[7:0]; end
      if (c < 0) disable run;
      for (k = 0; k < 8; k = k + 1) din[k] = (bytes[pb[k]] >> pbit[k]) & 1;
      for (k = 0; k < 410; k = k + 1) q_init[k] = (bytes[qb[k]] >> qbit[k]) & 1;
      for (k = 0; k < 183; k = k + 1) resid_in[k] = (bytes[rb[k]] >> rbit[k]) & 1;
      // load the golden state of record r
      load = 1; clk0 = ~clk0; clk = 1; #1 clk = 0; #1; load = 0; rst = 0; #1;
%(LDISP)s
      // one model clock edge: the outputs now belong to record r+1
      clk0 = ~clk0; clk = 1; #1 clk = 0; #1;
`ifdef ZW
      $display("R %%0d %%h %%h %%b %%0d", r + 1, nd_dbg, ab, zw_sel, %(FCEXPR)s);
`else
      $display("R %%0d %%h %%h", r + 1, nd_dbg, ab);
`endif
      for (k = 0; k < 216; k = k + 1) bytes[k] = nxt[k];
      r = r + 1;
    end
    end
    // one more edge with the reset pin low: the frame counter must clear
    rst = 1; #1;   // the pin must be stable before the clock edge
    clk0 = ~clk0; clk = 1; #1 clk = 0; #1;
`ifdef ZW
    $display("RESET %%0d", dut.zw_fc);
`endif
    $finish;
  end
endmodule
"""


def run(cmd, env=None):
    p = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, env=env)
    return p.returncode, p.stdout.decode('utf-8', 'replace')


def sh(cmd):
    rc, out = run(cmd)
    if rc:
        sys.exit('FAILED: %s\n%s' % (' '.join(cmd), out[-2000:]))
    return out


# ------------------------------------------------------------------ golden trace
def regen_trace(tmp):
    with open(tmp + '/zw_mem.bin', 'wb') as f:
        f.write(build_image())
    sh(['cc', '-O3', '-I../src/perfect6502', '-o', tmp + '/trace', 'trace.c',
        'netlist_sim_i.c', '../src/perfect6502/perfect6502.o', '-lm'])
    sh([tmp + '/trace', tmp + '/zw_mem.bin', '0', str(CYCLES), tmp + '/zw',
        str(2 * CYCLES + 1)])
    shutil.copy(tmp + '/zw.nodes', DUMP)
    print('wrote %s (%d records)' % (DUMP, 2 * CYCLES + 1))


# ------------------------------------------------------------------ checks
def check_baseline():
    """FEAT= must regenerate the committed RTL byte for byte."""
    git_rc, out = run(['git', 'show', 'HEAD:work/' + BASE_RTL])
    ref = out.encode('utf-8', 'surrogateescape') if git_rc == 0 else open(BASE_RTL, 'rb').read()
    env = dict(os.environ)
    env.pop('FEAT', None)
    env.pop('SEQ_OUT', None)
    rc, out = run([sys.executable, 'gen_seq.py'], env=env)
    if rc:
        return False, 'gen_seq.py failed: %s' % out[-300:]
    same = open(BASE_RTL, 'rb').read() == ref
    return same, 'vs %s' % ('git HEAD' if git_rc == 0 else 'the file on disk')


def check_rulers(tmp):
    """The two rulers of MEMORY.md §2, run against the FEAT=zw RTL."""
    sh(['iverilog', '-g2012', '-o', tmp + '/c.vvp', '-s', 'tb', 'gen/tb_cosim.v', ZW_RTL])
    free = re.search(r'cosim: half_cycles=(\d+) errors=(\d+)', sh(['vvp', tmp + '/c.vvp']))
    csvs = ['out/force_pair.csv', 'out/force_val.csv']
    backup = {f: open(f, 'rb').read() for f in csvs if os.path.exists(f)}
    try:
        sh(['iverilog', '-g2012', '-o', tmp + '/f.vvp', '-s', 'tb', 'gen/tb_force.v', ZW_RTL])
        forced = re.search(r'force: records=(\d+) latch_transitions=(\d+) errors=(\d+)',
                           sh(['vvp', tmp + '/f.vvp', '+dump=out/m2.nodes']))
        changed = [f for f in backup if open(f, 'rb').read() != backup[f]]
    finally:
        for f, data in backup.items():          # leave the tree as we found it
            open(f, 'wb').write(data)
    ok = (free and forced and int(free.group(2)) == WANT_FREE
          and int(forced.group(3)) == WANT_FORCED and not changed)
    msg = 'free %s (want %d), forced %s (want %d)%s' % (
        free.group(2) if free else '?', WANT_FREE, forced.group(3) if forced else '?',
        WANT_FORCED, '' if not changed else ', CHANGED: ' + ' '.join(changed))
    return ok, msg


def simulate(tmp, rtl, zw, dump=DUMP):
    exe = '%s/%s.vvp' % (tmp, 'zw' if zw else 'base')
    sh(['iverilog', '-g2012'] + (['-DZW'] if zw else [])
       + ['-o', exe, '-s', 'tb', TB, rtl])
    out = sh(['vvp', exe, '+dump=' + dump])
    recs = []
    for line in out.splitlines():
        if line.startswith('R '):
            f = line.split()
            recs.append({'k': int(f[1]), 'nd': f[2],
                         'ab': None if 'x' in f[3] else int(f[3], 16),
                         'sel': int(f[4]) if zw else None,
                         'fc': int(f[5]) if zw else None})
    return recs, out


def translate(a, fc):
    """Fenestra6502 address path, independent of the RTL: (SEL, RA)."""
    sel = (a >> 8) == 0 and not ((a >> 7) & (a >> 6) & 1)
    if not sel:
        return 0, a
    return 1, ((((fc + ((a >> 7) & 1)) & 0x1FF) << 7) | (a & 0x7F)) & 0xFFFF


# ------------------------------------------------------------------ flat core
# The synthesizable baseline (work/gen_flat.py) is the flat core: nl_cloud +
# nl_buf + the 410 latch array, with the address bus at the output.  FEAT=zw adds
# the block below to it; the block is the same text the core instantiates, so the
# gate can check it twice: once against the behavioural model over the whole
# trace, once inside the core over a short window.
FLAT_SKIP = """    for (r = 0; r < start; r = r + 1) begin
      for (k = 0; k < 216; k = k + 1) begin c = $fgetc(fd); bytes[k] = c[7:0]; end
    end
    // warm up: the 13 loop registers are not part of q_init, so the cloud needs a
    // few load edges before every node is defined.  load freezes the feature
    // state (SPEC.md §9.1), so this cannot move the frame counter.
    for (k = 0; k < 8; k = k + 1) din[k] = (bytes[pb[k]] >> pbit[k]) & 1;
    for (k = 0; k < 410; k = k + 1) q_init[k] = (bytes[qb[k]] >> qbit[k]) & 1;
    for (k = 0; k < 183; k = k + 1) resid_in[k] = (bytes[rb[k]] >> rbit[k]) & 1;
    for (k = 0; k < 4; k = k + 1) begin load = 1; clk0 = ~clk0; clk = 1; #1 clk = 0; #1; end
    load = 0; rst = 0; #1;"""

BLOCK_TB_TEMPLATE = """// generated by zw_gate.py -- FEAT=zw block taken verbatim from %(SRC)s
// iverilog -g2012 -o /tmp/zw/b.vvp -s tb gen/tb_zw_block.v && vvp /tmp/zw/b.vvp
`timescale 1ns/1ps
module zw_block(input clk, input load, input res, input [15:0] nd_ab,
                input nd_jsr, input nd_rts, output [15:0] ab, output zw_sel);
  wire [1724:0] nd;
%(DRV)s
%(BLOCK)s
endmodule
module tb;
  reg clk = 0, load = 0, res = 1;
  reg [15:0] nd_ab = 16'h0000;
  reg nd_jsr = 1'b0, nd_rts = 1'b0;
  wire [15:0] ab;
  wire zw_sel;
  zw_block dut(.clk(clk), .load(load), .res(res), .nd_ab(nd_ab), .nd_jsr(nd_jsr),
               .nd_rts(nd_rts), .ab(ab), .zw_sel(zw_sel));
  initial begin
    #1;   // let the register initial values settle before the first clock edge
%(STEPS)s
    $finish;
  end
endmodule
"""


def gen_flat_zw():
    """FEAT=zw for the synthesizable baseline, ASIC and FPGA flavour."""
    rc, out = run([sys.executable, 'gen_flat.py'],
                  env=dict(os.environ, FEAT='zw', OUT_SUFFIX='_zw'))
    if rc:
        sys.exit('gen_flat.py (FEAT=zw) failed: %s' % out[-300:])
    for f in (FLAT_ZW, FPGA_ZW):
        if 'FEAT_ZW' not in open(f).read():
            sys.exit('%s has no FEAT_ZW block' % f)


def check_flat_baseline():
    """FEAT= must regenerate the flat core (both flavours) byte for byte."""
    env = dict(os.environ)
    env.pop('FEAT', None)
    env.pop('OUT_SUFFIX', None)
    rc, out = run([sys.executable, 'gen_flat.py'], env=env)
    if rc:
        return False, 'gen_flat.py failed: %s' % out[-300:]
    bad = []
    for f in (FLAT_BASE, FPGA_BASE, RESID_BASE):
        git_rc, ref = run(['git', 'show', 'HEAD:work/' + f])
        if git_rc == 0 and open(f, 'rb').read() != ref.encode('utf-8', 'surrogateescape'):
            bad.append(f)
    return not bad, 'vs git HEAD: %s' % ('3/3 identical' if not bad
                                        else 'CHANGED ' + ' '.join(bad))


def extract_block(path=FLAT_ZW):
    """the FEAT_ZW block exactly as emitted into the flat core"""
    lines = open(path).read().splitlines()
    i = next(k for k, l in enumerate(lines) if l.startswith('  // ---- FEAT_ZW'))
    j = next(k for k in range(i, len(lines)) if lines[k].startswith('  assign ab = '))
    return '\n'.join(lines[i:j + 1])


def check_wiring(ab_nodes, jsr, rts):
    """the block must read the netlist's own address nodes and decode lines, add
    the zw_sel port, and leave every node driver line alone"""
    src, base = open(FLAT_ZW).read(), open(FLAT_BASE).read()
    want_a = '{%s}' % ', '.join('nd[%d]' % ab_nodes[i] for i in range(15, -1, -1))
    drv = lambda s: sorted(l.strip() for l in s.splitlines()
                           if re.match(r'\s*assign nd\[\d+\] =', l))
    ok = ('output zw_sel' in src.split(');')[0]
          and ('wire [15:0] zw_a = %s;' % want_a) in src
          and ('(nd[%d] & ~zw_jsr_d)' % jsr) in src
          and ('(nd[%d] & ~zw_rts_d)' % rts) in src
          and 'if (!load)' in src and 'zw_fc <= zw_fc_n;' in src
          and drv(src) == drv(base))
    return ok, '%d node driver lines unchanged, zw_a = the netlist ab nodes, decode %d/%d' % (
        len(drv(base)), jsr, rts)


def nd_bits(nd, nodes):
    """bits of the given nodes out of a %h dump; None where the node is undefined"""
    out = []
    for n in nodes:
        ch = nd[len(nd) - 1 - (n >> 2)].lower()
        out.append(None if ch in 'xz' else (int(ch, 16) >> (n & 3)) & 1)
    return out


def block_simulate(tmp, block, ab_nodes, jsr, rts, steps):
    """steps: the stimulus, built by edge() / set_inputs() / show() below"""
    drv = '\n'.join('  assign nd[%d] = nd_ab[%d];' % (ab_nodes[i], i) for i in range(16))
    drv += '\n  assign nd[%d] = nd_jsr;\n  assign nd[%d] = nd_rts;' % (jsr, rts)
    with open(BLOCK_TB, 'w') as f:
        f.write(BLOCK_TB_TEMPLATE % {'SRC': FLAT_ZW, 'DRV': drv, 'BLOCK': block,
                                     'STEPS': '\n'.join(steps)})
    exe = tmp + '/block.vvp'
    sh(['iverilog', '-g2012', '-o', exe, '-s', 'tb', BLOCK_TB])
    out = sh(['vvp', exe])
    recs = []
    for line in out.splitlines():
        if line.startswith('R '):
            f = line.split()
            recs.append({'k': int(f[1]),
                         'ab': None if 'x' in f[2].lower() else int(f[2], 16),
                         'sel': int(f[3]) if f[3] in '01' else None,
                         'fc': None if 'x' in f[4] else int(f[4])})
    return recs


def edge(v, load=False):
    """v = (ab, jsr, rts) presented before a clock edge; the #1 in set_inputs lets
    the combinational next state settle before the edge samples it"""
    return set_inputs(v) + " load = 1'b%d; clk = 1; #1 clk = 0; #1;" % (1 if load else 0)


def set_inputs(v):
    return "    nd_ab = 16'h%04x; nd_jsr = 1'b%d; nd_rts = 1'b%d; #1;" % v


def show(label, expr='dut.zw_fc_n'):
    return '    $display("R %%0d %%h %%b %%0d", %d, ab, zw_sel, %s);' % (label, expr)


def model_steps(seq, labels):
    """one clock edge per half cycle, exactly what the behavioural model does at
    its output stage: the register consumes record k, the output then applies the
    edge detect of record k+1"""
    steps = []
    for k in range(len(seq) - 1):
        steps += [edge(seq[k]), set_inputs(seq[k + 1]), show(labels[k + 1])]
    return steps


def core_steps(pairs):
    """one flat-core iteration per record: load edge (feature state frozen), real
    edge, then the outputs are read with the new record"""
    steps = []
    for label, pre, post in pairs:
        steps += [edge(pre, True), edge(pre), set_inputs(post), show(label)]
    return steps


def check_block_vs_model(tmp, block, ab_nodes, jsr, rts, zw):
    """the emitted block, clocked once per half cycle with the behavioural model's
    own nodes, must reproduce the model's fc / zw_sel / ab record for record"""
    nodes = [ab_nodes[i] for i in range(16)] + [jsr, rts]
    seq = []
    for z in zw:
        b = nd_bits(z['nd'], nodes)
        if None in b:
            return False, 'model record %d has undefined nodes' % z['k']
        seq.append((sum(x << i for i, x in enumerate(b[:16])), b[16], b[17]))
    got = block_simulate(tmp, block, ab_nodes, jsr, rts,
                         model_steps(seq, [z['k'] for z in zw]))
    bad = [r['k'] for r, z in zip(got, zw[1:])
           if (r['fc'], r['sel'], r['ab']) != (z['fc'], z['sel'], z['ab'])]
    return (not bad and len(got) == len(zw) - 1,
            '%d/%d records identical to %s%s' % (
                len(got) - len(bad), len(got), ZW_RTL,
                '' if not bad else ', MISMATCH at records %s' % bad[:8]))


def check_block_freeze(tmp, block, ab_nodes, jsr, rts):
    """a load edge must not move the feature state (SPEC.md §9.1)"""
    pre = (0, 1, 0)                      # op-T5-jsr high: a real edge would count it
    got = block_simulate(tmp, block, ab_nodes, jsr, rts,
                         [edge(pre, True), show(1, 'dut.zw_fc'),
                          edge(pre), show(2, 'dut.zw_fc')])
    ok = got[0]['fc'] == 0 and got[1]['fc'] == 1
    return ok, 'fc %s after a load edge, %s after a real one' % (got[0]['fc'], got[1]['fc'])


def simulate_flat(tmp, zw, start, n, dump=DUMP):
    """teacher-forced window of the flat core (the synthesizable baseline)"""
    exe = tmp + '/flat.vvp'
    sh(['iverilog', '-g2012'] + (['-DZW'] if zw else [])
       + ['-o', exe, '-s', 'tb', FLAT_TB, FLAT_ZW if zw else FLAT_BASE,
          'gen/nl_cloud.v', 'gen/nl_buf.v', 'gen/nl6502_synth_ff.v'])
    out = sh(['vvp', exe, '+dump=' + dump, '+start=%d' % start, '+n=%d' % n])
    recs = {}
    for line in out.splitlines():
        f = line.split()
        if line.startswith('L '):
            recs.setdefault(int(f[1]), {})['l'] = f[2]
        elif line.startswith('R '):
            recs.setdefault(int(f[1]), {}).update(
                nd=f[2], ab=None if 'x' in f[3].lower() else int(f[3], 16),
                sel=int(f[4]) if f[4] in '01' else None,
                fc=None if 'x' in f[5] else int(f[5]))
    reset = re.search(r'^RESET (\d+)$', out, re.M)
    return recs, (int(reset.group(1)) if reset else None)


def check_flat_window(tmp, block, ab_nodes, jsr, rts):
    """the block as instantiated in the flat core must behave like the extracted
    block and follow the mapping formula, on a window around the first JSR"""
    start, n = WINDOW
    recs, reset = simulate_flat(tmp, True, start, n)
    nodes = [ab_nodes[i] for i in range(16)] + [jsr, rts]
    pairs, exp, fc, pj, pr, bad = [], {}, 0, 0, 0, []
    for r in range(start, start + n):
        cur, nxt = recs.get(r, {}), recs.get(r + 1, {})
        if 'l' not in cur or 'nd' not in nxt:
            return False, 'record %d missing from the run' % r
        lb, rb = nd_bits(cur['l'], nodes), nd_bits(nxt['nd'], nodes)
        if None in lb or None in rb:
            return False, ('record %d has undefined nodes in the flat core '
                           '(window %d+%d)' % (r, start, n))
        la = sum(x << i for i, x in enumerate(lb[:16]))
        ra = sum(x << i for i, x in enumerate(rb[:16]))
        # the register consumes the loaded record, the output then applies the
        # edge detect of the new one
        if lb[16] and not pj:
            fc = (fc + 1) & 0xFF
        elif lb[17] and not pr:
            fc = (fc - 1) & 0xFF
        pj, pr = lb[16], lb[17]
        eff = fc
        if rb[16] and not pj:
            eff = (fc + 1) & 0xFF
        elif rb[17] and not pr:
            eff = (fc - 1) & 0xFF
        exp[r + 1] = (eff,) + translate(ra, eff)
        pairs.append((r + 1, (la, lb[16], lb[17]), (ra, rb[16], rb[17])))
    got = block_simulate(tmp, block, ab_nodes, jsr, rts, core_steps(pairs))
    for r in got:
        want = exp[r['k']]
        if (r['fc'], r['sel'], r['ab']) != want:
            bad.append(r['k'])
        core = recs[r['k']]
        if (core['fc'], core['sel'], core['ab']) != want:
            bad.append(-r['k'])
    moved = exp[start + n][0] != 0
    ok = (not bad and len(got) == n and reset == 0 and moved)
    return ok, ('records %d-%d: core and block agree with the formula%s, '
                'fc %d -> %d, res low -> %s' % (
                    start + 1, start + n, '' if not bad else ' EXCEPT %s' % sorted(bad)[:8],
                    exp[start + 1][0], exp[start + n][0], reset))


def main():
    if not os.path.exists(FLAT):
        sys.exit('run this from work/ (no %s here)' % FLAT)
    tmp = tempfile.mkdtemp(prefix='zw_gate_')
    if '--trace' in sys.argv:
        regen_trace(tmp)
    if not os.path.exists(DUMP):
        sys.exit('%s is missing: run "python3 zw_gate.py --trace" (needs src/perfect6502)' % DUMP)

    qn, rn, pn, ab_nodes, names = netlist_maps()
    jsr_n, rts_n = names['op-T5-jsr'], names['op-T5-rts']
    tb_keys = {'QTAB': table('q', qn), 'RTAB': table('r', rn), 'PTAB': table1('p', pn),
               'DUMP': DUMP, 'DECL': '', 'PRE': '', 'SKIP': '    r = 0;', 'LOOP': '1',
               'LDISP': '', 'FCEXPR': 'dut.zw_fc'}
    with open(TB, 'w') as f:
        f.write(TB_TEMPLATE % tb_keys)
    flat_keys = dict(tb_keys, DECL='  integer start, n;',
                     PRE='    if (!$value$plusargs("start=%d", start)) start = 0;\n'
                         '    if (!$value$plusargs("n=%d", n)) n = 1000000;',
                     SKIP=FLAT_SKIP, LOOP='r < start + n',
                     LDISP='      $display("L %0d %h", r, nd_dbg);',
                     FCEXPR='dut.zw_fc_n')
    with open(FLAT_TB, 'w') as f:
        f.write(TB_TEMPLATE % flat_keys)
    rc, out = run([sys.executable, 'gen_seq.py'],
                  env=dict(os.environ, FEAT='zw', SEQ_OUT=ZW_RTL))
    if rc:
        sys.exit('gen_seq.py (FEAT=zw) failed: %s' % out[-300:])
    if 'FEAT_ZW = 1' not in open(ZW_RTL).read():
        sys.exit('%s has no FEAT_ZW switch' % ZW_RTL)

    data = open(DUMP, 'rb').read()
    gold = [data[i:i + 216] for i in range(0, len(data) - 215, 216)]

    def gbit(rec, n):
        return (rec[n >> 3] >> (n & 7)) & 1

    def gab(rec):
        return sum(gbit(rec, ab_nodes[b]) << b for b in range(16))

    base, _ = simulate(tmp, BASE_RTL, False)
    zw, _ = simulate(tmp, ZW_RTL, True)
    n = len(zw)
    results = []

    ok, msg = check_baseline()
    results.append(('baseline byte-identical', ok, msg))
    ok, msg = check_rulers(tmp)
    results.append(('rulers with FEAT=zw', ok, msg))

    same = sum(1 for k in range(n) if base[k]['nd'] == zw[k]['nd'])
    results.append(('netlist nodes untouched', same == n, '%d/%d records identical' % (same, n)))

    # frame counter: +1 on every rising edge of op-T5-jsr, -1 on op-T5-rts.  The
    # expected count comes from the model's own decode lines (that is what the
    # feature sees); the golden lines say how many instructions there are and
    # where.  The model is allowed to be one half cycle off: the baseline's
    # teacher-forced next state is 94% exact, and a shifted T5 still gives one pulse.
    def ndbit(rec, node):
        return 0 if 'x' in rec['nd'] else (int(rec['nd'], 16) >> node) & 1

    def pulses(lines):
        out, prev = [], 0
        for k, v in enumerate(lines):
            if v and not prev:
                out.append(k + 1)             # record number of the pulse start
            prev = v
        return out

    gold_j = [gbit(gold[k], jsr_n) for k in range(1, len(gold))]
    gold_r = [gbit(gold[k], rts_n) for k in range(1, len(gold))]
    mod_j = [ndbit(z, jsr_n) for z in zw]
    mod_r = [ndbit(z, rts_n) for z in zw]
    fc, exp, pj, pr = 0, [], 0, 0
    for k in range(n):
        if mod_j[k] and not pj:
            fc = (fc + 1) & 0xFF
        elif mod_r[k] and not pr:
            fc = (fc - 1) & 0xFF
        pj, pr = mod_j[k], mod_r[k]
        exp.append(fc)
    bad = [k + 1 for k in range(n) if zw[k]['fc'] != exp[k]]
    gj, gr, mj, mr = (pulses(x) for x in (gold_j, gold_r, mod_j, mod_r))
    shift = [abs(a - b) for a, b in zip(mj, gj)] + [abs(a - b) for a, b in zip(mr, gr)]
    worst = max(shift) if shift else 0
    ok = (not bad and n == len(gold_j) and len(mj) == len(gj) and len(mr) == len(gr)
          and worst <= 1 and zw[-1]['fc'] == 0)
    results.append(('frame counter', ok,
                    'golden %d JSR / %d RTS, model %d / %d pulses, max shift %d half cycle(s), '
                    'final fc=%d%s' % (len(gj), len(gr), len(mj), len(mr), worst, zw[-1]['fc'],
                                       '' if not bad else ', MISMATCH at records %s' % bad[:8])))

    # address mapping: against the model's own ab nodes, and against the golden
    # address wherever the model reproduces it
    def nd_int(rec):
        return None if 'x' in rec['nd'] else int(rec['nd'], 16)

    def rab(nd):
        return sum((nd >> ab_nodes[b] & 1) << b for b in range(16))

    formula_bad, on_gold, in_window, gold_bad = [], 0, 0, 0
    for k in range(n):
        nd = nd_int(zw[k])
        if nd is None or zw[k]['ab'] is None:
            formula_bad.append(k + 1)
            continue
        raw = rab(nd)
        if (zw[k]['sel'], zw[k]['ab']) != translate(raw, zw[k]['fc']):
            formula_bad.append(k + 1)
        g = gab(gold[k + 1])
        if raw == g:
            on_gold += 1
            in_window += 1 if g < 0xC0 else 0
        else:
            gold_bad += 1
    results.append(('address mapping', not formula_bad and in_window > 0,
                    '%d/%d records follow the formula, %d on the golden address '
                    '(%d inside the window), %d records where the model ab != golden'
                    % (n - len(formula_bad), n, on_gold, in_window, gold_bad)))

    # reset pin: cut the trace inside the nested calls (fc != 0 there), then run
    # one more edge with res low
    cut = 100
    cutdump = tmp + '/cut.nodes'
    with open(cutdump, 'wb') as f:
        f.write(b''.join(gold[:cut + 1]))
    cutrecs, cutout = simulate(tmp, ZW_RTL, True, cutdump)
    want = sum(1 for s in gj if s <= cut) - sum(1 for s in gr if s <= cut)
    after = re.search(r'^RESET (\d+)$', cutout, re.M)
    got_cut = cutrecs[-1]['fc'] if cutrecs else None
    ok = (want != 0 and got_cut == want and after and int(after.group(1)) == 0)
    results.append(('reset pin', ok, 'fc %s -> %s at record %d (want %d -> 0)' % (
        got_cut, after.group(1) if after else '?', cut, want)))

    # ---- synthesizable baseline: the flat core (work/gen_flat.py)
    gen_flat_zw()
    block = extract_block(FLAT_ZW)
    ok, msg = check_flat_baseline()
    results.append(('flat baseline byte-identical', ok, msg))
    ok, msg = check_wiring(ab_nodes, jsr_n, rts_n)
    results.append(('flat wiring', ok, msg))
    ok, msg = check_block_vs_model(tmp, block, ab_nodes, jsr_n, rts_n, zw)
    results.append(('flat block == behavioural model', ok, msg))
    ok, msg = check_block_freeze(tmp, block, ab_nodes, jsr_n, rts_n)
    results.append(('flat load freeze', ok, msg))
    ok, msg = check_flat_window(tmp, block, ab_nodes, jsr_n, rts_n)
    results.append(('flat core window', ok, msg))

    width = max(len(t) for t, _o, _m in results)
    print('zw gate: %s, %d records, op-T5-jsr=%d op-T5-rts=%d'
          % (DUMP, len(gold), jsr_n, rts_n))
    allok = True
    for title, ok, msg in results:
        allok &= bool(ok)
        print('  [%s] %-*s %s  %s' % ('PASS' if ok else 'FAIL', width, title,
                                      '.' * (width - len(title) + 2), msg))
    shutil.rmtree(tmp, ignore_errors=True)
    sys.exit(0 if allok else 1)


if __name__ == '__main__':
    main()
