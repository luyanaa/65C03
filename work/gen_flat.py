#!/usr/bin/env python3
"""Flat assembly of the whole extracted model + FPGA flavour.

Structure (all node numbers are the netlist's own):

    nd[1725]            one wire per netlist node
    nl_cloud           1096 combinational nodes   (verified 1091/1096)
    nl_buf              123 push-pull nodes       (verified 123/142, incl. ab0..15)
    nl6502_synth_ff     410 latches + enables     (verified, synthesised with TR10)

Ownership of a node is decided by priority  pad > latch > buf > cloud > residual,
so every node has exactly one driver.  Nodes that no block covers are the known
extraction residue; they are driven by ``resid`` (a register bank the caller may
hold, tie or drive) and counted in the report.

Two outputs:

    gen/nl6502_flat.v        ASIC flavour : 410 DFF + combinational cloud
    gen/fpga/nl6502_fpga.v   FPGA flavour : same logic, but pads are split into
                             di/do/oe (no tristate inside the core) and one extra
                             phase register implements the two-phase discipline
                             with a single clock (phase = clk/2).
"""
import csv
import os
import re
import sys
from collections import defaultdict

NODES = 1725


def read_ports(path):
    ins, outs = {}, {}
    for r in csv.DictReader(open(path)):
        (ins if r['dir'] == 'in' else outs)[int(r['index'])] = (int(r['node']), r['name'])
    return ins, outs


def cloud_ports():
    src = open('gen/nl_cloud.v').read()
    ins, outs = {}, {}
    for m in re.finditer(r'assign n\[(\d+)\] = st\[(\d+)\];', src):
        ins[int(m.group(2))] = int(m.group(1))
    for m in re.finditer(r'assign co\[(\d+)\] = n\[(\d+)\];', src):
        outs[int(m.group(1))] = int(m.group(2))
    return ins, outs


