"""Emit the 62 alias pass-nodes as assign statements and verify in Icarus."""
import os
import sys
import numpy as np
import nl
from pass_extract import main as run

NODES = 1725


def main(prefix, outdir, nvec=24):
    exact, _, _ = run(prefix)
    names = nl.load_v6502_names()
    nm = lambda i: names.get(i, ['n_%d' % i])[0]
    raw = np.fromfile(prefix + '.nodes', dtype=np.uint8)
    X = np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES][0::2]

    ins = sorted({c for _, S, _ in exact for c in S})
    idx = {v: i for i, v in enumerate(ins)}
    # index -> netlist node mapping, so the blocks can be re-assembled
    with open(os.path.join(outdir, 'map_alias.csv'), 'w', newline='') as fm:
        import csv as _csv
        w = _csv.writer(fm)
        w.writerow(['index', 'node', 'name', 'dir'])
        for i, n in enumerate(ins):
            w.writerow([i, n, nm(n), 'in'])
        for i, n in enumerate([q for q, _, _ in exact]):
            w.writerow([i, n, nm(n), 'out'])

    os.makedirs(outdir, exist_ok=True)
    with open(os.path.join(outdir, 'nl_alias.v'), 'w') as f:
        f.write('// %d pass nodes that are plain aliases of a driven node\n' % len(exact))
        f.write('module nl_alias(input [%d:0] in, output [%d:0] y);\n' % (len(ins) - 1, len(exact) - 1))
        for i, (q, S, table) in enumerate(exact):
            terms = []
            for code, val in sorted(table.items()):
                if not val:
                    continue
                bits = [(code >> (len(S) - 1 - k)) & 1 for k in range(len(S))]
                terms.append('(' + ' & '.join(('in[%d]' % idx[S[k]]) if b else ('~in[%d]' % idx[S[k]])
                                              for k, b in enumerate(bits)) + ')')
            expr = ' | '.join(terms) if terms else "1'b0"
            f.write('  assign y[%d] = %s;  // %s\n' % (i, expr, nm(q)))
        f.write('endmodule\n')

    sel = np.linspace(0, X.shape[0] - 1, nvec).astype(int)
    with open(os.path.join(outdir, 'tb_alias.v'), 'w') as f:
        f.write('`timescale 1ns/1ps\nmodule tb;\n')
        f.write('  reg [%d:0] in;\n  wire [%d:0] y;\n  integer errors, total;\n' % (len(ins) - 1, len(exact) - 1))
        f.write('  nl_alias dut(.in(in), .y(y));\n  initial begin\n    errors = 0; total = 0;\n')
        for r in sel:
            iv = ''.join(str(int(X[r, k])) for k in reversed(ins))
            yv = ''.join(str(int(X[r, q])) for q, _, _ in reversed(exact))
            f.write("    in = %d'b%s; #1; total = total + 1;\n" % (len(ins), iv))
            f.write("    if (y !== %d'b%s) begin errors = errors + 1; end\n" % (len(exact), yv))
        f.write('    $display("alias: %%0d vectors x %d nodes: %%0d mismatches", total, errors);\n' % len(exact))
        f.write('    $finish;\n  end\nendmodule\n')
    print('wrote %s/nl_alias.v (%d aliases, %d inputs)' % (outdir, len(exact), len(ins)))


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'out/a20k',
         sys.argv[2] if len(sys.argv) > 2 else 'gen')
