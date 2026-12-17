"""M2 (continued): emit a self-contained Icarus testbench with inline vectors.

Icarus chokes on 600-bit `%b` $fscanf, so the vectors are emitted as binary
literals inside an `initial` block instead.  32 vectors from the trace are enough
to catch transcription errors between the netlist-derived expressions and the
generated Verilog; the full 20k-cycle equivalence is done in Python
(sp_extract.py), which is where the real proof lives.
"""
import os
import sys
import numpy as np
import nl
from gen_rtl import collect

NODES = 1725


def main(prefix, outdir, nvec=32):
    p = nl.load_perfect6502()
    nmap = {}
    csv = os.path.join(outdir, 'name_table.csv')
    if os.path.exists(csv):
        import csv as _csv
        for row in _csv.DictReader(open(csv)):
            nmap[int(row['id'])] = row['name']

    X, gates = collect(p, prefix)
    ins = sorted(set(k for _, _, s in gates for k in s))
    sel = np.linspace(0, X.shape[0] - 1, nvec).astype(int)

    with open(os.path.join(outdir, 'tb_inline.v'), 'w') as f:
        f.write('`timescale 1ns/1ps\nmodule tb;\n')
        f.write('  reg [%d:0] in;\n  wire [%d:0] out;\n' % (len(ins) - 1, len(gates) - 1))
        f.write('  integer errors, total;\n')
        f.write('  nl_gates dut(.in(in), .out(out));\n')
        f.write('  initial begin\n    errors = 0; total = 0;\n')
        for r in sel:
            iv = ''.join(str(int(X[r, k])) for k in reversed(ins))
            ov = ''.join(str(int(X[r, t])) for t, _, _ in reversed(gates))
            f.write("    in = %d'b%s; #1; total = total + 1;\n" % (len(ins), iv))
            f.write("    if (out !== %d'b%s) begin errors = errors + 1; $display(\"MISMATCH v%%0d\", total); end\n"
                    % (len(gates), ov))
        f.write('    $display("checked %%0d vectors x %d nodes: %%0d mismatches", total, errors);\n'
                % len(gates))
        f.write('    $finish;\n  end\nendmodule\n')
    print('wrote %s/tb_inline.v (%d vectors, %d inputs, %d outputs)'
          % (outdir, nvec, len(ins), len(gates)))


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'out/a20k',
         sys.argv[2] if len(sys.argv) > 2 else 'gen')
