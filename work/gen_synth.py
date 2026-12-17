#!/usr/bin/env python3
"""Build the synthesisable model from the already-verified blocks.

Inputs (all produced and verified by earlier steps):

    gen/nl_state_main_settled.v + gen/map_state_main_settled.csv   385 latches
    gen/nl_state2.v            + gen/map_state2.csv                132 latches

The 385-latch block references 264 *settled* partners, which is a level-sensitive
loop (fine for the netlist, not for synthesis).  This script

  1. parses the en/down/up equations,
  2. finds the combinational SCCs of the "settled" reference graph,
  3. picks, per SCC, an acyclic orientation (a *level assignment*) with the
     smallest measured error against the dump,
  4. emits two flavours of the whole 517-latch model:
        gen/nl6502_synth_ff.v      one clock  + clock enable  (modern flow)
        gen/nl6502_synth_latch.v   two-phase non-overlapping latches (1 um flow)
     plus testbenches, port maps and the cut list.

Acceptance: no combinational loop, and the per-half-cycle dump must be
reproduced for >= 99.5% of the node-samples.
"""
import csv
import itertools
import os
import re
import sys
from collections import defaultdict

import numpy as np

NODES = 1725


# ---------------------------------------------------------------- parsing
def parse_module(vfile, mapfile):
    src = open(vfile).read()
    ins, outs, insname, outsname = {}, {}, {}, {}
    for r in csv.DictReader(open(mapfile)):
        i, nd = int(r['index']), int(r['node'])
        if r['dir'] == 'in':
            ins[i] = nd
            insname[nd] = r['name']
        else:
            outs[i] = nd
            outsname[nd] = r['name']
    expr = {}
    for m in re.finditer(r'wire (en|dn|up)(\d+) = (.*?);', src, re.S):
        expr.setdefault(int(m.group(2)), {})[m.group(1)] = m.group(3).strip()
    names = {}
    for m in re.finditer(r'// (\S+) \((\d+)\): \d+ paths', src):
        names[int(m.group(2))] = m.group(1)
    order = sorted(expr)
    if len(order) != len(outs):
        raise SystemExit('%s: %d expr sets for %d outputs' % (vfile, len(order), len(outs)))
    return dict(ins=ins, outs=outs, expr=expr, order=order,
                insname=insname, outsname=outsname, names=names)


def retok(text, om, maps):
    """rewrite gin[i]/q[i]/nx[i] into the unified G/Q/N namespace"""
    def rep(m):
        kind, idx = m.group(1), int(m.group(2))
        node = om[kind][idx]
        return '%s[%d]' % ({'gin': 'G', 'q': 'Q', 'nx': 'N'}[kind], node)
    return re.sub(r'(gin|q|nx)\[(\d+)\]', rep, text)


# ---------------------------------------------------------------- data
def load_dump(path):
    raw = np.fromfile(path, dtype=np.uint8)
    return np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES].astype(bool)


