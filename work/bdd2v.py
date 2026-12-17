"""Emit the BDD-solved nodes (1037 pull-up nodes total) as ITE netlists and verify.

ITE form:  w = sel ? hi : lo   -- exactly how synthesis maps a function, and it keeps
the structure readable (each BDD node is one 2:1 mux).
"""
import os
import sys
import numpy as np
import nl
from topo_extract import main as solve
from path_extract import collect


def emit_bdd(b, f, idx, wires, counter):
    """Return the wire name for BDD node f, emitting equations as we go."""
    if f == b.FALSE:
        return "1'b0"
    if f == b.TRUE:
        return "1'b1"
    if f in wires:
        return wires[f]
    var, lo, hi = b.nodes[f]
    lname = emit_bdd(b, lo, idx, wires, counter)
    hname = emit_bdd(b, hi, idx, wires, counter)
    name = 'w%d' % counter[0][0]
    counter[0][0] += 1
    counter[1].append('  assign %s = in[%d] ? %s : %s;' % (name, idx[var], hname, lname))
    wires[f] = name
    return name


def main(prefix, outdir, nvec=24):
    new_sym = solve(prefix)
    X, done, p = collect(prefix)
    names = nl.load_v6502_names()
    nm = lambda i: names.get(i, ['n_%d' % i])[0]

    # inputs: every variable used by any BDD
    used = sorted({v for _, b, f, _ in new_sym for v in b.support(f)})
    idx = {v: i for i, v in enumerate(used)}
    print('BDD nodes: %d, distinct inputs: %d' % (len(new_sym), len(used)))
    # index -> netlist node mapping, so the blocks can be re-assembled
    with open(os.path.join(outdir, 'map_bdd.csv'), 'w', newline='') as fm:
        import csv as _csv
        w = _csv.writer(fm)
        w.writerow(['index', 'node', 'name', 'dir'])
        for i, n in enumerate(used):
            w.writerow([i, n, nm(n), 'in'])
        for i, n in enumerate([q for q, _, _, _ in new_sym]):
            w.writerow([i, n, nm(n), 'out'])


    body = []
    outs = []
    gcount = [0]
    for q, b, f, sup in new_sym:
        counter = [gcount, []]
        root = emit_bdd(b, f, idx, {}, counter)
        body += counter[1]
        outs.append((q, root))

    os.makedirs(outdir, exist_ok=True)
    with open(os.path.join(outdir, 'nl_bdd.v'), 'w') as fh:
        fh.write('// ITE netlists for %d nodes solved by BDD fixed point\n' % len(outs))
        fh.write('module nl_bdd(input [%d:0] in, output [%d:0] y);\n' % (len(used) - 1, len(outs) - 1))
        for line in body:
            fh.write(line + '\n')
        for i, (q, root) in enumerate(outs):
            fh.write('  assign y[%d] = ~%s;  // %s\n' % (i, root, nm(q)))
        fh.write('endmodule\n')

    sel = np.linspace(0, X.shape[0] - 1, nvec).astype(int)
    with open(os.path.join(outdir, 'tb_bdd.v'), 'w') as fh:
        fh.write('`timescale 1ns/1ps\nmodule tb;\n')
        fh.write('  reg [%d:0] in;\n  wire [%d:0] y;\n  integer errors, total;\n' % (len(used) - 1, len(outs) - 1))
        fh.write('  nl_bdd dut(.in(in), .y(y));\n  initial begin\n    errors = 0; total = 0;\n')
        for r in sel:
            iv = ''.join(str(int(X[r, k])) for k in reversed(used))
            yv = ''.join(str(int(X[r, q])) for q, _ in reversed(outs))
            fh.write("    in = %d'b%s; #1; total = total + 1;\n" % (len(used), iv))
            fh.write("    if (y !== %d'b%s) begin errors = errors + 1; if (errors<4) $display(\"MISMATCH %%0d\", total); end\n"
                     % (len(outs), yv))
        fh.write('    $display("BDD: %%0d vectors x %d nodes: %%0d mismatches", total, errors);\n' % len(outs))
        fh.write('    $finish;\n  end\nendmodule\n')
    print('wrote %s/nl_bdd.v + tb_bdd.v (%d mux equations)' % (outdir, len(body)))


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'out/a20k',
         sys.argv[2] if len(sys.argv) > 2 else 'gen')
