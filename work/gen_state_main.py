#!/usr/bin/env python3
"""Generate the main state block (the 385 exactly-fittable state bits).

Same flow and conventions as gen_state_path.py:

    nx[i] = en ? (~down & up) : q[i]

Differences vs the gap block:

  * sinks may be VSS, VCC, a computed node (cloud) or another state bit;
  * a gate that is itself one of *these* latches is read from `nx` of that
    latch (it settled in the same half cycle) -- unless that would create a
    combinational cycle, in which case it falls back to `q` (and the node is
    flagged as degraded).

Emits gen/nl_state_main.v, gen/tb_state_main.v, gen/map_state_main.csv,
gen/state_main_fit.csv.
"""
import csv
import os
import re
import sys

import numpy as np

import nl

import os as _os

NODES = 1725
MAXDEPTH = int(os.environ.get('MAXDEPTH', '4'))
CAP = int(os.environ.get('CAP', '512'))


def load_dump(path):
    raw = np.fromfile(path, dtype=np.uint8)
    return np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES].astype(bool)


def main():
    gendir = sys.argv[1] if len(sys.argv) > 1 else 'gen'
    prefix = sys.argv[2] if len(sys.argv) > 2 else 'out/opvec.nodes'

    p = nl.load_perfect6502()
    VSS, VCC = p['vss'], p['vcc']
    names = nl.load_v6502_names()
    nm = lambda i: names.get(i, ['n_%d' % i])[0]

    rows = list(csv.DictReader(open(os.path.join(gendir, 'state_table.csv'))))
    state = {int(r['id']) for r in rows} | {297, 330, 854}
    state -= {VSS, VCC}

    src = open(os.path.join(gendir, 'nl_cloud.v')).read()
    comp = {int(x) for x in re.findall(r'assign co\[\d+\] = n\[(\d+)\];', src)}
    gap = {int(x.strip()) for x in open(os.path.join(gendir, 'latch_set.txt')) if x.strip()}

    TOUCH = {}
    for (g, c1, c2) in p['transistors']:
        TOUCH.setdefault(c1, []).append((g, c2))
        TOUCH.setdefault(c2, []).append((g, c1))

    sinks_ok = state | comp | gap | {VSS, VCC}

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
                if other in sinks_ok:
                    out.append((ng, other))
                    if len(out) >= CAP:
                        return out
                else:
                    stack.append((other, ng, seen + (other,), depth + 1))
        return out

    X = load_dump(prefix)
    n = X.shape[0] - 1
    print('dump %s: %d samples' % (prefix, n))

    # RULE=same  : gates and sinks at the settled sample (teacher-forced; the
    #              same-phase clusters are level loops that oscillate under a
    #              pure level evaluation)
    # RULE=own   : every reference that is one of these latches is read from q
    #              (previous sample) -> acyclic, synthesizable, deterministic
    RULE = _os.environ.get('RULE', 'own')
    SUF = _os.environ.get('SUF', '')
    print('rule: %s' % RULE)
    fit = {}
    per = {}
    edge = {}          # t -> set of own-set drivers whose *new* value is used
    for t in sorted(state):
        ps = paths_of(t)
        per[t] = ps
        if not ps:
            fit[t] = 10 ** 9
            continue
        en = np.zeros(n, dtype=bool)
        down = np.zeros(n, dtype=bool)
        up = np.zeros(n, dtype=bool)
        cs = []
        for gates, _sink in ps:
            c = np.ones(n, dtype=bool)
            for g in gates:
                if RULE == 'own' and g in state:
                    c &= X[:-1, g]
                else:
                    c &= X[1:, g]
            cs.append(c)
            en |= c
        drv = set()
        for (gates, sink), c in zip(ps, cs):
            if sink == VSS:
                down |= c
            elif sink == VCC:
                up |= c
            else:
                v = (X[:-1, sink] if (RULE == 'own' and sink in state)
                     else X[1:, sink])
                down |= (c & ~v)
                up |= (c & v)
                if sink in state:
                    drv.add(sink)
        out = np.where(en, (~down) & up, X[:-1, t])
        fit[t] = int(np.sum(out != X[1:, t]))
        edge[t] = drv

    keep = [t for t in sorted(state) if fit[t] == 0]
    print('exactly fittable state bits: %d / %d' % (len(keep), len(state)))
    drophist = {}
    for t in state:
        if fit[t]:
            drophist[fit[t]] = drophist.get(fit[t], 0) + 1
    print('dropped (%d): smallest errors %s'
          % (len(state) - len(keep), sorted(drophist.items())[:6]))

    # ---------- break combinational cycles among kept latches
    keep_set = set(keep)
    order = {t: i for i, t in enumerate(keep)}

    # every own-set latch referenced by t (as a gate or as a driver) must be
    # read from its *new* value (it settled in the same half cycle); break the
    # references that would close a combinational cycle.
    refs_own = {}
    for t in keep:
        r = set()
        for gates, sink in per[t]:
            r.update(g for g in gates if g in keep_set and g != t)
            if sink in keep_set and sink != t:
                r.add(sink)
        refs_own[t] = r

    nc_edge = {t: set() for t in keep}

    def reaches(start, goal):
        stack = [start]
        seen = set()
        while stack:
            u = stack.pop()
            if u == goal:
                return True
            if u in seen:
                continue
            seen.add(u)
            for v in nc_edge.get(u, ()):
                if v not in seen:
                    stack.append(v)
        return False

    # The 6502 has small same-phase *transparent clusters* (e.g. one bit slice
    # {pch, sb, adh, alua, s, idb}); within a cluster every node reads the
    # others' settled value, which is a level-sensitive loop that the netlist
    # resolves by relaxing to a fixed point.  An event-driven Verilog simulator
    # does exactly the same, so the edges are kept by default and only broken
    # when BREAK_CYCLES=1 (needed for synthesis-like consumers).
    BREAK = _os.environ.get('BREAK_CYCLES', '0') == '1'
    broken = []
    for t in keep:
        for g in sorted(refs_own[t]):
            if RULE == 'own':
                broken.append((t, g))
                continue
            if BREAK and reaches(g, t):
                broken.append((t, g))
                continue
            nc_edge[t].add(g)
    print('nx edges: %d, broken to q: %d %s'
          % (sum(len(v) for v in nc_edge.values()), len(broken),
             [(nm(a), nm(b)) for a, b in broken[:6]]))

    degr = {}
    for t, g in broken:
        degr.setdefault(t, set()).add(g)
    for t in keep:
        degr.setdefault(t, set())

    # refit the degraded nodes with the broken edge read from q, to record the cost
    def evaluate(ps, t, use_q):
        en = np.zeros(n, dtype=bool)
        down = np.zeros(n, dtype=bool)
        up = np.zeros(n, dtype=bool)
        cs = []
        for gates, _sink in ps:
            c = np.ones(n, dtype=bool)
            for g in gates:
                c &= (X[:-1, g] if g in use_q else X[1:, g])
            cs.append(c)
            en |= c
        for (gates, sink), c in zip(ps, cs):
            if sink == VSS:
                down |= c
            elif sink == VCC:
                up |= c
            else:
                v = X[:-1, sink] if sink in use_q else X[1:, sink]
                down |= (c & ~v)
                up |= (c & v)
        return np.where(en, (~down) & up, X[:-1, t])

    cost = {}
    for t in keep:
        use_q = set(degr[t])
        if use_q:
            cost[t] = int(np.sum(evaluate(per[t], t, use_q) != X[1:, t]))
        else:
            cost[t] = 0
    print('degraded nodes: %d, total extra errors: %d'
          % (sum(1 for v in cost.values() if v), sum(cost.values())))

    # ---------- machine-readable description of the RTL decisions (for
    # independent cross-checks in Python)
    with open(os.path.join(gendir, 'state_main_paths%s.csv' % SUF), 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['dst', 'gates', 'sink'])
        for t in keep:
            for gates, sink in per[t]:
                w.writerow([t, ' '.join(str(g) for g in gates), sink])
    with open(os.path.join(gendir, 'state_main_edges%s.csv' % SUF), 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['dst', 'src', 'kind'])
        for t in keep:
            for g in sorted(nc_edge[t]):
                w.writerow([t, g, 'nx'])
            for g in sorted(degr[t]):
                w.writerow([t, g, 'q'])

    # ---------- port map
    refs = set()
    for t in keep:
        for gates, sink in per[t]:
            refs.update(gates)
            if sink not in (VSS, VCC):
                refs.add(sink)
    qlist = keep
    gin = sorted(refs - keep_set - {VSS, VCC})
    gidx = {g: i for i, g in enumerate(gin)}
    qidx = {t: i for i, t in enumerate(qlist)}
    print('latches %d, external gate inputs %d' % (len(qlist), len(gin)))

    def R(g, t):
        if g in qidx:
            if g in nc_edge[t]:
                return 'nx[%d]' % qidx[g]
            return 'q[%d]' % qidx[g]
        return 'gin[%d]' % gidx[g]

    def terms(t, kind):
        out = []
        for gates, sink in per[t]:
            cond = ' & '.join(R(g, t) for g in gates)
            if len(gates) > 1:
                cond = '(' + cond + ')'
            if kind == 'en':
                out.append(cond)
            elif kind == 'down':
                if sink == VSS:
                    out.append(cond)
                elif sink == VCC:
                    pass
                else:
                    out.append('(%s & ~%s)' % (cond, R(sink, t)))
            else:
                if sink == VCC:
                    out.append(cond)
                elif sink == VSS:
                    pass
                else:
                    out.append('(%s & %s)' % (cond, R(sink, t)))
        return out

    path = os.path.join(gendir, 'nl_state_main%s.v' % SUF)
    with open(path, 'w') as f:
        f.write('// main state block: %d latches (charge nodes of the 6502 netlist)\n'
                % len(qlist))
        f.write('// nx = en ? (~down & up) : q     (0 dominance on the data side)\n')
        f.write('module nl_state_main(input [%d:0] gin, input [%d:0] q, output [%d:0] nx);\n'
                % (len(gin) - 1, len(qlist) - 1, len(qlist) - 1))
        for i, t in enumerate(qlist):
            ps = per[t]
            en = terms(t, 'en')
            dn = terms(t, 'down')
            up = terms(t, 'up')
            f.write('\n  // %s (%d): %d paths%s\n'
                    % (nm(t), t, len(ps),
                       '  [q-edges: %s]' % ' '.join(nm(g) for g in sorted(degr[t])) if degr[t] else ''))
            f.write('  wire en%d = %s;\n' % (i, ' | '.join(en) if en else "1'b0"))
            f.write('  wire dn%d = %s;\n' % (i, ' | '.join(dn) if dn else "1'b0"))
            f.write('  wire up%d = %s;\n' % (i, ' | '.join(up) if up else "1'b0"))
            f.write('  assign nx[%d] = en%d ? (~dn%d & up%d) : q[%d];\n' % (i, i, i, i, i))
        f.write('endmodule\n')

    with open(os.path.join(gendir, 'state_main_fit%s.csv' % SUF), 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['id', 'name', 'paths', 'kept', 'bad_same', 'nx_edges', 'q_edges', 'bad_rtl'])
        for t in sorted(state):
            w.writerow([t, nm(t), len(per.get(t, [])), int(t in keep_set), fit.get(t, -1),
                        ' '.join(nm(g) for g in sorted(nc_edge.get(t, ()))),
                        ' '.join(nm(g) for g in sorted(degr.get(t, ()))),
                        cost.get(t, '')])

    with open(os.path.join(gendir, 'map_state_main%s.csv' % SUF), 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['index', 'node', 'name', 'dir'])
        for i, g in enumerate(gin):
            w.writerow([i, g, nm(g), 'in'])
        for i, t in enumerate(qlist):
            w.writerow([i, t, nm(t), 'out'])

    # ---------- unit testbench
    tb = os.path.join(gendir, 'tb_state_main%s.v' % SUF)
    with open(tb, 'w') as f:
        f.write('`timescale 1ns/1ps\nmodule tb_state_main;\n')
        f.write('  reg [%d:0] gin;\n  reg [%d:0] q;\n  wire [%d:0] nx;\n'
                % (len(gin) - 1, len(qlist) - 1, len(qlist) - 1))
        f.write('  integer errs [0:%d];\n' % (len(qlist) - 1))
        f.write('  reg [7:0] bytes [0:215];\n')
        f.write('  reg [255*8:1] fname;\n')
        f.write('  integer fd, i, b, c, samples, bad, nodes_bad, nbad, done;\n')
        f.write('  nl_state_main dut(.gin(gin), .q(q), .nx(nx));\n')
        f.write('  initial begin\n')
        f.write('    if (!$value$plusargs("dump=%%s", fname)) fname = "%s";\n' % prefix)
        f.write('    samples = 0; bad = 0; done = 0;\n')
        f.write('    for (i = 0; i < %d; i = i + 1) errs[i] = 0;\n' % len(qlist))
        f.write('    fd = $fopen(fname, "rb");\n')
        f.write('    while (!done) begin\n')
        f.write('      for (b = 0; b < 216; b = b + 1)\n')
        f.write('        if (!done) begin c = $fgetc(fd); if (c < 0) done = 1; else prev[b] = c[7:0]; end\n')
        f.write('      if (!done) begin\n        samples = samples + 1;\n')
        f.write('        for (b = 0; b < 216; b = b + 1)\n')
        f.write('          if (!done) begin c = $fgetc(fd); if (c < 0) done = 1; else bytes[b] = c[7:0]; end\n')
        f.write('        if (!done) begin\n')
        # assign the whole vectors in one go: a bit-by-bit assignment would
        # re-evaluate the (385 output) latch network once per bit
        f.write('          gin = {%s};\n'
                % ', '.join('bytes[%d][%d]' % (g >> 3, g & 7) for g in reversed(gin)))
        f.write('          q = {%s};\n'
                % ', '.join('prev[%d][%d]' % (t >> 3, t & 7) for t in reversed(qlist)))
        f.write('          #1;\n')
        for i, t in enumerate(qlist):
            f.write('          if (nx[%d] !== (bytes[%d] >> %d & 1)) begin errs[%d] = errs[%d] + 1; bad = bad + 1;'
                    ' if (errs[%d] <= 2) $display("  mismatch %s (node %d) at sample %%0d", samples); end\n'
                    % (i, t >> 3, t & 7, i, i, i, nm(t), t))
        f.write('        end\n      end\n    end\n')
        f.write('    nodes_bad = 0;\n')
        f.write('    for (i = 0; i < %d; i = i + 1) if (errs[i] != 0) nodes_bad = nodes_bad + 1;\n' % len(qlist))
        f.write('    $display("state_main: samples=%%0d latches=%d nodes_bad=%%0d errors=%%0d", samples, nodes_bad, bad);\n'
                % len(qlist))
        f.write('    nbad = 0;\n')
        f.write('    for (i = 0; i < %d; i = i + 1)\n' % len(qlist))
        f.write('      if (errs[i] != 0 && nbad < 12) begin nbad = nbad + 1; $display("  latch[%0d] errs=%0d", i, errs[i]); end\n')
        f.write('    $finish;\n  end\n')
        f.write('  reg [7:0] prev [0:215];\nendmodule\n')

    print('wrote %s + tb + csv' % path)


if __name__ == '__main__':
    main()