def main():
    dump = sys.argv[1] if len(sys.argv) > 1 else 'out/opvec.nodes'
    gendir = 'gen'

    main_blk = parse_module(os.path.join(gendir, 'nl_state_main_settled.v'),
                            os.path.join(gendir, 'map_state_main_settled.csv'))
    gap_blk = parse_module(os.path.join(gendir, 'nl_state2.v'),
                           os.path.join(gendir, 'map_state2.csv'))

    # unify on netlist node numbers
    # union of the two latch sets; 107 nodes are modelled by both blocks, so a
    # preference has to be made (DUPE=gap keeps the acyclic q-convention)
    qnodes = sorted(set(main_blk['outs'].values()) | set(gap_blk['outs'].values()))
    DUPE = os.environ.get('DUPE', 'gap')
    qidx = {nd: i for i, nd in enumerate(qnodes)}
    gnodes = sorted(set(main_blk['ins'].values()) | set(gap_blk['ins'].values()))
    X0 = None
    gidx = {nd: i for i, nd in enumerate(gnodes)}
    names = {}
    names.update(main_blk['insname']); names.update(main_blk['outsname'])
    names.update(gap_blk['insname']); names.update(gap_blk['outsname'])
    nm = lambda i: names.get(i, 'n_%d' % i)

    # expression strings in unified namespace: G[node] / Q[node] / N[node]
    E_main, E_gap = {}, {}
    for blk, tgt in ((main_blk, E_main), (gap_blk, E_gap)):
        om = dict(gin=blk['ins'], q=blk['outs'], nx=blk['outs'])
        for i in blk['order']:
            nd = blk['outs'][i]
            tgt[nd] = {k: retok(blk['expr'][i][k], om,
                                dict(gin=gidx, q=qidx, nx=qidx)) for k in ('en', 'dn', 'up')}
    E = {}
    for nd in qnodes:
        first, second = (E_main, E_gap) if DUPE == 'main' else (E_gap, E_main)
        E[nd] = first.get(nd) or second[nd]
    print('duplicated nodes: %d (preferring %s)' % (len(E_main) + len(E_gap) - len(E), DUPE))

    # ---- cross-block references: a node that is a latch of the *other* block
    # cannot stay an external input.  The gap block is exact with its own refs
    # read at k-1 and is placed at level 0, so:
    #     main -> gap : read the gap latch's new value  (N)
    #     gap  -> main: read the main latch's previous  (Q)
    main_q = set(main_blk['outs'].values())
    gap_q = set(gap_blk['outs'].values())
    XSIDE = os.environ.get('XSIDE', 'gap_level0')   # gap_level0 | main_level0
    cross = {'main_to_gap': 0, 'gap_to_main': 0}
    for nd, e in E.items():
        for kind in ('en', 'dn', 'up'):
            def rep(m, nd=nd):
                node = int(m.group(2))
                if node in main_q and node in gap_q:      # defensive
                    return 'Q[%d]' % node
                if nd in main_q and node in gap_q:
                    cross['main_to_gap'] += 1
                    return ('N[%d]' if XSIDE == 'gap_level0' else 'Q[%d]') % node
                if nd in gap_q and node in main_q:
                    cross['gap_to_main'] += 1
                    return ('Q[%d]' if XSIDE == 'gap_level0' else 'N[%d]') % node
                return m.group(0)
            e[kind] = re.sub(r'(G|N)\[(\d+)\]', rep, e[kind])

    X = load_dump(dump)
    n = X.shape[0] - 1
    print('dump %s: %d samples' % (dump, n))
    print('%d latches (%d main + %d gap), %d external gate inputs'
          % (len(qnodes), len(main_blk['order']), len(gap_blk['order']), len(gnodes)))

    G = {nd: X[1:, nd] for nd in gnodes}
    Q = {nd: X[:-1, nd] for nd in qnodes}
    N = {nd: X[1:, nd] for nd in qnodes}          # settled partner value

    def ev(nd, cut):
        """one latch, teacher forced; cut = set of partner nodes read at k-1"""
        e = E[nd]
        env = dict(G); env.update(Q)
        for p in qnodes:
            env[p] = Q[p] if p in cut else N[p]
        def sub(txt):
            return re.sub(r'([GQN])\[(\d+)\]', lambda m: 'env[%s]' % m.group(2), txt)
        def py(t):
            return t.replace('&', '&').replace('|', '|').replace('~', '~')
        # numpy bool arrays: & | ~ work with verilog precedence ( ~ > & > | )
        en = eval(py(sub(e['en'])), {'env': env, '__builtins__': {}}, {})
        if not np.any(en):
            return Q[nd]
        dn = eval(py(sub(e['dn'])), {'env': env, '__builtins__': {}}, {})
        up = eval(py(sub(e['up'])), {'env': env, '__builtins__': {}}, {})
        return np.where(en, ~dn & up, Q[nd])

    # baseline: everything settled -> must be exact for all 517
    print('cross refs: %s' % cross)
    base_bad = {nd: int(np.sum(ev(nd, set()) != N[nd])) for nd in qnodes}
    print('baseline (teacher forced, no cut): %d / %d exact'
          % (sum(1 for v in base_bad.values() if v == 0), len(qnodes)))
    _bad = sorted(((nd, v) for nd, v in base_bad.items() if v), key=lambda x: -x[1])
    print('  baseline bad %d, worst %s' % (len(_bad), [(nm(a), b) for a, b in _bad[:6]]))
    print('  bad in gap set: %d, in main set: %d'
          % (sum(1 for nd, v in _bad if nd in gap_q), sum(1 for nd, v in _bad if nd in main_q)))

    # ---------- reference graph + SCCs (only main block has N references)
    refs = defaultdict(set)
    for nd in qnodes:
        for kind in ('en', 'dn', 'up'):
            for m in re.finditer(r'N\[(\d+)\]', E[nd][kind]):
                refs[nd].add(int(m.group(1)))

    import networkx as nx
    Gr = nx.DiGraph()
    Gr.add_nodes_from(qnodes)
    for nd, rs in refs.items():
        for r in rs:
            Gr.add_edge(nd, r)
    sccs = [c for c in nx.strongly_connected_components(Gr) if len(c) > 1]
    print('combinational SCCs: %d, nodes %d' % (len(sccs), len(set().union(*sccs)) if sccs else 0))

    # ---------- per-SCC best acyclic orientation (level assignment)
    memo = {}

    def cost(nd, cut):
        key = (nd, frozenset(cut & refs[nd]))
        if key not in memo:
            memo[key] = int(np.sum(ev(nd, cut) != N[nd]))
        return memo[key]

    cut_all = set()
    before_tot = after_tot = 0
    for scc in sorted(sccs, key=len):
        members = sorted(scc)
        pairs = sorted({(t, g) for t in members for g in refs[t] if g in scc})
        before = sum(cost(t, set()) for t in members)
        before_tot += before
        best = None
        combos = (itertools.product([0, 1], repeat=len(pairs)) if len(pairs) <= 14
                  else [tuple([0] * len(pairs)), tuple([1] * len(pairs))])
        for combo in combos:
            succ = defaultdict(list)
            for (t, g), b in zip(pairs, combo):
                if not b:
                    succ[t].append(g)
            colour, ok = {}, True
            for root in members:
                if colour.get(root):
                    continue
                colour[root] = 1
                stack = [(root, iter(succ[root]))]
                while stack and ok:
                    u, it = stack[-1]
                    v = next(it, None)
                    if v is None:
                        colour[u] = 2
                        stack.pop()
                        continue
                    c = colour.get(v, 0)
                    if c == 1:
                        ok = False
                        break
                    if c == 0:
                        colour[v] = 1
                        stack.append((v, iter(succ[v])))
            if not ok:
                continue
            cut = {g for (t, g), b in zip(pairs, combo) if b}
            e = sum(cost(t, cut) for t in members)
            if best is None or e < best[0]:
                best = (e, cut)
        if best is None:
            print('  !! cluster of %d nodes cannot be oriented' % len(members))
            continue
        after_tot += best[0]
        cut_all |= best[1]
        print('  cluster %2d nodes: errors %4d -> %4d  (cut %d refs)'
              % (len(members), before, best[0], len(best[1])))

    per = {nd: cost(nd, cut_all) for nd in qnodes}
    exact = sum(1 for v in per.values() if v == 0)
    tot_err = sum(per.values())
    print('after level assignment: exact %d / %d, node-sample errors %d / %d = %.3f%%'
          % (exact, len(qnodes), tot_err, len(qnodes) * n, 100.0 * tot_err / (len(qnodes) * n)))
    worst = sorted(((nd, v) for nd, v in per.items() if v), key=lambda x: -x[1])[:8]
    print('worst: %s' % [(nm(a), b) for a, b in worst])

    # ---------- phase of each latch (which half-cycle it is written in)
    phase = {}
    for nd in qnodes:
        e = E[nd]
        env = dict(G); env.update(Q); env.update(N)
        en = eval(re.sub(r'([GQN])\[(\d+)\]', lambda m: 'env[%s]' % m.group(2), e['en']),
                  {'env': env, '__builtins__': {}}, {})
        idx = np.nonzero(en)[0]
        if len(idx) == 0:
            phase[nd] = 'never'
        else:
            par = (idx + 1) % 2          # parity of the *sample number*
            even = idx[par == 0]
            odd = idx[par == 1]
            if len(even) == 0:
                phase[nd] = 'phi2'
            elif len(odd) == 0:
                phase[nd] = 'phi1'
            else:
                # majority, 'both' if really mixed
                phase[nd] = 'phi1' if even.size >= odd.size else 'phi2'
    hist = defaultdict(int)
    for v in phase.values():
        hist[v] += 1
    print('phase histogram: %s' % dict(hist))

    # the latch flavour keeps phase-disjoint edges (a latch pair in phi1/phi2 can
    # never be transparent together); only same-phase SCC edges must be cut
    in_scc = set().union(*sccs) if sccs else set()
    cut_latch = {g for t in in_scc for g in refs[t]
                 if g in in_scc and phase.get(t) == phase.get(g)}
    latch_bad = {nd: cost(nd, cut_latch) for nd in qnodes}
    latch_exact = sum(1 for v in latch_bad.values() if v == 0)
    print('latch flavour (same-phase edges cut): exact %d / %d, errors %d (%.3f%%)'
          % (latch_exact, len(qnodes), sum(latch_bad.values()),
             100.0 * sum(latch_bad.values()) / (len(qnodes) * n)))


    # ---------- emit
    def resolve(nd, txt, mode, cut_all):
        """mode 'ff' -> kept refs read d[..], cut refs read q[..]
           mode 'latch' -> everything reads q[..] (level ordered)"""
        def rep(m):
            kind, k = m.group(1), int(m.group(2))
            if kind == 'G':
                return 'gin[%d]' % gidx[k]
            if kind == 'Q':
                return 'q[%d]' % qidx[k]
            if mode == 'ff' and k not in cut_all:
                return 'd[%d]' % qidx[k]
            return 'q[%d]' % qidx[k]
        return re.sub(r'([GQN])\[(\d+)\]', rep, txt)

    nq, ng = len(qnodes), len(gnodes)
    hdr = ('// %s  --  %d latches, %d external combinational inputs\n'
           '// generated by work/gen_synth.py from the verified path model\n')

    # ---- FF flavour
    path_ff = os.path.join(gendir, 'nl6502_synth_ff.v')
    with open(path_ff, 'w') as f:
        f.write(hdr % ('single clock + clock enable (modern flow)', nq, ng))
        f.write('module nl6502_synth_ff(input clk, input load, input [%d:0] q_init,\n'
                '                      input [%d:0] gin, output reg [%d:0] q);\n'
                % (nq - 1, ng - 1, nq - 1))
        f.write('  wire [%d:0] d;\n' % (nq - 1))
        for nd in qnodes:
            i = qidx[nd]
            f.write('\n  // %s (%d), phase %s\n' % (nm(nd), nd, phase[nd]))
            f.write('  wire en%d = %s;\n' % (i, resolve(nd, E[nd]['en'], 'ff', cut_all)))
            f.write('  wire dn%d = %s;\n' % (i, resolve(nd, E[nd]['dn'], 'ff', cut_all)))
            f.write('  wire up%d = %s;\n' % (i, resolve(nd, E[nd]['up'], 'ff', cut_all)))
            f.write('  assign d[%d] = en%d ? (~dn%d & up%d) : q[%d];\n' % (i, i, i, i, i))
        f.write('\n  always @(posedge clk)\n    if (load) q <= q_init;\n    else q <= d;\n')
        f.write('endmodule\n')

    # ---- latch flavour (two non-overlapping phases)
    path_l = os.path.join(gendir, 'nl6502_synth_latch.v')
    with open(path_l, 'w') as f:
        f.write(hdr % ('two-phase non-overlapping latches (1 um flow)', nq, ng))
        f.write('module nl6502_synth_latch(input phi1, input phi2, input load,\n'
                '                          input [%d:0] q_init, input [%d:0] gin,\n'
                '                          output reg [%d:0] q);\n' % (nq - 1, ng - 1, nq - 1))
        for nd in qnodes:
            i = qidx[nd]
            ph = 'phi1' if phase[nd] != 'phi2' else 'phi2'
            f.write('\n  // %s (%d), phase %s\n' % (nm(nd), nd, phase[nd]))
            f.write('  wire en%d = %s;\n' % (i, resolve(nd, E[nd]['en'], 'latch', cut_latch)))
            f.write('  wire dn%d = %s;\n' % (i, resolve(nd, E[nd]['dn'], 'latch', cut_latch)))
            f.write('  wire up%d = %s;\n' % (i, resolve(nd, E[nd]['up'], 'latch', cut_latch)))
            f.write('  always @* if (load) q[%d] = q_init[%d];\n'
                    '           else if (en%d & %s) q[%d] = ~dn%d & up%d;\n'
                    % (i, i, i, ph, i, i, i))
        f.write('endmodule\n')

    # ---- port maps + cut list
    with open(os.path.join(gendir, 'map_synth.csv'), 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['index', 'node', 'name', 'dir', 'phase'])
        for i, nd in enumerate(gnodes):
            w.writerow([i, nd, nm(nd), 'in', ''])
        for i, nd in enumerate(qnodes):
            w.writerow([i, nd, nm(nd), 'out', phase[nd]])
    with open(os.path.join(gendir, 'synth_cuts.csv'), 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['dst', 'src', 'dname', 'sname', 'errors_without_cut'])
        for nd in qnodes:
            for g in sorted(refs[nd]):
                if g in cut_all:
                    w.writerow([nd, g, nm(nd), nm(g), cost(nd, set())])

    # ---------- testbenches
    def emit_tb(path, module, flavour):
        with open(path, 'w') as f:
            f.write('`timescale 1ns/1ps\nmodule tb;\n')
            f.write('  reg clk = 0, phi = 0, load = 0;\n')
            f.write('  reg [%d:0] gin;\n  reg [%d:0] q_init;\n  wire [%d:0] q;\n'
                    % (ng - 1, nq - 1, nq - 1))
            f.write('  reg [7:0] bytes [0:215];\n  reg [7:0] prev [0:215];\n')
            f.write('  reg [255*8:1] fname;\n')
            f.write('  integer fd, b, c, k, samples, errors, done;\n')
            f.write('  reg [%d:0] dq;\n  reg [%d:0] mask;\n' % (nq - 1, nq - 1))
            if flavour == 'ff':
                f.write('  nl6502_synth_ff dut(.clk(clk), .load(load), .q_init(q_init), .gin(gin), .q(q));\n')
            else:
                f.write('  nl6502_synth_latch dut(.phi1(phi), .phi2(~phi), .load(load),\n'
                        '                            .q_init(q_init), .gin(gin), .q(q));\n')
            f.write('  initial begin\n')
            f.write('    if (!$value$plusargs("dump=%%s", fname)) fname = "%s";\n' % dump)
            f.write('    fd = $fopen(fname, "rb");\n')
            f.write('    errors = 0; samples = 0; mask = 0;\n')
            f.write('    for (b = 0; b < 216; b = b + 1) begin c = $fgetc(fd); prev[b] = c[7:0]; end\n')
            f.write('    q_init = {%s};\n'
                    % ', '.join('prev[%d][%d]' % (nd >> 3, nd & 7) for nd in reversed(qnodes)))
            f.write('    load = 1; #1 %s load = 0;\n'
                    % ('clk = 1; #1 clk = 0; #1;' if flavour == 'ff' else ''))
            f.write('    done = 0;\n')
            f.write('    while (!done) begin\n')
            f.write('      for (b = 0; b < 216; b = b + 1)\n')
            f.write('        if (!done) begin c = $fgetc(fd); if (c < 0) done = 1; else bytes[b] = c[7:0]; end\n')
            f.write('      if (!done) begin\n')
            f.write('        samples = samples + 1;\n')
            f.write('        gin = {%s};\n'
                    % ', '.join('bytes[%d][%d]' % (nd >> 3, nd & 7) for nd in reversed(gnodes)))
            if flavour == 'ff':
                f.write('        #1 clk = 1; #1 clk = 0; #1;\n')
            else:
                f.write('        phi = samples[0]; #1;\n')
            f.write('        dq = q ^ {%s};\n'
                    % ', '.join('bytes[%d][%d]' % (nd >> 3, nd & 7) for nd in reversed(qnodes)))
            f.write('        errors = errors + $countones(dq);\n')
            f.write('        mask = mask | dq;\n')
            f.write('      end\n    end\n')
            f.write('    $display("%s: samples=%%0d nodes_bad=%%0d errors=%%0d node_samples=%%.3f%%%%",\n'
                    '             samples, $countones(mask), errors,\n'
                    '             100.0 * errors / (samples * %d));\n' % (module, nq))
            f.write('    $finish;\n  end\nendmodule\n')

    emit_tb(os.path.join(gendir, 'tb_synth_ff.v'), 'ff', 'ff')
    emit_tb(os.path.join(gendir, 'tb_synth_latch.v'), 'latch', 'latch')
    print('wrote %s, %s, testbenches, map_synth.csv, synth_cuts.csv' % (path_ff, path_l))


if __name__ == '__main__':
    main()
