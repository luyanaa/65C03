#!/usr/bin/env python3
"""Architectural-contract co-simulation testbench for the L2 netlist model.

Same instrument as gen_cosim_tb.py -- identical bring-up, identical resid_in
protocol, identical memory model, identical clocking -- with exactly two changes:

  1. the compare list is the *architectural contract only*
         ab0..ab15, db0..db7, rw, sync                       (25 signals)
     instead of the 1527-node full compare list;
  2. every half cycle is classified with the **model's own** phase node and the
     contract mismatches are counted per class:
         phi2 = nd_dbg[421]        (gen/name_table.csv: 421 = clk2out)
     Node 421 is the phi2 output of the clock generator.  It is an output of the
     model (gen/map_buf.csv: dir=out) and is *not* one of the 183 residue nodes,
     so the phase is computed by the model, not copied from the trace.  The
     complementary phi1 node 710 (cp1) is dumped too, as a sanity check.

Nothing else is invented -- the two things gen_cosim_tb.py teacher-forces stay
teacher-forced:
  * q_init (410 latch bits) is loaded from golden record 0, one load pulse;
  * resid_in (183 residue nodes) is read from the golden record of the half
    cycle being compared -- the only crutch;
  * the memory model lives on the db pads, evaluated before the clock edge:
        if (we) din = mem[ab]; else mem[ab] = dout;
  * one clk0 toggle + one clk pulse per golden record:
        clk0 = ~clk0; #1 clk = 1; #1 clk = 0; #1;

Contract signal ids, read from gen/name_table.csv (not guessed):

    ab0..ab15  268 451 1340 211 435 736 887 1493 230 148 1443 399 1237 349 672 195
    db0..db7   1005 82 945 650 1393 175 1591 1349
    rw         1156
    sync       539
    phi2       421 (clk2out)          phi1 710 (cp1)

usage (from work/):
    python3 gen_pad_cosim.py [--tb gen/tb_pad_cosim.v] [--mem gen/pad_mem.hex]
                             [--image <bin>] [--base 0x4000] [--full] [--align N]

    --align N        the *alignment* half cycles: the sample the model produces
                     after step h is compared against golden record h+N instead of
                     h.  N may be negative (-2..+2 is what SPEC 9.12 measures).
                     Only the COMPARE moves: the stimulus is untouched, i.e. the
                     residues fed at step h are still record h's, and the memory
                     model still sees the pads as they are.  That is the point of
                     the experiment -- it is the same run, reinterpreted, so a
                     residue-phase argument cannot be confused with it.  (+align=N
                     in the generated testbench overrides the compiled-in value,
                     e.g. `vvp /tmp/pad.vvp +align=-1`; note the negative form of
                     the plusarg: Icarus parses `+align=-1` fine.)

    --image/--base   the program image and its load address.  The generator
                     writes the $readmemh image the testbench uses, mirroring
                     work/trace.c byte for byte: zero-filled 64K, image copied
                     at <base>, and if <base>+len < $FFFC the reset vector is
                     set to <base>.
    --diag           additionally dump the 16 address-latch state bits
                     (ABL0..7, ABH0..7 from gen/name_table.csv) per half cycle to
                     +ldump=<path>, so the analyzer can tell whether a wrong AB
                     pad comes from the latch chain or from the pad driver.
    --full           additionally emit the 1527-node full compare (the exact
                     node list of gen/tb_cosim.v) as a *node-fidelity
                     cross-check* column of the dump.  Off by default: the pad
                     instrument then compares the 25 contract signals only.

build + run:
    iverilog -g2012 -o /tmp/pad.vvp -s tb gen/tb_pad_cosim.v gen/nl6502_seq.v
    vvp /tmp/pad.vvp +dump=out/m2.nodes +rtl=/tmp/pad_m2.txt | tee /tmp/pad_m2.log

plusargs
    +dump=<path>  golden .nodes file (one 216-byte record per half cycle)
    +mem=<path>   memory image for $readmemh (default: the one written here)
    +max=<n>      compare at most n records, 0 = to EOF (default 0)
    +align=<n>    compare the model's half h against golden record h+n (default:
                  the --align value compiled in).  n may be negative.  The whole
                  dump is pre-read into a memory so lookahead (n>0) is exact; a
                  file bigger than 1048576 bytes (4854 records) is rejected.
    +rtl=<path>   per-half-cycle dump for analyze_pad_cosim.py, one line:
                    h phi2 cp1 nerr_all nerr_phi2 [nerr_full_all nerr_full_phi2]
                    <26 model bits: ab0..ab15 db0..db7 rw sync>
                  (a header line states the format, the align value and whether
                  the full columns are present; every field is a single bit or a
                  small integer -- Icarus 12.0 mis-reports 1725/1728-bit vectors)
    +ldump=<path> (--diag only) per-half-cycle dump of the 16 address-latch
                  state bits ABL0..7/ABH0..7:  `h phi2 <16 bits>`
"""
import csv
import re
import sys

