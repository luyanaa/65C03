#!/usr/bin/env python3
"""Generate the path-model latch block for the 188 "gap" nodes (dpc lines,
clock generator, dynamic decoders) and a unit testbench that checks it against
a per-half-cycle dump.

    nx[i] = en ? (~down & up) : q[i]

en / down / up are SOPs over the gate nodes (`gin`) and the other latches (`q`).
"""
import csv
import os
import sys

import numpy as np

import nl

MAXDEPTH = 4
CAP = 512


def main():
    gendir = sys.argv[1] if len(sys.argv) > 1 else 'gen'
    prefix = sys.argv[2] if len(sys.argv) > 2 else 'out/opvec.nodes'

    p = nl.load_perfect6502()
    VSS, VCC = p['vss'], p['vcc']
    names = nl.load_v6502_names()
    nm = lambda i: names.get(i, ['n_%d' % i])[0]

    import re
    src = open(os.path.join(gendir, 'nl_cloud.v')).read()
    co = {int(x) for x in re.findall(r'assign co\[\d+\] = n\[(\d+)\];', src)}
    st = {int(m.group(1)) for m in re.finditer(r'assign n\[(\d+)\] = st\[\d+\];', src)}

    TOUCH = {}
    for (g, c1, c2) in p['transistors']:
        TOUCH.setdefault(c1, []).append((g, c2))
        TOUCH.setdefault(c2, []).append((g, c1))

    gap = [t for t in sorted(TOUCH) if t not in co and t not in st and t not in (VSS, VCC)]
    print('gap nodes: %d' % len(gap))

    def paths_of(t):
        out = []
        stack = [(t, (), (t,), 0)]
        while stack:
            node, gates, seen, depth = stack.pop()
            if depth >= MAXDEPTH:
                continue
            for g, other in TOUCH[node]:
                if g in (VSS, VCC) or other in seen:
                    continue
                ng = gates + (g,)
                if other in (VSS, VCC) or other in co or other in st or other in gap_set:
                    out.append((ng, other))
                    if len(out) >= CAP:
                        return out
                else:
                    stack.append((other, ng, seen + (other,), depth + 1))
        return out

    gap_set = set(gap)
    # --- fit each node against the dump; keep only the exact ones (they become
    #     latches; the others are either push-pull buffers or L1 residuals)
    raw = np.fromfile(prefix, dtype=np.uint8)
    X = np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :1725].astype(bool)
    n = X.shape[0] - 1
    fit = {}
    per = {}
    ref = set()
    for t in gap:
        ps = paths_of(t)
        per[t] = ps
        for gates, sink in ps:
            ref.update(gates)
            if sink not in (VSS, VCC):
                ref.add(sink)
    def node_ref(x):
        return x

    # evaluate the model per node to decide latch vs residual
    for t in gap:
        ps = per[t]
        if not ps:
            fit[t] = 10 ** 9
            continue
        en = np.zeros(n, dtype=bool)
        down = np.zeros(n, dtype=bool)
        up = np.zeros(n, dtype=bool)
        for gates_p, sink in ps:
            cond = np.ones(n, dtype=bool)
            for g in gates_p:
                # a gate that is itself one of these latches carries its value
                # from the previous sample in the RTL, so fit it that way
                cond &= (X[:-1, g] if (g in gap_set and g != t) else X[1:, g])
            en |= cond
            if sink == VSS:
                down |= cond
            elif sink == VCC:
                up |= cond
            else:
                v = X[1:, sink]
                down |= (cond & ~v)
                up |= (cond & v)
        out = np.where(en, (~down) & up, X[:-1, t])
        fit[t] = int(np.sum(out != X[1:, t]))
    keep = [t for t in gap if fit[t] == 0]
    print('latch-exact: %d / %d  (dropped: %s)'
          % (len(keep), len(gap), [(t, nm(t), fit[t]) for t in gap if fit[t]][:6]))
    with open(os.path.join(gendir, 'latch_set.txt'), 'w') as f:
        for t in keep:
            f.write('%d\n' % t)
    gap = keep
    gap_set = set(gap)
    per = {t: per[t] for t in gap}
    ref = set()
    for t in gap:
        for gates_p, sink in per[t]:
            ref.update(gates_p)
            if sink not in (VSS, VCC):
                ref.add(sink)

    gates = sorted(ref - gap_set)                  # external nodes: gin
    gidx = {g: i for i, g in enumerate(gates)}
    qidx = {t: i for i, t in enumerate(gap)}
    print('latches: %d, external gate inputs: %d' % (len(gap), len(gates)))

    def R(n):
        return ('q[%d]' % qidx[n]) if n in qidx else ('gin[%d]' % gidx[n])

    def ref_terms(ps, kind):
        terms = []
        for gates_p, sink in ps:
            cond = ' & '.join(R(g) for g in gates_p)
            if len(gates_p) > 1:
                cond = '(' + cond + ')'
            if kind == 'en':
                terms.append(cond)
            elif kind == 'down':
                if sink == VSS:
                    terms.append(cond)
                elif sink == VCC:
                    pass
                else:
                    terms.append('(%s & ~%s)' % (cond, R(sink)))
            else:
                if sink == VCC:
                    terms.append(cond)
                elif sink == VSS:
                    pass
                else:
                    terms.append('(%s & %s)' % (cond, R(sink)))
        return terms

    with open(os.path.join(gendir, 'nl_state2.v'), 'w') as f:
        f.write('// path-model latch block: %d gap nodes (dpc decoders, clock gen,\n'
                % len(gap))
        f.write('// dynamic nodes).  nx = en ? (~down & up) : q\n')
        f.write('module nl_state2(input [%d:0] gin, input [%d:0] q, output [%d:0] nx);\n'
                % (len(gates) - 1, len(qidx) - 1, len(gap) - 1))
        for i, t in enumerate(gap):
            ps = per[t]
            en = ref_terms(ps, 'en')
            dn = ref_terms(ps, 'down')
            up = ref_terms(ps, 'up')
            f.write('\n  // %s (%d): %d paths\n' % (nm(t), t, len(ps)))
            f.write('  wire en%d = %s;\n' % (i, ' | '.join(en) if en else "1'b0"))
            f.write('  wire dn%d = %s;\n' % (i, ' | '.join(dn) if dn else "1'b0"))
            f.write('  wire up%d = %s;\n' % (i, ' | '.join(up) if up else "1'b0"))
            f.write('  assign nx[%d] = en%d ? (~dn%d & up%d) : q[%d];\n' % (i, i, i, i, i))
        f.write('endmodule\n')

    with open(os.path.join(gendir, 'map_state2.csv'), 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['index', 'node', 'name', 'dir'])
        for i, g in enumerate(gates):
            w.writerow([i, g, nm(g), 'in'])
        for i, t in enumerate(gap):
            w.writerow([i, t, nm(t), 'out'])

    # ---------------- unit testbench
    with open(os.path.join(gendir, 'tb_state2.v'), 'w') as f:
        f.write('`timescale 1ns/1ps\nmodule tb_state2;\n')
        f.write('  reg [%d:0] gin;\n  reg [%d:0] q;\n  wire [%d:0] nx;\n'
                % (len(gates) - 1, len(qidx) - 1, len(gap) - 1))
        f.write('  integer errs [0:%d];\n' % (len(gap) - 1))
        f.write('  reg [7:0] bytes [0:215];\n')
        f.write('  integer fd, i, b, c, samples, bad, nodes_bad, nbad, done;\n')
        f.write('  nl_state2 dut(.gin(gin), .q(q), .nx(nx));\n')
        f.write('  initial begin\n    samples = 0; bad = 0; done = 0;\n')
        f.write('    for (i = 0; i < %d; i = i + 1) errs[i] = 0;\n' % len(gap))
        f.write('    fd = $fopen("%s", "rb");\n' % prefix)
        f.write('    while (!done) begin\n')
        f.write('      for (b = 0; b < 216; b = b + 1)\n')
        f.write('        if (!done) begin c = $fgetc(fd); if (c < 0) done = 1; else bytes[b] = c[7:0]; end\n')
        f.write('      if (!done) begin\n        samples = samples + 1;\n')
        f.write('        for (i = 0; i < 216; i = i + 1) prev[i] = bytes[i];\n')
        f.write('        for (b = 0; b < 216; b = b + 1)\n')
        f.write('          if (!done) begin c = $fgetc(fd); if (c < 0) done = 1; else bytes[b] = c[7:0]; end\n')
        f.write('        if (!done) begin\n')
        for i, g in enumerate(gates):
            f.write('          gin[%d] = bytes[%d] >> %d & 1;\n' % (i, g >> 3, g & 7))
        for i, t in enumerate(gap):
            f.write('          q[%d] = prev[%d] >> %d & 1;\n' % (i, t >> 3, t & 7))
        f.write('          #1;\n')
        for i, t in enumerate(gap):
            f.write('          if (nx[%d] !== (bytes[%d] >> %d & 1)) begin errs[%d] = errs[%d] + 1; bad = bad + 1;'
                    ' if (errs[%d] <= 2) $display("  mismatch %s (node %d) at sample %%0d", samples); end\n'
                    % (i, t >> 3, t & 7, i, i, i, nm(t), t))
        f.write('        end\n      end\n    end\n')
        f.write('    nodes_bad = 0;\n')
        f.write('    for (i = 0; i < %d; i = i + 1) if (errs[i] != 0) nodes_bad = nodes_bad + 1;\n' % len(gap))
        f.write('    $display("state2: samples=%%0d latches=%d nodes_bad=%%0d errors=%%0d", samples, nodes_bad, bad);\n'
                % len(gap))
        f.write('    nbad = 0;\n')
        f.write('    for (i = 0; i < %d; i = i + 1)\n' % len(gap))
        f.write('      if (errs[i] != 0 && nbad < 10) begin nbad = nbad + 1; $display("  latch[%%0d] errs=%%0d", i, errs[i]); end\n')
        f.write('    $finish;\n  end\n')
        f.write('  reg [7:0] prev [0:215];\n')
        f.write('endmodule\n')
    print('wrote %s/nl_state2.v + tb_state2.v + map_state2.csv' % gendir)


if __name__ == '__main__':
    main()
