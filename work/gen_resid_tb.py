#!/usr/bin/env python3
"""gen_resid_tb.py -- instrument the cosim testbench for residual analysis.

The shipped cosim TB (gen/tb_cosim.v) only prints aggregate counts.  For the
M24 residual study we need three extra tables:

    out/resid_node.csv   node  index, errors, first_half
    out/resid_half.csv   half cycle, errors        (error trajectory)
    out/resid_bits.csv   half cycle, node          (first mismatch of every node)

It is produced by a source-to-source rewrite of gen/tb_cosim.v so the two TBs
can never drift apart (the checks themselves stay byte identical).
"""
import re

SRC, DST = 'gen/tb_cosim.v', 'gen/tb_resid.v'
s = open(SRC).read()

# ---------------------------------------------------------------- declarations
s = s.replace(
    '    integer nerr[0:1724];',
    '    integer nerr[0:1724];\n'
    '    integer firsth[0:1724];\n'
    '    integer eh, fnode, fhalf, fbits, fval, kx;', 1)

# ---------------------------------------------------------------- reset of state
s = s.replace(
    '    errors = 0; badnode = -1; h = 0;',
    '    errors = 0; badnode = -1; h = 0;\n'
    '    for (kx = 0; kx < 1725; kx = kx + 1) begin nerr[kx] = 0; firsth[kx] = -1; end\n'
    '    fnode = $fopen("out/resid_node.csv", "w");\n'
    '    fhalf = $fopen("out/resid_half.csv", "w");\n'
    '    fbits = $fopen("out/resid_bits.csv", "w");\n'
    '    fval = $fopen("out/resid_val.csv", "w");', 1)

# ---------------------------------------------------------------- per half cycle
s = s.replace(
    '        for (b = 0; b < 216; b = b + 1) gold[b] = bytes[b];',
    '        for (b = 0; b < 216; b = b + 1) gold[b] = bytes[b];\n'
    '        eh = 0;', 1)

# every mismatch site: count it locally too and remember the first half cycle
s, nsub = re.subn(
    r'nerr\[(\d+)\] = nerr\[(\d+)\] \+ 1;',
    r'nerr[\1] = nerr[\2] + 1; eh = eh + 1; if (firsth[\2] < 0) begin firsth[\2] = h; $fwrite(fbits, "%0d,%0d\\n", h, \2); end;',
    s)

# write the per half cycle count just before the closing of the while body
anchor = '      end\n    end\n    $display("cosim: half_cycles'
s = s.replace(anchor,
              '        $fwrite(fhalf, "%0d,%0d\\n", h, eh);\n'
              '        $fwrite(fval, "%h\\n", nd_dbg);\n' + anchor, 1)

# ---------------------------------------------------------------- final dump
s = s.replace(
    '    bob = 0;', '    bob = 0;')  # no-op guard, keeps replace list honest
s = s.replace(
    '    $display("cosim: half_cycles=%0d errors=%0d first_bad_node=%0d", h, errors, badnode);',
    '    $fclose(fhalf); $fclose(fbits); $fclose(fval);\n'
    '    for (kx = 0; kx < 1725; kx = kx + 1) $fwrite(fnode, "%0d,%0d,%0d\\n", kx, nerr[kx], firsth[kx]);\n'
    '    $fclose(fnode);\n'
    '    $display("cosim: half_cycles=%0d errors=%0d first_bad_node=%0d", h, errors, badnode);', 1)

open(DST, 'w').write(s)
print('wrote %s (%d mismatch sites instrumented)' % (DST, nsub))
