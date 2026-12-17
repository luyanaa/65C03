#!/usr/bin/env python3
"""ab_probe.py -- per-half-cycle address-bus bisector for the extracted model.

The free-running cosim (gen/tb_cosim.v) only reports a total error count and the
first bad node; it cannot say *which* node of the address path went wrong first.
This script generates a copy of that testbench which dumps the model's whole
1725-bit node vector, bit by bit, once per half cycle, and then diffs it against
the golden switch-level dump record by record.  It reproduces the official
yardstick exactly (errors=15557 on the committed model), so the per-node detail
below is the same run, not a nearby one.

    python3 ab_probe.py                     # model gen/nl6502_seq.v
    SEQ=/tmp/nl_x.v python3 ab_probe.py     # a variant model
    DUMP=<file>  python3 ab_probe.py        # golden trace (default out/m2.nodes)
    PIN=adh,idb python3 ab_probe.py         # teacher-force those latches only

`PIN` replaces the capture of the named latches by the golden bit (a measurement
variant of the model, not a change of the model): it answers "how many of the
15557 errors live behind this block?".

Outputs (work/out/):
    out/ab_probe.nd    "<h> <16 ab bits, ab0 first> <1725 node bits>", one line/half
    out/ab_probe.txt   per-node error counts

Why bit by bit: Icarus 12 mis-reports very wide vectors printed with %h (see the
docstring of analyze_rdy_cosim.py), so every bit is written with %0d.

The RTL's `v[a:b]` bit index equals the netlist node number, and the golden
record's node n is byte n>>3, bit n&7 -- the convention of both testbenches.
"""
import csv
import os
import re
import subprocess
import sys

GOLD = os.environ.get('DUMP', 'out/m2.nodes')
SEQ = os.environ.get('SEQ', 'gen/nl6502_seq.v')
PINSPEC = os.environ.get('PIN', '')
ND = os.environ.get('ND', 'out/ab_probe.nd')
TB = '/tmp/tb_ab.v'
VVP = '/tmp/tb_ab.vvp'
DUT = '/tmp/nl_ab_dut.v'
NODES = 1725

AB = [268, 451, 1340, 211, 435, 736, 887, 1493,
      230, 148, 1443, 399, 1237, 349, 672, 195]     # ab0..ab15 (nl6502_flat.v)

BUSES = [('ab', ['ab%d' % i for i in range(16)]),
         ('pcl', ['pcl%d' % i for i in range(8)]),
         ('pch', ['pch%d' % i for i in range(8)]),
         ('adl', ['adl%d' % i for i in range(8)]),
         ('adh', ['adh%d' % i for i in range(8)]),
         ('sb', ['sb%d' % i for i in range(8)]),
         ('idb', ['idb%d' % i for i in range(8)])]


# ------------------------------------------------------------------ node tables
def load_tables():
    flat = open('gen/nl6502_flat.v').read()
    # nodes ordered by q index (the load port's bit order); node order and q
    # order are *not* the same permutation -- see gen_force_tb.py, table('q', qn)
    qn = [nd for _q, nd in sorted((int(b), int(a)) for a, b in
          re.findall(r'assign nd\[(\d+)\] = q\[(\d+)\];\s*// latch', flat))]
    rmap = {}
    for m in re.finditer(r'assign nd\[(\d+)\] = resid_in\[(\d+)\];', flat):
        rmap[int(m.group(2))] = int(m.group(1))
    rn = [rmap[i] for i in range(len(rmap))]
    pn = {}
    for m in re.finditer(r"assign nd\[(\d+)\] = do_dn(\d) \? 1'b0", flat):
        pn[int(m.group(2))] = int(m.group(1))
    return qn, sorted(rn), pn


def name_of():
    return {int(r['node']): r['name'] for r in csv.DictReader(open('gen/flat_residual.csv'))}


