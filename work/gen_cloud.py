#!/usr/bin/env python3
"""Assemble the four extracted combinational blocks into one flat cloud with
absolute netlist node numbers, and build a testbench that checks it against a
per-half-cycle node dump of a real program run.

gen/nl_cloud.v : module nl_cloud(input [S-1:0] st, output [C-1:0] co)
gen/tb_cloud.v : reads a 216-byte-per-sample dump, drives st, compares co

The transform is purely textual:  `in[k]` -> `n[<node of input k>]`,
`y[k]` -> `n[<node of output k>]`, so the equations stay exactly as extracted.

One rule is applied *before* the boundary list is built: the external input pads
(res/irq/nmi/so/clk0/rdy, `nl.external_pads()`) are boundary inputs, never
computed nodes.  A pad's driver is off-chip, so the path enumeration sees no
pull-down at all and a solver faithfully reports "always 1" -- that is how
`rdy` came out as `assign n[89] = ~1'b0;` while the other five pads survived
only because no block happened to claim them.  A pad dropped from the computed
set becomes `st[k]` if any block reads it, and its block equation is skipped by
the `seen` set, exactly like the cross-coupled latch pairs promoted below.
"""
import csv
import os
import sys

import nl

BLOCKS = [('nl_gates.v', 'map_gates.csv'), ('nl_bdd.v', 'map_bdd.csv'),
          ('pla.v', 'map_pla.csv'), ('nl_alias.v', 'map_alias.csv')]


def load_map(path):
    ins, outs = [], []
    with open(path) as f:
        for r in csv.DictReader(f):
            (ins if r['dir'] == 'in' else outs).append(
                (int(r['index']), int(r['node']), r['name']))
    return ins, outs


def pass_factors():
    """Complete the switch model for pull-up nodes.

    The path-enumeration extraction only folds in the conducting paths to VSS
    (a NOR of products).  A pull-up node can also be pulled through a pass
    transistor to *another node*; in the switch model a conducting path to a 0
    wins over the pull-up, so every such transistor contributes a factor
    ( ~gate | other ).  Returns {node: [factor, ...]}.
    """
    p = nl.load_perfect6502()
    vss, vcc = p['vss'], p['vcc']
    touch = {}
    for (g, c1, c2) in p['transistors']:
        touch.setdefault(c1, []).append((g, c2))
        touch.setdefault(c2, []).append((g, c1))
    extra = {}
    for t in range(len(p['pullup'])):
        if not p['pullup'][t]:
            continue
        fs = []
        for g, other in touch.get(t, []):
            if g in (vss, vcc):
                continue
            if other == vss:
                continue                     # already covered by the NOR form
            if other == vcc:
                fs.append('n[%d]' % g)
            else:
                fs.append('(~n[%d] | n[%d])' % (g, other))
        if fs:
            extra[t] = fs
    return extra



def sccs(dep):
    """Tarjan, iterative enough for 1725 nodes."""
    import sys as _s
    _s.setrecursionlimit(100000)
    index, low, on, stack, counter, out = {}, {}, set(), [], [0], []
    def strong(v):
        index[v] = low[v] = counter[0]; counter[0] += 1
        stack.append(v); on.add(v)
        for w in dep.get(v, ()):
            if w not in index:
                strong(w); low[v] = min(low[v], low[w])
            elif w in on:
                low[v] = min(low[v], index[w])
        if low[v] == index[v]:
            comp = []
            while True:
                w = stack.pop(); on.discard(w); comp.append(w)
                if w == v:
                    break
            out.append(comp)
    for v in list(dep):
        if v not in index:
            strong(v)
    return [c for c in out if len(c) > 1]


