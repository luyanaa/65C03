#!/usr/bin/env python3
"""RDY-aware pad-level co-simulation testbench.

A copy of gen_cosim_tb.py (same compare list, same seeding, same memory model,
same clocking) with exactly **one** behavioural change:

    rdy  <-  node 89 of the golden record for that half cycle

gen_cosim_tb.py ties `rdy = 1` for the whole run.  Here the value that the
switch-level netlist had on the RDY pad when it produced that record is driven
into the RTL core instead, so the RTL is asked the same question the netlist
answered.  Nothing else changes:

  * q_init / load is seeded from record 0 (the post-reset record),
  * `resid_in` is read from the golden record (the 183 unmodelled residue
    nodes -- still the only crutch, exactly as in gen_cosim_tb.py),
  * the memory model lives on the db pads (`if (we) din = mem[ab]; else
    mem[ab] = dout;`, evaluated before the clock edge),
  * one clk0 toggle + one clk pulse per half cycle (`clk0 = ~clk0; #1 clk = 1;
    #1 clk = 0; #1;`), the same 1527-node compare list, the same
    `errors` / `nodes_with_errors` report.

Why node 89 of the *record being compared* is the right phase: trace_rdy.c
drives RDY before `step(s)` and dumps record `s+1` after it, so record `s+1`
is the only record that carries the RDY level that was in force during step
`s` -- the step the model is about to reproduce.  Feeding the value from the
current record is therefore teacher forcing on the RDY pin, not a delay.

Memory image: the traces were produced by trace_rdy.c's built-in program
(`-` image): 64K of $EA, $10=$33, $11=$00, the 9-byte loop at $4000 and the
reset vector $4000.  AllSuiteA (gen/cosim_mem.hex, used by gen_cosim_tb.py)
would be the wrong RAM for these traces, so this generator writes the matching
image to gen/rdy_mem.hex.  Verified against the traces themselves: replaying
every recorded write through a copy of that image reproduces all recorded read
data (0 mismatches over 10 traces x 400 half cycles, 1622 reads).

usage (from work/):
    python3 gen_rdy_cosim_tb.py [-o gen/tb_rdy_cosim.v] [--mem gen/rdy_mem.hex]

build + run (the ten RDY traces):
    iverilog -g2012 -o /tmp/x.vvp -s tb gen/tb_rdy_cosim.v \\
        gen/nl6502_flat.v gen/nl_cloud.v gen/nl_buf.v gen/nl6502_synth_ff.v
    vvp /tmp/x.vvp +dump=out/trace_rdy_base.nodes +max=80 +rtl=/tmp/base.rtl

plusargs
    +dump=<path>   golden .nodes file            (default out/trace_rdy_base.nodes)
    +mem=<path>    memory image, $readmemh       (default gen/rdy_mem.hex)
    +max=<n>       compare at most n records, 0 = to EOF      (default 0)
    +tie=1 / 0     tie rdy high / low instead of driving it from the trace
                   (controls: proves whether the RTL listens to rdy at all)
    +rtl=<path>    per-half-cycle dump of the RTL, one line per half cycle:
                   `h clk_before rdy_in rw sync errors_this_half`
                   followed by the 16 address-bus bits and the 410 latch bits,
                   one character each, for work/analyze_rdy_cosim.py.  Every
                   field is a single-bit or small-integer read: Icarus 12.0
                   mis-reports a 1725/1728-bit %h (or a variable part-select
                   of one) as X where the individual bits read 0/1, which was
                   verified with a one-record run before switching to this
                   format.
"""
import csv
import os
import re
import sys

NODES = 1725
RDY = 89          # src/perfect6502/netlist_6502.h: rdy = 89  (pad, pull-up)


def mem_image():
    """trace_rdy.c's image for the `-` (built-in program) case."""
    prog = bytes([0xA5, 0x10, 0x85, 0x11, 0xE6, 0x10, 0x4C, 0x00, 0x40])
    mem = bytearray(b'\xEA' * 65536)
    mem[0x10] = 0x33
    mem[0x11] = 0x00
    mem[0x4000:0x4000 + len(prog)] = prog
    mem[0xFFFC] = 0x00
    mem[0xFFFD] = 0x40
    return mem


