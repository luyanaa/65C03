#!/usr/bin/env python3
"""Pad-level co-simulation testbench: drive the flat RTL core with *only* the
pad stimulus + a memory model, and compare every modelled node against the
golden switch-level dump, half cycle by half cycle.

    golden   : out/m1.nodes  (one 1725-bit record per half cycle, from trace_m)
    stimulus : clk0 toggles, res/irq/nmi/rdy/so held, memory on the db pads
    boundary : resid_in is read from the golden record (the 183 extracted
               residue nodes) -- this is the *only* crutch, everything else is
               computed by the RTL

Emits gen/tb_cosim.v (+ gen/cosim_map.csv with the compare list).
"""
import csv
import re
import sys


def main():
    dump = sys.argv[1] if len(sys.argv) > 1 else 'out/m1.nodes'
    gendir = 'gen'
    NODES = 1725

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

    # memory image: AllSuiteA.bin at $4000, reset vector $4000
    with open('gen/cosim_mem.hex', 'w') as f:
        data = open('../src/FPGA-netlist-tools/6502-test-code/AllSuiteA.bin', 'rb').read()
        mem = bytearray(65536)
        mem[0x4000:0x4000 + len(data)] = data
        mem[0xFFFC] = 0x00
        mem[0xFFFD] = 0x40
        for b in mem:
            f.write('%02x\n' % b)
    print('wrote gen/cosim_mem.hex')

    with open(gendir + '/cosim_map.csv', 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['node', 'name', 'role'])
        for nd in compare:
            w.writerow([nd, name.get(nd, ''), 'compare'])
        for nd in resid:
            w.writerow([nd, name.get(nd, ''), 'resid'])

    q = ids['out']
    with open(gendir + '/tb_cosim.v', 'w') as f:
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
        f.write('  integer fd, b, c, h, errors, badnode, done;\n')
        f.write('  wire [1724:0] nd_dbg;\n')
        f.write('  reg load = 0;\n  reg [409:0] q_init;\n')
        f.write('  nl6502_flat dut(.clk(clk), .rst(rst), .load(load), .q_init(q_init),\n'
                '                  .din(din), .dout(dout), .oe(oe), .ab(ab), .we(we), .sync(sync),\n'
                '                  .clk0(clk0), .irq(irq), .nmi(nmi), .res(~rst), .rdy(rdy), .so(so),\n'
                '                  .resid_in(resid_in), .q_dbg(q_dbg), .nd_dbg(nd_dbg));\n')
        f.write('  initial begin\n')
        f.write('    if (!$value$plusargs("dump=%%s", fname)) fname = "%s";\n' % dump)
        f.write('    $readmemh("gen/cosim_mem.hex", mem);\n')
        f.write('    fd = $fopen(fname, "rb");\n')
        f.write('    for (b = 0; b < 216; b = b + 1) begin c = $fgetc(fd); gold[b] = c[7:0]; end\n')
        f.write('    errors = 0; badnode = -1; h = 0;\n')
        f.write('    q_init = {%s};\n'
                % ', '.join('gold[%d][%d]' % (nd >> 3, nd & 7) for nd in reversed(sorted(q.values()))))
        f.write('    load = 1; clk = 1; #1 clk = 0; #1; load = 0;\n')
        f.write('    rst = 0; din = 8\'h00;\n')

        f.write('    done = 0;\n')
        f.write('    while (!done) begin\n')
        # next golden record
        f.write('      for (b = 0; b < 216; b = b + 1)\n')
        f.write('        if (!done) begin c = $fgetc(fd); if (c < 0) done = 1; else bytes[b] = c[7:0]; end\n')
        f.write('      if (!done) begin\n')
        f.write('        h = h + 1;\n')
        # memory + stimulus
        f.write('        if (we) din = mem[ab]; else mem[ab] = dout;\n')
        f.write('        resid_in = {%s};\n'
                % ', '.join('bytes[%d][%d]' % (nd >> 3, nd & 7) for nd in reversed(resid)))
        f.write('        clk0 = ~clk0; #1 clk = 1; #1 clk = 0; #1;\n')
        # compare
        f.write('        for (b = 0; b < 216; b = b + 1) gold[b] = bytes[b];\n')
        for nd in compare:
            f.write('        if (nd_dbg[%d] !== gold[%d][%d]) begin\n'
                    '          errors = errors + 1; if (badnode < 0) begin badnode = %d; $display("  first mismatch node %s (%d) at half cycle %%0d", h); end\n'
                    '        end\n' % (nd, nd >> 3, nd & 7, nd, name.get(nd, ''), nd))
        f.write('      end\n    end\n')
        f.write('    $display("cosim: half_cycles=%0d errors=%0d first_bad_node=%0d", h, errors, badnode);\n')
        f.write('    nb = 0;\n')
        f.write('    for (i = 0; i < 1725; i = i + 1) if (nerr[i] != 0) nb = nb + 1;\n')
        f.write('    $display("cosim: nodes_with_errors=%0d of 1725", nb);\n')
        f.write('    np = 0;\n')
        f.write('    for (i = 0; i < 1725; i = i + 1)\n')
        f.write('      if (nerr[i] != 0 && np < 25) begin np = np + 1;\n')
        f.write('        $display("  node %0d %s errs=%0d", i, nmem[i], nerr[i]); end\n')
        f.write('    $finish;\n  end\n')
        # observation wires: model node values for the compare list

        f.write('endmodule\n')
    print('wrote gen/tb_cosim.v')


if __name__ == '__main__':
    main()