def main(gendir='gen', prefix='out/a20k'):
    mode = os.environ.get('PASS_FACTORS', '0')
    extra = pass_factors() if mode != '0' else {}
    print('pull-up nodes with pass connections: %d (mode=%s)' % (len(extra), mode))
    blocks = []
    for v, m in BLOCKS:
        ins, outs = load_map(os.path.join(gendir, m))
        blocks.append(dict(v=v, ins=ins, outs=outs))

    in_nodes = sorted({n for b in blocks for _, n, _ in b['ins']})
    out_nodes = []
    dup = []
    for b in blocks:
        for _, n, nm in b['outs']:
            if n in out_nodes:
                dup.append((n, nm, b['v']))
            else:
                out_nodes.append(n)
    # ---- external input pads are boundary inputs, not computed nodes -------
    # (see the docstring; SPEC.md 9.9.7: `rdy` was the one pad a block claimed,
    #  and it came out as the constant `~1'b0`, which made node 958 -- the pad's
    #  own drain -- constant too and left the RDY chain dead.)
    pads = nl.external_pads()
    pad_nodes = set(pads.values())
    pad_drop = sorted(n for n in out_nodes if n in pad_nodes)
    if pad_drop:
        nm_of = {n: k for k, n in pads.items()}
        print('external pads dropped from the computed set: %s'
              % ', '.join('%s=%d' % (nm_of[n], n) for n in pad_drop))
        print('  their block equations are skipped, they become st[k]')
        out_nodes = [n for n in out_nodes if n not in pad_nodes]
    st = [n for n in in_nodes if n not in set(out_nodes)]
    unref = sorted(n for n in pad_drop if n not in st)
    if unref:
        print('  note: pad(s) %s are read by no block (no port emitted)' % unref)
    # a node that is state must not also be computed: the cross-coupled pairs
    # (#NMIP/NMIP, n_330/n_807, n_854/n_975, ...) are latches by construction
    # combinational loops are static latch pairs: they are state, so keep one
    # node of each SCC as a boundary input and let the rest be computed
    dep = {}
    for b in blocks:
        imap = {i: n for i, n, _ in b['ins']}
        omap = {i: n for i, n, _ in b['outs']}
        for line in open(os.path.join(gendir, b['v'])):
            t = line.strip()
            if not t.startswith('assign') or 'y[' not in t:
                continue
            k = int(t[t.index('y[') + 2:t.index(']', t.index('y['))])
            refs = set()
            i = 0
            while True:
                i = t.find('in[', i)
                if i < 0:
                    break
                j = t.index(']', i)
                refs.add(imap[int(t[i + 3:j])])
                i = j + 1
            dep.setdefault(omap[k], set()).update(refs)
    loops = sccs(dep)
    promoted = []
    for c in loops:
        keep = min(c)
        promoted.append((keep, sorted(set(c) - {keep})))
    if promoted:
        print('static latch pairs: %d, promoting one node of each' % len(promoted))
        for k, rest in promoted:
            print('   state %-6d <- loop with %s' % (k, rest))
        flat = {k for k, _ in promoted}
        out_nodes = [n for n in out_nodes if n not in flat]
        in_nodes = sorted(set(in_nodes) | flat)
        st = [n for n in in_nodes if n not in set(out_nodes)]
    if extra:
        # a factor t -> (gate, other) adds edges; if they close a loop the
        # node cannot be written as implications and needs a real net merge
        kept = dict(extra)
        for it in range(20):
            g = {q: set(dep.get(q, set())) for q in dep}
            for t, fs in kept.items():
                for f in fs:
                    for ref in [int(x) for x in __import__('re').findall(r'n\[(\d+)\]', f)]:
                        g.setdefault(t, set()).add(ref)
            bad = [set(c) for c in sccs(g) if len(c) > 1]
            drop = set().union(*bad) if bad else set()
            drop &= set(kept)
            if not drop:
                break
            for t in drop:
                kept.pop(t, None)
        print('  pass factors applied to %d nodes, %d dropped (would close a loop)'
              % (len(kept), len(extra) - len(kept)))
        dropped = sorted(set(extra) - set(kept))
        if dropped:
            import nl as _nl
            nms = _nl.load_v6502_names()
            print('  needs net merge:', [(t, nms.get(t, ['n_%d' % t])[0]) for t in dropped])
        extra = kept
    overlap = [n for n in out_nodes if n in set(st)]
    if overlap:
        print('state nodes dropped from the computed set: %d %s'
              % (len(overlap), overlap))
        out_nodes = [n for n in out_nodes if n not in set(st)]
    print('block outputs      : %d (%d duplicates)' % (len(out_nodes), len(dup)))
    print('referenced inputs  : %d' % len(in_nodes))
    print('state/boundary in  : %d' % len(st))
    print('outputs that are also inputs of another block: %d'
          % sum(1 for n in out_nodes if n in set(in_nodes)))
    if dup:
        print('DUPLICATE outputs  :', dup[:8])

    with open(os.path.join(gendir, 'nl_cloud.v'), 'w') as f:
        f.write('// assembled cloud: %d boundary inputs, %d computed nodes\n'
                % (len(st), len(out_nodes)))
        f.write('// flat, absolute netlist node numbers; equations unchanged\n')
        f.write('module nl_cloud(input [%d:0] st, output [%d:0] co);\n'
                % (len(st) - 1, len(out_nodes) - 1))
        f.write('  wire [1724:0] n;\n')
        for i, node in enumerate(st):
            f.write('  assign n[%d] = st[%d];\n' % (node, i))
        seen = {'assign n[%d]' % n for n in st}   # state inputs are not re-driven
        for b in blocks:
            imap = {i: n for i, n, _ in b['ins']}
            omap = {i: n for i, n, _ in b['outs']}
            f.write('\n  // ---- %s\n' % b['v'])
            for line in open(os.path.join(gendir, b['v'])):
                s = line.strip()
                if not s.startswith('assign'):
                    continue
                # replace y[k] -> n[out], in[k] -> n[in]
                s = s.replace('  //', '\t//')
                head, _, comment = s.partition('\t//')
                out = []
                i = 0
                while i < len(head):
                    if head.startswith('in[', i):
                        j = head.index(']', i)
                        k = int(head[i + 3:j])
                        out.append('n[%d]' % imap[k])
                        i = j + 1
                    elif head.startswith('y[', i):
                        j = head.index(']', i)
                        k = int(head[i + 2:j])
                        out.append('n[%d]' % omap[k])
                        i = j + 1
                    else:
                        out.append(head[i])
                        i += 1
                eq = ''.join(out)
                tgt = eq.split('=')[0].strip()
                # append the pass-transistor factors for this node
                tname = tgt[7:].strip() if tgt.startswith('assign ') else tgt
                if tname.startswith('n[') and int(tname[2:tname.index(']')]) in extra:
                    t = int(tname[2:tname.index(']')])
                    lhs, _, rhs = eq.partition('=')
                    rhs = rhs.strip()
                    if rhs.endswith(';'):
                        rhs = rhs[:-1]
                    eq = '%s= (%s) & %s;' % (lhs, rhs.strip(),
                                             ' & '.join(extra[t]))
                if tgt in seen:
                    continue
                seen.add(tgt)
                f.write('  %s  // %s\n' % (eq, comment.strip()))
        for j, node in enumerate(out_nodes):
            f.write('  assign co[%d] = n[%d];\n' % (j, node))
        f.write('endmodule\n')

    # ---- verification testbench
    N = len(out_nodes)
    with open(os.path.join(gendir, 'tb_cloud.v'), 'w') as f:
        f.write('`timescale 1ns/1ps\nmodule tb_cloud;\n')
        f.write('  reg [%d:0] st;\n  wire [%d:0] co;\n' % (len(st) - 1, N - 1))
        f.write('  reg [7:0] bytes [0:215];\n')
        f.write('  integer errs [0:%d];\n' % (N - 1))
        f.write('  integer fd, i, b, c, samples, bad, nodes_bad, nbad, done, skip, limit;\n')
        f.write('  reg keep;\n')
        f.write('  reg [1023:0] fname;\n')
        f.write('  nl_cloud dut(.st(st), .co(co));\n')
        f.write('  initial begin\n')
        f.write('    samples = 0; nodes_bad = 0; bad = 0; done = 0;\n')
        f.write('    if (!$value$plusargs("skip=%d", skip)) skip = 0;\n')
        f.write('    if (!$value$plusargs("limit=%d", limit)) limit = 4000;\n')
        f.write('    for (i = 0; i < %d; i = i + 1) errs[i] = 0;\n' % N)
        f.write('    if (!$value$plusargs("dump=%s", fname)) fname = "'
                + prefix + '.nodes";\n')
        f.write('    fd = $fopen(fname, "rb");\n')
        f.write('    if (fd == 0) begin $display("cannot open dump"); $finish; end\n')
        f.write('    while (!done) begin\n')
        f.write('      c = 0;\n')
        f.write('      for (b = 0; b < 216; b = b + 1)\n')
        f.write('        if (!done) begin\n')
        f.write('          c = $fgetc(fd);\n')
        f.write('          if (c < 0) done = 1; else bytes[b] = c[7:0];\n')
        f.write('        end\n')
        f.write('      if (!done) begin\n')
        f.write('        samples = samples + 1;\n')
        f.write('        keep = (samples > skip);\n')
        for i, node in enumerate(st):
            f.write('        st[%d] = bytes[%d] >> %d & 1;\n' % (i, node >> 3, node & 7))
        f.write('        #1;\n')
        for j, node in enumerate(out_nodes):
            f.write('        if (keep && co[%d] !== (bytes[%d] >> %d & 1)) begin errs[%d] = errs[%d] + 1; bad = bad + 1;'
                    ' if (errs[%d] <= 4) $display("  mismatch co[%d] node %d at sample %%0d", samples); end\n'
                    % (j, node >> 3, node & 7, j, j, j, j, node))
        f.write('        if (samples - skip >= limit) done = 1;\n')
        f.write('      end\n')
        f.write('    end\n')
        f.write('    for (i = 0; i < %d; i = i + 1) if (errs[i] != 0) nodes_bad = nodes_bad + 1;\n' % N)
        f.write('    $display("cloud: samples=%%0d (checked %%0d) nodes=%d nodes_bad=%%0d errors=%%0d", samples, samples - skip, nodes_bad, bad);\n' % N)
        f.write('    nbad = 0;\n')
        f.write('    for (i = 0; i < %d; i = i + 1)\n' % N)
        f.write('      if (errs[i] != 0 && nbad < 15) begin nbad = nbad + 1; $display("  co[%%0d] errs=%%0d", i, errs[i]); end\n')
        f.write('    $finish;\n  end\nendmodule\n')
    print('wrote %s/nl_cloud.v + tb_cloud.v' % gendir)


if __name__ == '__main__':
    main(*(sys.argv[1:3] if len(sys.argv) > 2 else ()))