def produced_nodes():
    """the set the cosim counts as 'modelled' (= compare list of gen_cosim_tb.py)"""
    ids = {'in': {}, 'out': {}}
    for r in csv.DictReader(open('gen/map_synth.csv')):
        ids[r['dir']][int(r['index'])] = int(r['node'])
    resid = set(int(r['node']) for r in csv.DictReader(open('gen/flat_residual.csv'))
                if r['owner'] == 'resid') - {558, 657}
    prod = set()
    for r in csv.DictReader(open('gen/map_buf.csv')):
        if r['dir'] == 'out':
            prod.add(int(r['node']))
    src = open('gen/nl_cloud.v').read()
    for m in re.finditer(r'assign co\[\d+\] = n\[(\d+)\];', src):
        prod.add(int(m.group(1)))
    prod |= set(ids['out'].values())
    prod.add(89)          # rdy is a boundary input now; gen/tb_cosim.v compares it too
    return sorted(prod - resid)


# ------------------------------------------------------------------ pinning
def pin_nodes():
    """PIN=adh,idb,q4,13 -- latch groups or q indices to hold at the golden value."""
    if not PINSPEC:
        return []
    import try_slot
    g = try_slot.groups()
    attr = {int(r['q_index']): int(r['node']) for r in csv.DictReader(open('gen/latch_attr.csv'))}
    out = set()
    for part in PINSPEC.split(','):
        part = part.strip()
        if not part:
            continue
        if part.lower().startswith('!'):
            sub = part[1:].lower()
            if sub.startswith('q') and sub[1:].isdigit():
                out -= {attr[int(sub[1:])]}
            else:
                out -= set(attr[q] for q in g[sub])
        elif part.lower() in g:
            out |= set(attr[q] for q in g[part.lower()])
        elif part.startswith('q') and part[1:].isdigit():
            out.add(attr[int(part[1:])])
        else:
            out.add(int(part))
    return sorted(out)


def make_pin_model(pins):
    """copy the model, add `input [n-1:0] pin` and replace each pinned capture
    `v[NODE] = d_K;` by `v[NODE] = pin[i];`.  Measurement variant only."""
    src = open(SEQ).read()
    flat = open('gen/nl6502_flat.v').read()
    qn = [nd for _q, nd in sorted((int(b), int(a)) for a, b in
          re.findall(r'assign nd\[(\d+)\] = q\[(\d+)\];\s*// latch', flat))]
    kof = {q: node for q, node in enumerate(qn)}
    src = src.replace('input [182:0] resid_in',
                      'input [%d:0] pin, input [182:0] resid_in' % (len(pins) - 1), 1)
    for i, node in enumerate(pins):
        k = [k for k in kof if kof[k] == node][0]
        old = '      v[%d] = d_%d;' % (node, k)
        assert old in src, old
        src = src.replace(old, '      v[%d] = pin[%d];   // ab_probe: teacher-forced' % (node, i))
    open(DUT, 'w').write(src)
    return DUT