def main():
    gendir = 'gen'
    cloud_in, cloud_out = cloud_ports()
    buf_in, buf_out = read_ports('gen/map_buf.csv')
    core_in, core_out = read_ports('gen/map_synth.csv')
    buf_out = {k: v[0] for k, v in buf_out.items()}
    buf_in = {k: v[0] for k, v in buf_in.items()}
    core_in = {k: v[0] for k, v in core_in.items()}
    core_out = {k: v[0] for k, v in core_out.items()}

    import nl
    NL = nl.load_perfect6502()
    names = {}
    for i, ns in nl.load_v6502_names().items():
        names[i] = ns[0]
    for f in ('gen/map_synth.csv', 'gen/map_buf.csv', 'gen/map_state2.csv'):
        for r in csv.DictReader(open(f)):
            names[int(r['node'])] = r['name']
    inv = {}
    for nd, nm in names.items():
        inv.setdefault(nm, nd)
    INV = inv

    # pads: db0..7 are the external data bus (node ids from the name table)
    # data pads: push-pull output devices go straight to vcc/vss (depth 1),
    # verified exact on 7000 driven samples (875 per pad) -- see notes-m13
    VSS, VCC = 558, 657
    c1 = {}
    for (g_, a_, b_) in NL['transistors']:
        c1.setdefault(a_, []).append((g_, b_))
        c1.setdefault(b_, []).append((g_, a_))
    pad_drv = {}
    for k_ in range(8):
        nd_ = INV['db%d' % k_]
        ups = {g_ for g_, o_ in c1.get(nd_, []) if g_ != VSS and o_ == VCC}
        dns = {g_ for g_, o_ in c1.get(nd_, []) if g_ != VSS and o_ == VSS}
        pad_drv[nd_] = (sorted(ups), sorted(dns))
    print('data pads resolved: %s' % {names.get(k_, k_): (len(u), len(d)) for k_, (u, d) in pad_drv.items()})

    pad_in, pad_out = {}, {}
    for nd, nm in names.items():
        if re.fullmatch(r'db\d', nm):
            pad_in[nm] = nd
        if re.fullmatch(r'ab\d+', nm):
            pad_out[nm] = nd
    print('pads: db=%s ab=%s' % (sorted(pad_in), len(pad_out)))

    owner = {}
    def take(nodes, who):
        got = 0
        for nd in nodes:
            if nd not in owner:
                owner[nd] = who
                got += 1
        return got
    # priority: external pads, then latches, then buf, then cloud
    for nm_, nd in pad_in.items():
        owner[nd] = 'pad'
    ext_in = {}
    for nm_ in ('clk0', 'irq', 'nmi', 'res', 'rdy', 'so'):
        if nm_ in inv:
            ext_in[nm_] = inv[nm_]
            owner[inv[nm_]] = 'pad'
    print('external input pads: %s' % sorted(ext_in))
    n_lat = take(core_out.values(), 'lat')
    n_buf = take(buf_out.values(), 'buf')
    n_cld = take(cloud_out.values(), 'cloud')
    covered = set(owner)
    resid = [nd for nd in range(NODES) if nd not in covered
             and nd not in (558, 657)]          # vss/vcc
    print('ownership: latches %d, buf %d, cloud %d, pads %d, residual %d'
          % (n_lat, n_buf, n_cld, len(pad_in), len(resid)))
    conflict = (len(set(buf_out.values()) & set(core_out.values())))
    print('overlaps: buf&latch %d, cloud&buf %d, cloud&latch %d'
          % (conflict, len(set(cloud_out.values()) & set(buf_out.values())),
             len(set(cloud_out.values()) & set(core_out.values()))))

    # ---- break the cloud<->buf combinational loop
    # A buf-owned node that the cloud reads closes a loop (cloud -> buf -> cloud).
    # In silicon these are dynamic (charge) nodes: their value is held, not
    # computed instantaneously.  RTL models them as a register stage.
    loop_nodes = sorted({nd for nd in cloud_in.values() if owner.get(nd) == 'buf'})
    print('cloud<->buf loop nodes modelled as registers: %d %s'
          % (len(loop_nodes), [names.get(x, '') for x in loop_nodes]))

    def emit(path, fpga):
        with open(path, 'w') as f:
            f.write('// flat 6502 model: cloud(1096) + push-pull(123) + %d latches\n' % n_lat)
            f.write('// ownership: latch > buf > cloud > pad > residual\n')
            if fpga:
                f.write('// FPGA flavour: single clock, phase register, no internal tristate\n')
                f.write('module nl6502_fpga(input clk, input rst,\n'
                        '                    input [7:0] din, output [7:0] dout, output [7:0] oe,\n'
                        '                    input clk0, input irq, input nmi, input res, input rdy, input so,\n'
                        '                    output [15:0] ab, output we, output sync,\n'
                        '                    input [%d:0] resid_in,\n'
                        '                    output [409:0] q_dbg, output [1724:0] nd_dbg);\n' % (len(resid) - 1))
            else:
                f.write('module nl6502_flat(input clk, input rst, input load, input [409:0] q_init,\n'
                        '                    input [7:0] din, output [7:0] dout, output [7:0] oe,\n'
                        '                    input clk0, input irq, input nmi, input res, input rdy, input so,\n'
                        '                    output [15:0] ab, output we, output sync,\n'
                        '                    input [%d:0] resid_in,\n'
                        '                    output [409:0] q_dbg, output [1724:0] nd_dbg);\n' % (len(resid) - 1))
            f.write('  wire [%d:0] nd;\n' % (NODES - 1))
            f.write('  wire [%d:0] q;\n' % (n_lat - 1))

            f.write('  wire [%d:0] g_in;\n' % (len(core_in) - 1))
            if loop_nodes:
                f.write('  reg [%d:0] loop_q;\n' % (len(loop_nodes) - 1))
            f.write('\n  // ---- module instances\n')
            f.write('  wire [%d:0] c_in; wire [%d:0] c_out;\n'
                    % (len(cloud_in) - 1, len(cloud_out) - 1))
            f.write('  nl_cloud u_cloud(.st(c_in), .co(c_out));\n')
            f.write('  wire [%d:0] b_in; wire [%d:0] b_out;\n'
                    % (len(buf_in) - 1, len(buf_out) - 1))
            f.write('  nl_buf u_buf(.in(b_in), .y(b_out));\n')
            if fpga:
                f.write('  reg phase;\n')
                f.write('  always @(posedge clk) phase <= rst ? 1\'b0 : ~phase;\n')
                f.write('  nl6502_synth_ff u_core(.clk(clk), .load(rst),\n'
                        '                         .q_init(410\'b0), .gin(g_in), .q(q));\n')
            else:
                f.write('  nl6502_synth_ff u_core(.clk(clk), .load(load), .q_init(q_init),\n'
                        '                         .gin(g_in), .q(q));\n')

            for k, nd in sorted(core_in.items()):
                f.write('  assign g_in[%d] = nd[%d];   // %s\n' % (k, nd, names.get(nd, '')))
            for k, nd in sorted(cloud_in.items()):
                f.write('  assign c_in[%d] = nd[%d];\n' % (k, nd))
            for k, nd in sorted(buf_in.items()):
                f.write('  assign b_in[%d] = nd[%d];\n' % (k, nd))
            f.write('\n  // ---- drivers\n')
            for k, nd in sorted(core_out.items()):
                f.write('  assign nd[%d] = q[%d];        // latch %s\n' % (nd, k, names.get(nd, '')))
            for k, nd in sorted(buf_out.items()):
                if owner.get(nd) != 'buf':
                    continue
                if nd in loop_nodes:
                    f.write('  // nd[%d] driven by loop_q (register)\n' % nd)
                else:
                    f.write('  assign nd[%d] = b_out[%d];    // buf\n' % (nd, k))
            for k, nd in sorted(cloud_out.items()):
                if owner.get(nd) == 'cloud':
                    f.write('  assign nd[%d] = c_out[%d];    // cloud\n' % (nd, k))
            for i, nd in enumerate(resid):
                f.write('  assign nd[%d] = resid_in[%d]; // residual %s\n'
                        % (nd, i, names.get(nd, '')))
            if loop_nodes:
                f.write('\n  // dynamic nodes that close the cloud<->buf loop: registered\n')
                for i, nd in enumerate(loop_nodes):
                    k = [kk for kk, v in buf_out.items() if v == nd][0]
                    f.write('  assign nd[%d] = loop_q[%d];\n' % (nd, i))
                f.write('  always @(posedge clk) loop_q <= {%s};\n'
                        % ', '.join('b_out[%d]' % [kk for kk, v in buf_out.items() if v == nd][0]
                                    for nd in reversed(loop_nodes)))
            f.write('\n  assign q_dbg = q;\n  assign nd_dbg = nd;\n')

            # external data bus: read from di, drive do
            f.write('\n  // ---- external data bus (no tristate inside the core)\n')
            for nm in sorted(pad_in):
                nd = pad_in[nm]
                ups, dns = pad_drv[nd]
                k = int(nm[2:])
                up = ' | '.join('%s' % ('nd[%d]' % g) for g in ups) or "1'b0"
                dn = ' | '.join('%s' % ('nd[%d]' % g) for g in dns) or "1'b0"
                f.write('  assign do_up%d = %s;   // %s pull-up gates\n' % (k, up, nm))
                f.write('  assign do_dn%d = %s;   // %s pull-down gates\n' % (k, dn, nm))
                f.write('  assign nd[%d] = do_dn%d ? 1\'b0 : do_up%d ? 1\'b1 : din[%d];  // pad\n'
                        % (nd, k, k, k))
                f.write('  assign dout[%d] = ~do_dn%d;\n' % (k, k))
                f.write('  assign oe[%d] = do_up%d | do_dn%d;\n' % (k, k, k))
            for nm, nd in sorted(pad_out.items()):
                f.write('  assign ab[%d] = nd[%d];\n' % (int(nm[2:]), nd))
            for nm, nd in sorted(ext_in.items()):
                f.write('  assign nd[%d] = %s;   // external pad %s\n' % (nd, nm, nm))
            f.write('  wire ' + ', '.join('do_up%d, do_dn%d' % (i, i) for i in range(8)) + ';\n')
            f.write('  assign we = nd[%d];\n' % inv['rw'])
            f.write('  assign sync = nd[%d];\n' % inv['sync'])
            f.write('endmodule\n')

    os.makedirs('gen/fpga', exist_ok=True)
    emit('gen/nl6502_flat.v', fpga=False)
    emit('gen/fpga/nl6502_fpga.v', fpga=True)
    with open('gen/flat_residual.csv', 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['node', 'name', 'owner'])
        for nd in range(NODES):
            w.writerow([nd, names.get(nd, ''), owner.get(nd, 'resid')])
    print('wrote gen/nl6502_flat.v, gen/fpga/nl6502_fpga.v, gen/flat_residual.csv')


if __name__ == '__main__':
    main()
