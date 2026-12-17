"""M2: emit synthesizable Verilog for the extracted static gates and check it
against the netlist trace with Icarus Verilog.

Outputs (in gen/):
  nl_gates.v : one `assign` per netlist node (614 nodes), inputs = the nodes that
               those expressions depend on
  vec.tv     : sampled trace vectors (binary strings)
  tb.v       : testbench that replays vec.tv and counts mismatches
"""
import os
import sys
import numpy as np
import nl
from sp_extract import Net, lits, size

NODES = 1725


def ev(e, val):
    if e[0] == 'lit':
        return val[e[1]]
    a, b = ev(e[1], val), ev(e[2], val)
    return (a & b) if e[0] == 'and' else (a | b)


def expr_v(e, idx):
    if e[0] == 'lit':
        return 'in[%d]' % idx[e[1]]
    op = '&' if e[0] == 'and' else '|'
    return '(%s %s %s)' % (expr_v(e[1], idx), op, expr_v(e[2], idx))


def collect(p, prefix):
    net = Net(p)
    raw = np.fromfile(prefix + '.nodes', dtype=np.uint8)
    X = np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES][0::2].astype(np.uint8)
    gates = []
    for t in range(NODES):
        if not p['pullup'][t]:
            continue
        internal = [m for g, m in net.touch[t] if m not in (net.vcc, net.vss)]
        if not all(len(net.touch[m]) <= 2 for m in internal):
            continue
        e = net.sp(t, net.vss, {t})
        if e is None:
            continue
        s = sorted(lits(e))
        if len(s) > 12 or size(e) > 24:
            continue
        if not np.array_equal(1 - ev(e, {k: X[:, k] for k in s}), X[:, t]):
            continue
        gates.append((t, e, s))
    return X, gates


def main(prefix, outdir, max_vec=2000):
    p = nl.load_perfect6502()
    names = nl.load_v6502_names()
    nmap = {}
    csv = os.path.join(outdir, 'name_table.csv')
    if os.path.exists(csv):
        import csv as _csv
        for row in _csv.DictReader(open(csv)):
            nmap[int(row['id'])] = row['name']

    X, gates = collect(p, prefix)
    ins = sorted(set(k for _, _, s in gates for k in s))
    idx = {n: i for i, n in enumerate(ins)}
    os.makedirs(outdir, exist_ok=True)

    def nname(i):
        return nmap.get(i) or (names.get(i, ['n_%d' % i])[0].lstrip('#~'))

    with open(os.path.join(outdir, 'nl_gates.v'), 'w') as f:
        f.write('// generated from netlist_6502.h and 20k cycles of simulation\n')
        f.write('// %d netlist nodes, %d distinct inputs\n' % (len(gates), len(ins)))
        f.write('module nl_gates(input [%d:0] in, output [%d:0] out);\n' % (len(ins) - 1, len(gates) - 1))
        for i, (t, e, s) in enumerate(gates):
            f.write('  assign out[%d] = ~%s;  // %s\n' % (i, expr_v(e, idx), nname(t)))
        f.write('endmodule\n')

    n = min(X.shape[0], max_vec)
    sel = np.linspace(0, X.shape[0] - 1, n).astype(int)
    with open(os.path.join(outdir, 'vec.tv'), 'w') as f:
        for r in sel:
            f.write(''.join(str(int(X[r, k])) for k in ins) + ' ' +
                    ''.join(str(int(X[r, t])) for t, _, _ in gates) + '\n')

    with open(os.path.join(outdir, 'tb.v'), 'w') as f:
        f.write('`timescale 1ns/1ps\nmodule tb;\n')
        f.write('  reg [%d:0] in;\n  wire [%d:0] out;\n' % (len(ins) - 1, len(gates) - 1))
        f.write('  reg [%d:0] tin;\n  reg [%d:0] texp;\n' % (len(ins) - 1, len(gates) - 1))
        f.write('  integer fd, n, errors, total;\n')
        f.write('  nl_gates dut(.in(in), .out(out));\n')
        f.write('  initial begin\n    errors = 0; total = 0;\n')
        f.write('    fd = $fopen("%s/vec.tv", "r");\n' % outdir)
        f.write('    if (fd == 0) begin $display("no vec.tv"); $finish; end\n')
        f.write('    while (!$feof(fd)) begin\n')
        f.write('      n = $fscanf(fd, "%%b %%b\\n", tin, texp);\n')
        f.write('      if (n == 2) begin\n        in = tin; #1;\n')
        f.write('        if (out !== texp) begin\n          errors = errors + 1;\n')
        f.write('          if (errors < 5) $display("MISMATCH v%0d: %b != %b", total, out, texp);\n')
        f.write('        end\n        total = total + 1;\n      end\n    end\n')
        f.write('    $display("checked %0d vectors x %d nodes: %0d mismatches", total, errors);\n')
        f.write('    $finish;\n  end\nendmodule\n')

    print('generated %d nodes from %d inputs -> %s' % (len(gates), len(ins), outdir))
    print('  nl_gates.v / tb.v / vec.tv (%d vectors)' % n)


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'out/a20k',
         sys.argv[2] if len(sys.argv) > 2 else 'gen')