# ------------------------------------------------------------------ testbench
def gen_tb(qn, rn, pn, pins):
    qinit = ', '.join('gold[%d][%d]' % (n >> 3, n & 7) for n in reversed(qn))
    resid = ', '.join('bytes[%d][%d]' % (n >> 3, n & 7) for n in reversed(rn))
    pin_decl = ('  reg [%d:0] pin;\n' % (len(pins) - 1)) if pins else ''
    pin_port = (', .pin(pin)') if pins else ''
    preset = ''
    if pins:
        preset = '\n        ' + '\n        '.join(
            'pin[%d] = bytes[%d][%d];' % (i, n >> 3, n & 7) for i, n in enumerate(pins))
    tb = """// generated by work/ab_probe.py
`timescale 1ns/1ps
module tb;
  reg clk = 0, rst = 1, clk0 = 1, load = 0;
  reg irq = 1, nmi = 1, rdy = 1, so = 0;
  reg [7:0] din;
  wire [7:0] dout, oe;
  wire [15:0] ab;
  wire we, sync;
  wire [409:0] q_dbg;
  wire [1724:0] nd_dbg;
  reg [182:0] resid_in;
  reg [409:0] q_init;
  reg [7:0] mem [0:65535];
  reg [7:0] bytes [0:215];
  reg [7:0] gold [0:215];
  reg [255*8:1] fname;
  reg [255*8:1] nname;
  integer fd, fn, b, c, h, k, done;
%(PINDECL)s
  nl6502_flat dut(.clk(clk), .rst(rst), .load(load), .q_init(q_init),
                  .din(din), .dout(dout), .oe(oe), .ab(ab), .we(we), .sync(sync),
                  .clk0(clk0), .irq(irq), .nmi(nmi), .res(~rst), .rdy(rdy), .so(so),
                  .resid_in(resid_in), .q_dbg(q_dbg), .nd_dbg(nd_dbg)%(PINPORT)s);

  initial begin
    if (!$value$plusargs("dump=%%s", fname)) fname = "%(GOLD)s";
    if (!$value$plusargs("nd=%%s", nname)) nname = "%(ND)s";
    $readmemh("gen/cosim_mem.hex", mem);
    fd = $fopen(fname, "rb");
    fn = $fopen(nname, "w");
    if (fd == 0) begin $display("cannot open golden"); $finish; end
    for (b = 0; b < 216; b = b + 1) begin c = $fgetc(fd); gold[b] = c[7:0]; end
    q_init = {%(QINIT)s};
    resid_in = 183'b0; din = 8'h00;
    load = 1; clk = 1; #1 clk = 0; #1; load = 0;
    rst = 0; din = 8'h00;
    $fwrite(fn, "0 ");
    for (k = 0; k < 16; k = k + 1) $fwrite(fn, "%%0d", ab[k]);
    $fwrite(fn, " ");
    for (k = 0; k < 1725; k = k + 1) $fwrite(fn, "%%0d", nd_dbg[k]);
    $fwrite(fn, "\\n");
    done = 0; h = 0;
    while (!done) begin
      for (b = 0; b < 216; b = b + 1)
        if (!done) begin c = $fgetc(fd); if (c < 0) done = 1; else bytes[b] = c[7:0]; end
      if (!done) begin
        h = h + 1;
        if (we) din = mem[ab]; else mem[ab] = dout;
        resid_in = {%(RESID)s};%(PRESET)s
        clk0 = ~clk0; #1 clk = 1; #1 clk = 0; #1;
        $fwrite(fn, "%%0d ", h);
        for (k = 0; k < 16; k = k + 1) $fwrite(fn, "%%0d", ab[k]);
        $fwrite(fn, " ");
        for (k = 0; k < 1725; k = k + 1) $fwrite(fn, "%%0d", nd_dbg[k]);
        $fwrite(fn, "\\n");
        for (b = 0; b < 216; b = b + 1) gold[b] = bytes[b];
      end
    end
    $display("ab_probe: half_cycles=%%0d", h);
    $fclose(fn);
    $finish;
  end
endmodule
""" % dict(GOLD=GOLD, ND=ND, QINIT=qinit, RESID=resid, PINDECL=pin_decl,
           PINPORT=pin_port, PRESET=preset)
    open(TB, 'w').write(tb)


# ------------------------------------------------------------------ run
def run():
    qn, rn, pn = load_tables()
    pins = pin_nodes()
    print('latches %d  residual %d  pads %d  pinned %d' % (len(qn), len(rn), len(pn), len(pins)))
    dut = make_pin_model(pins) if pins else SEQ
    gen_tb(qn, rn, pn, pins)
    subprocess.run(['iverilog', '-g2012', '-o', VVP, '-s', 'tb', TB, dut], check=True)
    r = subprocess.run(['vvp', VVP, '+dump=' + GOLD, '+nd=' + ND],
                       check=True, capture_output=True, text=True)
    print(r.stdout.strip())