def main():
    args = sys.argv[1:]
    gendir = 'gen'
    tbpath = gendir + '/tb_rdy_cosim.v'
    mempath = gendir + '/rdy_mem.hex'
    i = 0
    while i < len(args):
        if args[i] == '-o':
            tbpath = args[i + 1]
            i += 2
        elif args[i] == '--mem':
            mempath = args[i + 1]
            i += 2
        else:
            sys.exit('unknown argument %r' % args[i])

    ids = {'in': {}, 'out': {}}
    for r in csv.DictReader(open(gendir + '/map_synth.csv')):
        ids[r['dir']][int(r['index'])] = int(r['node'])
    flat = list(csv.DictReader(open(gendir + '/flat_residual.csv')))
    resid = [int(r['node']) for r in flat if r['owner'] == 'resid'
             and int(r['node']) not in (558, 657)]
    name = {int(r['node']): r['name'] for r in flat}

    # which nodes the RTL produces: latches + cloud + buf + pads
    produced = set()
    for r in csv.DictReader(open(gendir + '/map_buf.csv')):
        if r['dir'] == 'out':
            produced.add(int(r['node']))
    src = open(gendir + '/nl_cloud.v').read()
    for m in re.finditer(r'assign co\[\d+\] = n\[(\d+)\];', src):
        produced.add(int(m.group(1)))
    produced |= set(ids['out'].values())
    produced -= set(resid)
    compare = sorted(produced)
    print('compare nodes: %d, residual (driven from golden): %d' % (len(compare), len(resid)))

    mem = mem_image()
    with open(mempath, 'w') as f:
        for b in mem:
            f.write('%02x\n' % b)
    print('wrote %s (%d bytes, trace_rdy.c built-in program at $4000)' % (mempath, len(mem)))

    q = ids['out']
    watch = [RDY, 248, 958, 710, 421, 539, 1156]      # rdy, notRdy0, n_958, cp1, clk2out, sync, r/w

    with open(tbpath, 'w') as f:
        f.write('`timescale 1ns/1ps\nmodule tb;\n')
        f.write('  reg clk = 0, rst = 1, clk0 = 1;\n')
        f.write('  reg irq = 1, nmi = 1, rdy = 1, so = 0;\n')
        f.write('  reg [7:0] din;\n  wire [7:0] dout, oe;\n  wire [15:0] ab;\n  wire we, sync;\n')
        f.write('  wire [409:0] q_dbg;\n')
        f.write('  reg [%d:0] resid_in;\n' % (len(resid) - 1))
        f.write('  reg [7:0] mem [0:65535];\n')
        f.write('  reg [7:0] bytes [0:215];\n')
        f.write('  reg [7:0] gold [0:215];\n')
        f.write('  reg [255*8:1] fname;\n')
        f.write('  reg [255*8:1] mname;\n')
        f.write('  reg [255*8:1] rname;\n')
        f.write('  integer fd, fdr, b, c, h, clkb, errors, badnode, done, maxrec, tie, tiev, ncmp, e0;\n')
        f.write('  integer nerr[0:1724];\n')
        f.write('  integer nb, np, kk, i;\n')
        f.write('  integer werr[0:%d];\n' % (len(watch) - 1))
        f.write('  wire [1724:0] nd_dbg;\n')
        f.write('  reg load = 0;\n  reg [409:0] q_init;\n')
        f.write('  nl6502_flat dut(.clk(clk), .rst(rst), .load(load), .q_init(q_init),\n'
                '                  .din(din), .dout(dout), .oe(oe), .ab(ab), .we(we), .sync(sync),\n'
                '                  .clk0(clk0), .irq(irq), .nmi(nmi), .res(~rst), .rdy(rdy), .so(so),\n'
                '                  .resid_in(resid_in), .q_dbg(q_dbg), .nd_dbg(nd_dbg));\n')
        f.write('  initial begin\n')
        f.write('    if (!$value$plusargs("dump=%s", fname)) fname = "out/trace_rdy_base.nodes";\n')
        f.write('    if (!$value$plusargs("mem=%%s", mname)) mname = "%s";\n' % mempath)
        f.write('    if (!$value$plusargs("max=%d", maxrec)) maxrec = 0;\n')
        f.write('    if (!$value$plusargs("tie=%d", tie)) tie = -1;\n')
        f.write('    if (!$value$plusargs("rtl=%s", rname)) rname = "";\n')
        f.write('    $readmemh(mname, mem);\n')
        f.write('    fd = $fopen(fname, "rb");\n')
        f.write('    if (rname != "") fdr = $fopen(rname, "w");\n')
        f.write('    for (b = 0; b < 216; b = b + 1) begin c = $fgetc(fd); gold[b] = c[7:0]; end\n')
        f.write('    errors = 0; badnode = -1; h = 0; ncmp = 0;\n')
        f.write('    for (i = 0; i < 1725; i = i + 1) nerr[i] = 0;\n')
        f.write('    for (i = 0; i < %d; i = i + 1) werr[i] = 0;\n' % len(watch))
        f.write('    q_init = {%s};\n'
                % ', '.join('gold[%d][%d]' % (nd >> 3, nd & 7) for nd in reversed(sorted(q.values()))))
        f.write('    load = 1; clk = 1; #1 clk = 0; #1; load = 0;\n')
        f.write('    rst = 0; din = 8\'h00;\n')
        f.write('    $display("cosim_rdy: dump=%0s max=%0d tie=%0d", fname, maxrec, tie);\n')

        f.write('    done = 0;\n')
        f.write('    while (!done && (maxrec == 0 || h < maxrec)) begin\n')
        # next golden record
        f.write('      for (b = 0; b < 216; b = b + 1)\n')
        f.write('        if (!done) begin c = $fgetc(fd); if (c < 0) done = 1; else bytes[b] = c[7:0]; end\n')
        f.write('      if (!done) begin\n')
        f.write('        h = h + 1;\n')
        # memory model + stimulus (identical to gen_cosim_tb.py)
        f.write('        if (we) din = mem[ab]; else mem[ab] = dout;\n')
        f.write('        resid_in = {%s};\n'
                % ', '.join('bytes[%d][%d]' % (nd >> 3, nd & 7) for nd in reversed(resid)))
        # THE ONE CHANGE: rdy from node 89 of this record (or a tie-off control)
        f.write('        if (tie == 1) rdy = 1\'b1; else if (tie == 0) rdy = 1\'b0;\n'
                '        else rdy = bytes[%d][%d];\n' % (RDY >> 3, RDY & 7))
        f.write('        clkb = clk0;\n')
        f.write('        clk0 = ~clk0; #1 clk = 1; #1 clk = 0; #1;\n')
        # RTL record dump for the offline analysis
        f.write('        e0 = errors;\n')
        # compare (identical to gen_cosim_tb.py)
        f.write('        for (b = 0; b < 216; b = b + 1) gold[b] = bytes[b];\n')
        for nd in compare:
            f.write('        ncmp = ncmp + 1;\n')
            f.write('        if (nd_dbg[%d] !== gold[%d][%d]) begin\n'
                    '          nerr[%d] = nerr[%d] + 1;\n'
                    '          errors = errors + 1; if (badnode < 0) begin badnode = %d; $display("  first mismatch node %s (%d) at half cycle %%0d", h); end\n'
                    '        end\n' % (nd, nd >> 3, nd & 7, nd, nd, nd, name.get(nd, ''), nd))
        for k, nd in enumerate(watch):
            f.write('        if (nd_dbg[%d] !== gold[%d][%d]) werr[%d] = werr[%d] + 1;\n'
                    % (nd, nd >> 3, nd & 7, k, k))
        # scalar-only per-half-cycle dump for the offline analysis: every field
        # is a single-bit or small-integer read.  (Icarus 12.0 mis-reports very
        # wide vectors -- a 1725/1728-bit %h or variable part-select comes back
        # with X in places where the individual bits read 0/1 -- so the record
        # is printed bit by bit, which agrees with the golden record.)
        # Icarus caps a string literal at ~1 kbyte, so print in chunks of 64 bits
        def dump_call(fmt, args):
            f.write('        if (rname != "") $fwrite(fdr, "' + fmt + '", '
                    + ', '.join(args) + ');\n')
        f.write('        if (rname != "") begin\n')
        f.write('          $fwrite(fdr, "%0d %0d %0d %0d %0d %0d ", h, clkb, rdy, we, sync, (errors-e0));\n')
        dump_call('%b' * 16 + ' ', ['ab[%d]' % i for i in range(16)])
        for lo in range(0, 410, 64):
            hi = min(lo + 64, 410)
            dump_call('%b' * (hi - lo), ['q_dbg[%d]' % i for i in range(lo, hi)])
        f.write('          $fwrite(fdr, "\\n");\n')
        f.write('        end\n')
        f.write('      end\n    end\n')
        f.write('    $display("cosim: half_cycles=%0d errors=%0d first_bad_node=%0d compares=%0d", h, errors, badnode, ncmp);\n')
        f.write('    nb = 0;\n')
        f.write('    for (kk = 0; kk < 1725; kk = kk + 1) if (nerr[kk] != 0) nb = nb + 1;\n')
        f.write('    $display("cosim: nodes_with_errors=%0d of 1725", nb);\n')
        wlabels = ['rdy89', 'notRdy0_248', 'n958', 'cp1_710', 'clk2out_421', 'sync539', 'rw1156']
        wfmt = ' '.join('%s=%%0d' % l for l in wlabels)
        wargs = ', '.join('werr[%d]' % k for k in range(len(watch)))
        f.write('    $display("cosim: watch ' + wfmt + '", ' + wargs + ');\n')
        f.write('    np = 0;\n')
        f.write('    for (kk = 0; kk < 1725; kk = kk + 1)\n')
        f.write('      if (nerr[kk] != 0 && np < 25) begin np = np + 1;\n')
        f.write('        $display("  node %0d %s errs=%0d", kk, "", nerr[kk]); end\n')
        f.write('    if (rname != "") $fclose(fdr);\n')
        f.write('    $finish;\n  end\n')
        f.write('endmodule\n')
    print('wrote %s' % tbpath)


if __name__ == '__main__':
    main()
