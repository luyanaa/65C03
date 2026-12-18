#!/usr/bin/env python3
"""Generate the power-on-reset init vector from the golden post-reset record.

    python3 soc/gen_por_init.py            # run from work/
    -> soc/por_init.vh       410-bit localparam POR_Q_INIT (+ POR_LOOP_INIT)
    -> out/por_init_map.csv  bit -> node -> name -> value, for audit
    -> out/por_init.txt      the verification log this script prints

WHERE THE 410 BITS COME FROM
----------------------------
Record 0 of `out/m2.nodes` -- the very first 216-byte node bitmap written by
`work/trace.c`, taken *before* it steps the chip, i.e. the switch-level state
right after `initAndResetChip()` has held `res` low for 16 half cycles and
released it (src/perfect6502/perfect6502.c:195-213).  `gen/tb_cosim.py` already
loads exactly these bits through `q_init` before every co-simulation run, so
this script is reproducing an existing, exercised definition -- not inventing
one.

MAPPING q_index -> node, established twice and compared (not assumed)
--------------------------------------------------------------------
1. `gen/map_synth.csv`, rows with dir=out: index -> node, 410 rows for
   `nl6502_synth_ff`'s `q` port (written by the generator that emitted the
   netlist, work/gen_synth.py).
2. The per-bit comments of the netlist itself:
   `work/gen/nl6502_synth_ff.v` has one `// <name> (<node>), phase ...` line
   per `wire enN ... assign d[N]`, in N order.  Parsing those gives a second,
   independent index -> node table.
   This script asserts the two tables agree bit for bit (410/410).

WHY IT IS A CONSTANT
--------------------
The post-reset *node* bitmap is byte-identical (md5 f8e638ff...2580) across
five different memory images -- AllSuiteA at $4000, AllSuiteA at $8000, all-FF,
all-00 and $AA55/2K -- so the 410-bit projection does not depend on the program,
the reset vector or the data bus.  `--recheck` re-runs `trace` for those five
images and re-does the comparison; the numbers land in out/por_init.txt.

The 13 extra registers of the flat model (`loop_q`, the "dynamic nodes that
close the cloud<->buf loop: registered") are NOT on the load path.  Their golden
values are record 0's bits at nodes 248 534 654 710 741 801 898 943 1068 1201
1263 1331 1698; they are emitted separately (POR_LOOP_INIT) and only used for
the "what would the reference have" comparison, because the wrapper cannot load
them (they are outside `nl6502_synth_ff`, which stays byte-identical).
"""
import csv
import hashlib
import os
import re
import subprocess
import sys

NODES = 1725
Q_BITS = 410
LOOP_NODES = [248, 534, 654, 710, 741, 801, 898, 943, 1068, 1201, 1263, 1331, 1698]
TRACE = '/tmp/por/trace'


def record0(path):
    with open(path, 'rb') as f:
        d = f.read(216)
    if len(d) != 216:
        sys.exit('%s: short read' % path)
    return d


def bit(rec, node):
    return (rec[node >> 3] >> (node & 7)) & 1


def map_from_csv(gendir):
    idx = {}
    name = {}
    for r in csv.DictReader(open(gendir + '/map_synth.csv')):
        if r['dir'] != 'out':
            continue
        idx[int(r['index'])] = int(r['node'])
        name[int(r['node'])] = r['name']
    if sorted(idx) != list(range(Q_BITS)):
        sys.exit('map_synth.csv: out indices are not 0..409')
    return idx, name


def map_from_netlist(gendir):
    """Second derivation: the comments of the emitted netlist."""
    txt = open(gendir + '/nl6502_synth_ff.v').read()
    # '// n_2 (2), phase phi1'  ->  (index, node)  with index = the en/d index
    rows = re.findall(r'//\s*(.*?)\s*\((\d+)\),\s*phase\s+(\w+)\s*\n\s*wire en(\d+)',
                      txt)
    if len(rows) != Q_BITS:
        sys.exit('netlist comments: found %d of %d' % (len(rows), Q_BITS))
    idx = {}
    for nm, node, phase, i in rows:
        idx[int(i)] = int(node)
    if sorted(idx) != list(range(Q_BITS)):
        sys.exit('netlist comments: indices are not 0..409')
    return idx


