"""M3: emit the decode PLA as a NOR array and verify it in Icarus.

Every extracted decode line is  y = ~(l1 | l2 | ... | ln):  a NOR of literals, which
is the classic 6502 form (both polarities of each IR bit are available, so a NOR of
literals realises a product term).
"""
import csv
import os
import sys
import numpy as np
import nl
from sp_extract import Net, lits, size

NODES = 1725


def collect_pla(p, nm):
    net = Net(p)
    out = []
    for t in range(NODES):
        if not p['pullup'][t]:
            continue
        internal = [m for g, m in net.touch[t] if m not in (net.vcc, net.vss)]
        if not all(len(net.touch[m]) <= 2 for m in internal):
            continue
        e = net.sp(t, net.vss, {t})
        if e is None:
            continue
        if len(lits(e)) > 14 or size(e) > 30:
            continue
        name = nm(t).lstrip('#~')
        if not name.startswith(('op', 'x_op', 'T')):
            continue
        # expression must be a plain OR of single literals
        def flat(x):
            if x[0] == 'lit':
                return [x[1]]
            if x[0] == 'or':
                a, b = flat(x[1]), flat(x[2])
                return None if a is None or b is None else a + b
            return None
        f = flat(e)
        if f is None:
            continue
        out.append((t, name, sorted(set(f))))
    return out


def main(prefix, outdir):
    p = nl.load_perfect6502()
    names = nl.load_v6502_names()
    nm = lambda i: names.get(i, ['n_%d' % i])[0]
    pla = collect_pla(p, nm)
    used = sorted(set(l for _, _, ls in pla for l in ls))
    lidx = {l: i for i, l in enumerate(used)}
    print('PLA lines: %d, literals: %d, total literals in array: %d'
          % (len(pla), len(used), sum(len(ls) for _, _, ls in pla)))
    # index -> netlist node mapping, so the blocks can be re-assembled
    with open(os.path.join(outdir, 'map_pla.csv'), 'w', newline='') as fm:
        import csv as _csv
        w = _csv.writer(fm)
        w.writerow(['index', 'node', 'name', 'dir'])
        for i, n in enumerate(used):
            w.writerow([i, n, nm(n), 'in'])
        for i, n in enumerate([t for t, _, _ in pla]):
            w.writerow([i, n, nm(n), 'out'])


    os.makedirs(outdir, exist_ok=True)
    with open(os.path.join(outdir, 'pla_table.csv'), 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['id', 'name', 'n_literals', 'literals', 'literal_ids'])
        for t, name, ls in pla:
            w.writerow([t, name, len(ls), ' | '.join(nm(l) for l in ls),
                        ' '.join(str(l) for l in ls)])

    with open(os.path.join(outdir, 'pla.v'), 'w') as f:
        f.write('// decode array extracted from netlist_6502.h\n')
        f.write('// %d lines, %d literals, y[i] = ~(sum of its literals)\n' % (len(pla), len(used)))
        f.write('module pla(input [%d:0] lit, output [%d:0] y);\n' % (len(used) - 1, len(pla) - 1))
        for i, (t, name, ls) in enumerate(pla):
            f.write('  assign y[%d] = ~(%s);  // %s\n'
                    % (i, ' | '.join('lit[%d]' % lidx[l] for l in ls), name))
        f.write('endmodule\n')

    raw = np.fromfile(prefix + '.nodes', dtype=np.uint8)
    X = np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES][0::2]
    sel = np.linspace(0, X.shape[0] - 1, 24).astype(int)
    with open(os.path.join(outdir, 'tb_pla.v'), 'w') as f:
        f.write('`timescale 1ns/1ps\nmodule tb;\n')
        f.write('  reg [%d:0] lit;\n  wire [%d:0] y;\n  integer errors, total;\n'
                % (len(used) - 1, len(pla) - 1))
        f.write('  pla dut(.lit(lit), .y(y));\n  initial begin\n    errors = 0; total = 0;\n')
        for r in sel:
            lv = ''.join(str(int(X[r, l])) for l in reversed(used))
            yv = ''.join(str(int(X[r, t])) for t, _, _ in reversed(pla))
            f.write("    lit = %d'b%s; #1; total = total + 1;\n" % (len(used), lv))
            f.write("    if (y !== %d'b%s) begin errors = errors + 1; $display(\"MISMATCH %%0d\", total); end\n"
                    % (len(pla), yv))
        f.write('    $display("PLA: %%0d vectors x %d lines: %%0d mismatches", total, errors);\n' % len(pla))
        f.write('    $finish;\n  end\nendmodule\n')
    print('wrote', outdir)


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'out/a20k',
         sys.argv[2] if len(sys.argv) > 2 else 'gen')
