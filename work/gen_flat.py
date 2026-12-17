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

Enhancement switches (SPEC.md §9) work exactly as in work/gen_seq.py: read the
environment variable FEAT, apply the feature at generation time, keep it off by
default so that `FEAT=` reproduces the baseline byte for byte.  A feature is a
dict with

    'ports' : extra module ports (text)
    'decl'  : declarations + the feature's own state and output logic
    'ab'    : expression driving the whole address bus (default: one assign per
              netlist ab node)

There is no 'patch' key here: the flat core owns no node equation of its own
(they live in nl_cloud / nl_buf / nl6502_synth_ff), so a feature that has to
replace a netlist equation cannot be built in this generator -- it has to go
through gen_seq.py.  The one implemented feature, `zw` (zero-page windows,
§9.6), needs no patch: it adds state of its own and rewrites the address output.
A feature's state is not a netlist latch, so `load` (the teacher-forcing crutch)
must not touch it.
"""
import csv
import os
import re
import sys
from collections import defaultdict

NODES = 1725

# ---------------------------------------------------------------- features
FEAT = [x for x in os.environ.get('FEAT', '').split(',') if x]
# A feature never overwrites the baseline files: the output names get a suffix
# (`FEAT=zw` -> gen/nl6502_flat_zw.v), which OUT_SUFFIX overrides.
SUFFIX = os.environ.get('OUT_SUFFIX', '_' + '_'.join(FEAT) if FEAT else '')


def _zw_feature(load_sig, ab_nodes, jsr, rts):
    """FEAT=zw -- zero-page windows, after hatsugai/Fenestra6502 (SPEC.md §9.6).

    Same semantics as work/gen_seq.py's _zw_feature(), in the shape the flat core
    needs.  Zero page $00-$BF is a window that moves by 128 bytes per nesting
    level; $C0-$FF and everything above $00FF stay put.  Physical address:

        SEL  = A15..A8 == 0 and not (A7 and A6)          (ADDR22.GAL)
        RA   = SEL ? {fc + A7, A6..A0} : A15..A0         (74283 + 74257)
        phys = {SEL, RA}                                 (A16 = SEL, zw_sel)

    fc is an 8 bit up/down frame counter: +1 on the rising edge of the netlist's
    own end-of-instruction decode line op-T5-jsr, -1 on op-T5-rts (each is high
    for the two half cycles of T5, hence the edge detect), cleared while the res
    pin is low.

    Timing.  The behavioural model updates everything inside one clocked block:
    the network settles, then the output stage reads the *new* nodes.  A
    synthesizable core cannot do that -- the latch array captures at the clock
    edge and the cloud settles after it -- so the counter's next value is
    computed combinationally from the settled nodes of the half cycle that is
    ending (zw_fc_n), registered at the next edge, and used directly by the
    output: after every real edge the combinational path sees the same state the
    behavioural model has at its output stage.  The registers only move on a real
    clock edge (`load` must not touch feature state, SPEC.md §9.1).
    """
    a = ', '.join('nd[%d]' % ab_nodes[i] for i in range(15, -1, -1))
    return {
        'ports': ['output zw_sel'],
        'decl': [
            '  // ---- FEAT_ZW: zero-page windows (after Fenestra6502), SPEC.md §9.6',
            '  //      frame counter (2 x 74191) + adder (74283: fc + A7) + selector (74257)',
            '  localparam ZW_FC_BITS = 8;',
            "  reg [ZW_FC_BITS-1:0] zw_fc = {ZW_FC_BITS{1'b0}};   // nesting depth (wraps)",
            "  reg zw_jsr_d = 1'b0, zw_rts_d = 1'b0;   // previous level of the two decode lines",
            "  wire [15:0] zw_a = {%s};   // the netlist's own address bus" % a,
            "  wire [ZW_FC_BITS-1:0] zw_fc_n = !res ? {ZW_FC_BITS{1'b0}} :"
            "      (nd[%d] & ~zw_jsr_d) ? zw_fc + 1'b1 :" % jsr,
            "      (nd[%d] & ~zw_rts_d) ? zw_fc - 1'b1 : zw_fc;" % rts,
            "  wire [ZW_FC_BITS:0] zw_ba = zw_fc_n + {{(ZW_FC_BITS-1){1'b0}}, zw_a[7]};"
            "   // adder: frame counter + A7",
            "  wire zw_sel_w = (zw_a[15:8] == 8'h00) & ~(zw_a[7] & zw_a[6]);   // ADDR22.GAL SEL",
            '  assign zw_sel = zw_sel_w;   // A16: 1 = zero-page window area ($10000 + ab)',
            '  always @(posedge clk) if (!%s) begin   // load must not touch feature state'
            % load_sig,
            '    zw_fc <= zw_fc_n;',
            '    zw_jsr_d <= nd[%d];' % jsr,
            '    zw_rts_d <= nd[%d];' % rts,
            '  end',
        ],
        'ab': 'zw_sel_w ? {zw_ba, zw_a[6:0]} : zw_a',
    }


FEATURE_BUILDERS = {'zw': _zw_feature}
for _f in FEAT:
    if _f not in FEATURE_BUILDERS:
        sys.exit('FEAT %r is not in FEATURE_BUILDERS (see SPEC.md §9.1)' % _f)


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

    # node numbers of the signals a feature may look at (SPEC.md §9.6)
    ab_nodes = {int(nm[2:]): nd for nm, nd in pad_out.items()}
    nt = {}
    for line in open('gen/name_table.csv'):
        p = line.strip().split(',')
        if len(p) >= 2 and p[0].isdigit():
            nt[p[1]] = int(p[0])
    jsr, rts = nt['op-T5-jsr'], nt['op-T5-rts']
    print('features: %s' % (FEAT or 'none (baseline)'))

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
        # the signal that holds the latch array in reset / teacher forcing
        load_sig = 'rst' if fpga else 'load'
        feats = [FEATURE_BUILDERS[_f](load_sig, ab_nodes, jsr, rts) for _f in FEAT]
        feat_ports = ''.join(', ' + p for f in feats for p in f.get('ports', []))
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
                        '                    output [409:0] q_dbg, output [1724:0] nd_dbg%s);\n'
                        % (len(resid) - 1, feat_ports))
            else:
                f.write('module nl6502_flat(input clk, input rst, input load, input [409:0] q_init,\n'
                        '                    input [7:0] din, output [7:0] dout, output [7:0] oe,\n'
                        '                    input clk0, input irq, input nmi, input res, input rdy, input so,\n'
                        '                    output [15:0] ab, output we, output sync,\n'
                        '                    input [%d:0] resid_in,\n'
                        '                    output [409:0] q_dbg, output [1724:0] nd_dbg%s);\n'
                        % (len(resid) - 1, feat_ports))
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
            for feat in feats:
                f.write('\n')
                for line in feat.get('decl', []):
                    f.write(line + '\n')
            _ab = [feat['ab'] for feat in feats if 'ab' in feat]
            if _ab:
                f.write('\n  assign ab = %s;\n' % _ab[-1])
            else:
                for nm, nd in sorted(pad_out.items()):
                    f.write('  assign ab[%d] = nd[%d];\n' % (int(nm[2:]), nd))
            for nm, nd in sorted(ext_in.items()):
                f.write('  assign nd[%d] = %s;   // external pad %s\n' % (nd, nm, nm))
            f.write('  wire ' + ', '.join('do_up%d, do_dn%d' % (i, i) for i in range(8)) + ';\n')
            f.write('  assign we = nd[%d];\n' % inv['rw'])
            f.write('  assign sync = nd[%d];\n' % inv['sync'])
            f.write('endmodule\n')

    os.makedirs('gen/fpga', exist_ok=True)
    flat_v = 'gen/nl6502_flat%s.v' % SUFFIX
    fpga_v = 'gen/fpga/nl6502_fpga%s.v' % SUFFIX
    resid_csv = 'gen/flat_residual%s.csv' % SUFFIX
    emit(flat_v, fpga=False)
    emit(fpga_v, fpga=True)
    with open(resid_csv, 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['node', 'name', 'owner'])
        for nd in range(NODES):
            w.writerow([nd, names.get(nd, ''), owner.get(nd, 'resid')])
    print('wrote %s, %s, %s' % (flat_v, fpga_v, resid_csv))


if __name__ == '__main__':
    main()