PHI2_NAME, PHI1_NAME = 'clk2out', 'cp1'
CONTRACT = (['ab%d' % i for i in range(16)] +
            ['db%d' % i for i in range(8)] + ['rw', 'sync'])

# node 89 (rdy) is in the committed gen/tb_cosim.v compare list but is not a
# model output in the current gen/map_buf.csv; the --full list adds it back so
# the full-node column is the unmodified 1527-node instrument.
FULL_EXTRA = [89]

# --align: the generated testbench pre-reads the whole golden dump, because the
# compare record is h+align and a positive align needs records that the
# sequential reader has not reached yet.  Cap 4096 records x 216 bytes; the
# longest trace in use is sweep256 (3401 records, 734616 bytes).  A longer file
# is refused with a message instead of being compared from a truncated buffer.
RECORDS_MAX = 4096


def names():
    """name -> node id, from gen/name_table.csv (no guessing)."""
    return {r['name']: int(r['id']) for r in csv.DictReader(open('gen/name_table.csv'))}


def full_compare_list():
    """The compare list of gen_cosim_tb.py / gen/tb_cosim.v (1527 nodes)."""
    ids = {'in': {}, 'out': {}}
    for r in csv.DictReader(open('gen/map_synth.csv')):
        ids[r['dir']][int(r['index'])] = int(r['node'])
    flat = list(csv.DictReader(open('gen/flat_residual.csv')))
    resid = set(int(r['node']) for r in flat if r['owner'] == 'resid'
                and int(r['node']) not in (558, 657))
    produced = set()
    for r in csv.DictReader(open('gen/map_buf.csv')):
        if r['dir'] == 'out':
            produced.add(int(r['node']))
    src = open('gen/nl_cloud.v').read()
    for m in re.finditer(r'assign co\[\d+\] = n\[(\d+)\];', src):
        produced.add(int(m.group(1)))
    produced |= set(ids['out'].values())
    produced -= resid
    produced |= set(FULL_EXTRA)
    return sorted(produced)


def image(impath, base):
    """Load exactly like work/trace.c does."""
    mem = bytearray(65536)
    data = open(impath, 'rb').read()[:65536 - base]
    mem[base:base + len(data)] = data
    if base + len(data) < 0xFFFC:
        mem[0xFFFC] = base & 0xFF
        mem[0xFFFD] = (base >> 8) & 0xFF
    return mem, len(data)