def recheck_images(workdir):
    """Re-derive the post-reset record for 5 memory images and diff."""
    if not os.access(TRACE, os.X_OK):
        return 'SKIPPED (no %s)' % TRACE
    out = []
    img = {
        'AllSuiteA@$4000': ('../src/FPGA-netlist-tools/6502-test-code/AllSuiteA.bin', 0x4000),
        'AllSuiteA@$8000': ('../src/FPGA-netlist-tools/6502-test-code/AllSuiteA.bin', 0x8000),
        'all-FF@$8000': ('/tmp/por/ff.bin', 0x8000),
        'all-00@$8000': ('/tmp/por/00.bin', 0x8000),
        '$AA55@$2000': ('/tmp/por/aa55.bin', 0x2000),
    }
    ref = record0('out/m2.nodes')
    for label, (path, base) in img.items():
        if not os.path.exists(path):
            out.append('  %-16s MISSING %s' % (label, path))
            continue
        pre = '/tmp/por/recheck'
        subprocess.run([TRACE, path, hex(base), '0', pre, '1'],
                       cwd=workdir, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        rec = record0(pre + '.nodes')
        out.append('  %-16s md5=%s  equal_to_m2_record0=%s'
                   % (label, hashlib.md5(rec).hexdigest(), rec == ref))
    return '\n'.join(out)


def emit_verilog(workdir, qbits, loopbits, idx, name):
    lines = []
    lines.append('// GENERATED by work/soc/gen_por_init.py -- do not edit.')
    lines.append('//')
    lines.append('// Source: record 0 of out/m2.nodes = the switch-level state right after')
    lines.append('//         initAndResetChip() released res (16 half cycles of res low),')
    lines.append('//         projected onto the 410 state bits of nl6502_synth_ff.')
    lines.append('// Bit i -> netlist node (gen/map_synth.csv, dir=out), cross-checked against')
    lines.append('// the per-bit comments of gen/nl6502_synth_ff.v: 410/410 agree.')
    lines.append('// Ones: %d of 410.  md5 of the 410-bit vector: %s'
                 % (sum(qbits), hashlib.md5(bytes(
                     int(''.join(str(b) for b in reversed(qbits)), 2).to_bytes(52, 'big')
                 )).hexdigest()))
    lines.append('//')
    lines.append('// Values, LSB (bit 0) first.  Each line carries 10 bits and the node')
    lines.append('// numbers of those 10 bits, so the constant can be audited by eye.')
    lines.append('')
    lines.append('module nl6502_por_init(output [409:0] q_init, output [12:0] loop_init);')
    lines.append('')
    lines.append('  localparam [409:0] POR_Q_INIT = {')
    for base in range(400, -1, -10):
        lo = base
        hi = min(base + 9, Q_BITS - 1)
        chunk = ''.join(str(qbits[i]) for i in range(hi, lo - 1, -1))
        nodes = ' '.join('%d' % idx[i] for i in range(hi, lo - 1, -1))
        lines.append("    10'b%s%s  // q[%d:%d] = nodes %s"
                     % (chunk, ',' if base else ' ', hi, lo, nodes))
    lines.append('  };')
    lines.append('')
    lines.append('  // Golden values of the 13 `loop_q` registers of nl6502_flat.')
    lines.append('  // NOT loadable (they are outside nl6502_synth_ff); carried here so the')
    lines.append('  // testbench can compare against what the reference would have had.')
    lines.append('  localparam [12:0] POR_LOOP_INIT = 13\'b%s;  // nodes %s'
                 % (''.join(str(loopbits[i]) for i in range(12, -1, -1)),
                    ' '.join('%d' % n for n in LOOP_NODES)))
    lines.append('')
    lines.append('  assign q_init    = POR_Q_INIT;')
    lines.append('  assign loop_init = POR_LOOP_INIT;')
    lines.append('endmodule')
    with open(workdir + '/soc/por_init.v', 'w') as f:
        f.write('\n'.join(lines) + '\n')


def main():
    workdir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    os.chdir(workdir)
    gendir = 'gen'

    rec = record0('out/m2.nodes')
    csv_idx, csv_name = map_from_csv(gendir)
    net_idx = map_from_netlist(gendir)

    mismatch = [i for i in range(Q_BITS) if csv_idx[i] != net_idx[i]]
    if mismatch:
        sys.exit('index->node mismatch between map_synth.csv and the netlist '
                 'comments at %s' % mismatch[:10])

    qbits = [bit(rec, csv_idx[i]) for i in range(Q_BITS)]
    loopbits = [bit(rec, n) for n in LOOP_NODES]

    # names of the 13 loop nodes, out of the record-based name table
    nm = {}
    for r in csv.DictReader(open(gendir + '/flat_residual.csv')):
        nm[int(r['node'])] = r['name']

    rows = []
    for i in range(Q_BITS):
        rows.append((i, csv_idx[i], csv_name.get(csv_idx[i], ''), qbits[i]))
    for j, n in enumerate(LOOP_NODES):
        rows.append(('loop%d' % j, n, nm.get(n, ''), loopbits[j]))

    with open('out/por_init_map.csv', 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['bit', 'node', 'name', 'value'])
        w.writerows(rows)

    emit_verilog(workdir, qbits, loopbits, csv_idx, csv_name)

    log = []
    log.append('init vector source  : out/m2.nodes record 0 (%d bytes), md5 %s'
               % (len(rec), hashlib.md5(rec).hexdigest()))
    log.append('index -> node       : map_synth.csv vs nl6502_synth_ff.v comments, '
               '%d/%d agree' % (Q_BITS - len(mismatch), Q_BITS))
    log.append('410-bit vector      : %d ones, %d zeros' % (sum(qbits), Q_BITS - sum(qbits)))
    log.append('  high nibble order : ' + ''.join(str(b) for b in qbits[::-1]))
    log.append('13 loop_q bits      : %s (%d ones)' % (''.join(str(b) for b in loopbits),
                                                    sum(loopbits)))
    log.append('post-reset image    : re-derived with 5 memory images:')
    log.append(recheck_images(workdir))
    txt = '\n'.join(log) + '\n'
    open('out/por_init.txt', 'w').write(txt)
    print(txt, end='')


if __name__ == '__main__':
    main()