# ------------------------------------------------------------------ analysis
def records(path=GOLD):
    d = open(path, 'rb').read()
    return [d[i:i + 216] for i in range(0, len(d), 216)]


def tbit(rec, n):
    return (rec[n >> 3] >> (n & 7)) & 1


def mbit(bits, n):
    """model bit; 'x'/'z' counts as *not equal* to anything, like Verilog !=="""
    c = bits[n]
    return int(c) if c in '01' else None


def main():
    if '--no-run' not in sys.argv:
        run()
    G = records()
    rows = [l.split() for l in open(ND) if l.strip()]
    model = [(int(f[0]), f[1], f[2]) for f in rows]
    nm = name_of()
    prod = produced_nodes()
    pins = set(pin_nodes())
    print('golden records %d, model rows %d, compare nodes %d, pinned nodes %d'
          % (len(G), len(model), len(prod), len(pins)))

    # ---- error accounting, same definition as gen/tb_cosim.v (h = 1..N)
    nerr = {n: 0 for n in prod}
    tot = 0
    for h, abm, bits in model:
        if h >= len(G) or h == 0:      # row 0 is the load state; tb_cosim starts at h=1
            continue
        g = G[h]
        for n in prod:
            if n in pins:
                continue
            if mbit(bits, n) != tbit(g, n):
                nerr[n] += 1
                tot += 1
    bad = [n for n in prod if nerr[n]]
    print('errors=%d  nodes_with_errors=%d of %d' % (tot, len(bad), len(prod)))
    top = sorted(bad, key=lambda n: -nerr[n])[:15]
    print('top nodes: ' + ', '.join('%s(%d):%d' % (nm.get(n, ''), n, nerr[n]) for n in top))

    # ---- first AB disagreement
    first = None
    print()
    print('half  model  trace  rdym rdyg  differing ab nodes')
    for h, abm, bits in model:
        if h >= len(G):
            break
        g = G[h]
        mv = sum(int(bits[n]) << i for i, n in enumerate(AB))
        tv = sum(tbit(g, n) << i for i, n in enumerate(AB))
        diff = [i for i, n in enumerate(AB) if mbit(bits, n) != tbit(g, n)]
        if diff and first is None:
            first = h
        if h <= 20 or diff:
            print('%4d  %04X   %04X   %d    %d    %s'
                  % (h, mv, tv, int(bits[89]), tbit(g, 89),
                     ','.join('ab%d' % i for i in diff)))

    # ---- bus dump around the first divergence
    inv = {}
    for bus, names in BUSES:
        for bit, nname in enumerate(names):
            for n, v in nm.items():
                if v == nname:
                    inv.setdefault(bus, {})[bit] = n
    print()
    print('first AB divergence at half %s   (bus cells: model|trace, "=" if equal)'
          % first)
    h1 = min(len(G) - 1, (first or 0) + 6)
    print('%4s ' % 'half' + ' '.join('%-17s' % b for b, _ in BUSES))
    for h, abm, bits in model:
        if h < max(0, (first or 0) - 8) or h > h1:
            continue
        g = G[h]
        cells = []
        for bus, names in BUSES:
            m = t = ''
            for bit in range(len(names)):
                n = inv[bus][bit]
                m += str(int(bits[n]))
                t += str(tbit(g, n))
            cells.append(('%s|%s' % (m[::-1], t[::-1])) if m != t else '%-17s' % '=')
        print('%4d ' % h + ' '.join('%-17s' % c for c in cells))

    with open('out/ab_probe.txt', 'w') as f:
        f.write('errors=%d nodes_with_errors=%d first_ab_half=%s pinned=%s\n'
                % (tot, len(bad), first, ','.join(str(x) for x in sorted(pins))))
        for n in sorted(bad, key=lambda n: (-nerr[n], n)):
            f.write('node %d %s errs=%d\n' % (n, nm.get(n, ''), nerr[n]))
    return first


if __name__ == '__main__':
    main()