def main():
    args = sys.argv[1:]
    tbpath, mempath = 'gen/tb_pad_cosim.v', 'gen/pad_mem.hex'
    impath = '../src/FPGA-netlist-tools/6502-test-code/AllSuiteA.bin'
    base = 0x4000
    full = False
    diag = False
    align = 0
    i = 0
    while i < len(args):
        a = args[i]
        if a == '--tb':
            tbpath, i = args[i + 1], i + 2
        elif a == '--mem':
            mempath, i = args[i + 1], i + 2
        elif a == '--image':
            impath, i = args[i + 1], i + 2
        elif a == '--base':
            base, i = int(args[i + 1], 0), i + 2
        elif a == '--full':
            full, i = True, i + 1
        elif a == '--diag':
            diag, i = True, i + 1
        elif a == '--align':
            align, i = int(args[i + 1], 0), i + 2
        else:
            sys.exit('unknown argument %r' % a)

    n2i = names()
    for c in CONTRACT + [PHI2_NAME, PHI1_NAME]:
        if c not in n2i:
            sys.exit('contract signal %r missing from gen/name_table.csv' % c)
    con = [(c, n2i[c]) for c in CONTRACT]
    PHI2, PHI1 = n2i[PHI2_NAME], n2i[PHI1_NAME]
    RW, SYNC = n2i['rw'], n2i['sync']
    # the address-latch state bits (the AB pads are driven from these)
    DLATCH = [n2i['ABL%d' % i] for i in range(8)] + [n2i['ABH%d' % i] for i in range(8)]

    # ---- residue inputs (the one crutch, exactly as in gen_cosim_tb.py)
    flat = list(csv.DictReader(open('gen/flat_residual.csv')))
    resid = [int(r['node']) for r in flat if r['owner'] == 'resid'
             and int(r['node']) not in (558, 657)]
    ids = {'in': {}, 'out': {}}
    for r in csv.DictReader(open('gen/map_synth.csv')):
        ids[r['dir']][int(r['index'])] = int(r['node'])

    full_list = full_compare_list() if full else []
    print('contract signals: %d  (ab0..15, db0..7, rw, sync)' % len(con))
    print('phi2 node: %d (%s)   phi1 node: %d (%s)' % (PHI2, PHI2_NAME, PHI1, PHI1_NAME))
    print('residual (driven from golden): %d' % len(resid))
    if full:
        print('full-node compare list (cross-check column): %d nodes' % len(full_list))

    mem, n = image(impath, base)
    with open(mempath, 'w') as f:
        for b in mem:
            f.write('%02x\n' % b)
    print('wrote %s  (image %s, %d bytes at $%04X)' % (mempath, impath, n, base))

    o = []
    w = o.append
    w('`timescale 1ns/1ps\nmodule tb;\n')
    w('  reg clk = 0, rst = 1, clk0 = 1;\n')
    w('  reg irq = 1, nmi = 1, rdy = 1, so = 0;\n')
    w('  reg [7:0] din;\n  wire [7:0] dout, oe;\n  wire [15:0] ab;\n  wire we, sync;\n')
    w('  wire [409:0] q_dbg;\n')
    w('  reg [%d:0] resid_in;\n' % (len(resid) - 1))
    w('  reg [7:0] mem [0:65535];\n')
    w('  reg [7:0] bytes [0:215];\n')
    w('  reg [7:0] gold [0:215];\n')
    w('  reg [7:0] rec [0:884735];\n')
    w('  integer fda, nrec, al, rs, valid;\n')
    w('  reg [255*8:1] fname;\n  reg [255*8:1] mname;\n  reg [255*8:1] rname;\n')
    if diag:
        w('  reg [255*8:1] lname;\n  integer fdl;\n')
    w('  integer fd, fdr, b, c, h, errors, badnode, maxrec, done;\n')
    w('  integer e0, ep, ep0, phi2, phase_err, phase_err_p, nphi2, nclean;\n')
    w('  integer fe, fe0, fp, fp0, fullerr, fullphi;\n')
    w('  integer perr[0:%d];\n  integer perr_all[0:%d];\n' % (len(con) - 1, len(con) - 1))
    w('  integer kk, np;\n')
    w('  wire [1724:0] nd_dbg;\n')
    w('  reg load = 0;\n  reg [409:0] q_init;\n')
    w('  nl6502_flat dut(.clk(clk), .rst(rst), .load(load), .q_init(q_init),\n'
      '                  .din(din), .dout(dout), .oe(oe), .ab(ab), .we(we), .sync(sync),\n'
      '                  .clk0(clk0), .irq(irq), .nmi(nmi), .res(~rst), .rdy(rdy), .so(so),\n'
      '                  .resid_in(resid_in), .q_dbg(q_dbg), .nd_dbg(nd_dbg));\n')
    w('  initial begin\n')
    w('    if (!$value$plusargs("dump=%s", fname)) fname = "out/m2.nodes";\n')
    w('    if (!$value$plusargs("mem=%%s", mname)) mname = "%s";\n' % mempath)
    w('    if (!$value$plusargs("max=%d", maxrec)) maxrec = 0;\n')
    w('    if (!$value$plusargs("align=%%d", al)) al = %d;\n' % align)
    w('    if (!$value$plusargs("rtl=%s", rname)) rname = "";\n')
    if diag:
        w('    if (!$value$plusargs("ldump=%s", lname)) lname = "";\n')
        w('    if (lname != "") fdl = $fopen(lname, "w");\n')
    w('    $readmemh(mname, mem);\n')
    w('    fda = $fopen(fname, "rb");\n')
    w('    nrec = 0; rs = 0;\n')
    w('    while (!rs && nrec < 884736) begin\n')
    w('      c = $fgetc(fda);\n')
    w('      if (c < 0) rs = 1; else begin rec[nrec] = c[7:0]; nrec = nrec + 1; end\n')
    w('    end\n')
    w('    $fclose(fda);\n')
    w('    if (nrec >= 884736) begin\n')
    w('      $display("pad: fatal, dump longer than 4096 records, %0s", fname);\n')
    w('      $finish;\n')
    w('    end\n')
    w('    nrec = nrec / 216;\n')
    w('    fd = $fopen(fname, "rb");\n')
    w('    if (rname != "") fdr = $fopen(rname, "w");\n')
    w('    for (b = 0; b < 216; b = b + 1) begin c = $fgetc(fd); gold[b] = c[7:0]; end\n')
    w('    errors = 0; badnode = -1; h = 0; ep = 0; nphi2 = 0; nclean = 0;\n')
    w('    phase_err = 0; phase_err_p = 0; fullerr = 0; fullphi = 0;\n')
    w('    for (kk = 0; kk < %d; kk = kk + 1) begin perr[kk] = 0; perr_all[kk] = 0; end\n'
      % len(con))
    w('    q_init = {%s};\n'
      % ', '.join('gold[%d][%d]' % (nd >> 3, nd & 7)
                  for nd in reversed(sorted(ids['out'].values()))))
    w('    load = 1; clk = 1; #1 clk = 0; #1; load = 0;\n')
    w('    rst = 0; din = 8\'h00;\n')
    hdr = ('# pad_cosim v1 phi2=%d phi1=%d full=%d align=%%0d cols=h phi2 cp1 '
           'nerr_all nerr_phi2%s bits=ab0..ab15,db0..db7,rw,sync\\n'
           % (PHI2, PHI1, 1 if full else 0,
              ' nerr_full_all nerr_full_phi2' if full else ''))
    w('    if (rname != "") $fwrite(fdr, "%s", al);\n' % hdr)
    w('    $display("pad_cosim: dump=%%0s mem=%%0s contract=%d phi2node=%d align=%%0d", fname, mname, al);\n' % (len(con), PHI2))

    # ---- the loop: identical to gen_cosim_tb.py up to the compare
    w('    done = 0;\n')
    w('    while (!done && (maxrec == 0 || h < maxrec) && (h + al < nrec)) begin\n')
    w('      for (b = 0; b < 216; b = b + 1)\n')
    w('        if (!done) begin c = $fgetc(fd); if (c < 0) done = 1; else bytes[b] = c[7:0]; end\n')
    w('      if (!done) begin\n')
    w('        h = h + 1;\n')
    w('        if (we) din = mem[ab]; else mem[ab] = dout;\n')
    w('        resid_in = {%s};\n'
      % ', '.join('bytes[%d][%d]' % (nd >> 3, nd & 7) for nd in reversed(resid)))
    w('        clk0 = ~clk0; #1 clk = 1; #1 clk = 0; #1;\n')
    # the compare record is h+al, NOT the record whose residues were just fed:
    # that is the whole content of the alignment experiment -- the stimulus and
    # the memory model do not move, only the record the sample is judged against.
    w('        valid = (h + al >= 0) && (h + al < nrec);\n')
    w('        if (valid) begin\n')
    w('          for (b = 0; b < 216; b = b + 1) gold[b] = rec[(h + al)*216 + b];\n')
    # phase sample: the record is the post-step state, so sample after the edge
    w('        phi2 = nd_dbg[%d];\n' % PHI2)
    w('        e0 = errors; ep0 = ep;\n')
    if full:
        w('        fe0 = fullerr; fp0 = fullphi;\n')
    for k, (sig, nd) in enumerate(con):
        w('        if (nd_dbg[%d] !== gold[%d][%d]) begin\n'
          '          errors = errors + 1; perr_all[%d] = perr_all[%d] + 1;\n'
          '          if (phi2) begin ep = ep + 1; perr[%d] = perr[%d] + 1; end\n'
          '          if (badnode < 0 && phi2) begin badnode = %d;\n'
          '            $display("  first contract mismatch: %s (node %d) half=%%0d '
          'model=%%b trace=%%b rw=%%b", h, nd_dbg[%d], gold[%d][%d], nd_dbg[%d]);\n'
          '          end\n'
          '        end\n'
          % (nd, nd >> 3, nd & 7, k, k, k, k, k, sig, nd, nd, nd >> 3, nd & 7, RW))
    # phase fidelity (diagnostic, not part of the contract count)
    w('        if (nd_dbg[%d] !== gold[%d][%d]) begin\n'
      '          phase_err = phase_err + 1; if (phi2) phase_err_p = phase_err_p + 1;\n'
      '        end\n' % (PHI2, PHI2 >> 3, PHI2 & 7))
    w('        if (phi2) begin nphi2 = nphi2 + 1; if (ep == ep0) nclean = nclean + 1; end\n')
    if full:
        for nd in full_list:
            w('        if (nd_dbg[%d] !== gold[%d][%d]) begin\n'
              '          fullerr = fullerr + 1; if (phi2) fullphi = fullphi + 1;\n'
              '        end\n' % (nd, nd >> 3, nd & 7))
    # per-half-cycle dump for the offline analysis
    w('        if (rname != "") begin\n')
    w('          $fwrite(fdr, "%%0d %%0d %%0d %%0d %%0d ", h, phi2, nd_dbg[%d], '
      'errors-e0, ep-ep0);\n' % PHI1)
    if full:
        w('          $fwrite(fdr, "%0d %0d ", fullerr-fe0, fullphi-fp0);\n')
    w('          $fwrite(fdr, "%s ", %s);\n'
      % ('%b' * len(con), ', '.join('nd_dbg[%d]' % nd for _, nd in con)))
    w('          $fwrite(fdr, "\\n");\n')
    w('        end\n')
    w('        end\n')
    if diag:
        w('        if (lname != "") begin\n')
        w('          $fwrite(fdl, "%%0d %%0d %s ", h, phi2, %s);\n'
          % ('%b' * 16, ', '.join('nd_dbg[%d]' % nd for nd in DLATCH)))
        w('          $fwrite(fdl, "\\n");\n')
        w('        end\n')
    w('      end\n    end\n')
    # ---- summary: every number the report quotes comes from these lines
    w('    $display("pad: half_cycles=%%0d phi2_halves=%%0d contract_signals=%d '
      'contract_samples=%%0d contract_mismatch_phi2=%%0d contract_mismatch_all=%%0d '
      'clean_phi2_halves=%%0d phase_err=%%0d phase_err_phi2=%%0d",\n'
      '      h, nphi2, nphi2*%d, ep, errors, nclean, phase_err, phase_err_p);\n'
      % (len(con), len(con)))
    if full:
        w('    $display("padfull: nodes=%d half_cycles=%%0d full_mismatch_all=%%0d '
          'full_mismatch_phi2=%%0d", h, fullerr, fullphi);\n' % len(full_list))
        w('    $display("cosim: half_cycles=%0d errors=%0d", h, fullerr);\n')
    w('    $display("pad: first_contract_mismatch_signal=%0d", badnode);\n')
    for k, (sig, nd) in enumerate(con):
        w('    if (perr[%d] != 0 || perr_all[%d] != 0)\n'
          '      $display("  sig %s node %d phi2_err=%%0d all_err=%%0d", perr[%d], perr_all[%d]);\n'
          % (k, k, sig, nd, k, k))
    if diag:
        w('    if (lname != "") $fclose(fdl);\n')
    w('    if (rname != "") $fclose(fdr);\n')
    w('    $finish;\n  end\n')
    w('endmodule\n')

    with open(tbpath, 'w') as f:
        f.write(''.join(o))
    print('wrote %s' % tbpath)


if __name__ == '__main__':
    main()
