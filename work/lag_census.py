#!/usr/bin/env python3
"""Per-node lag census of a node-level 6502 model against a golden node trace.

The instrument for SPEC.md 9.19.  A golden `.nodes` file is a flat sequence of
216-byte records, one per half cycle, bit n of a record being node n
(`sync` = 539, `pcl0` = 1139, ...).  Record 0 is the initial state; record h is
the state *after* half cycle h.

`gen/tb_cosim.v` already compares `nd_dbg` against those records, but it only
reports the first bad node and a total.  This script reuses that testbench with
one extra line -- `$display("F %0d %h", h, nd_dbg);` right after the golden
record is latched, i.e. at the same instant the comparison happens -- so the
whole 1725-bit state is visible per half cycle.

Then, per node, over the N halves:

    match  model[h] == gold[h]
    behind model[h] == gold[h-1] and model[h] != gold[h]   (one half late)
    ahead  model[h] == gold[h+1] and model[h] != gold[h]   (one half early)
    other  none of the above

`behind` is the class the branch path lives in (SPEC.md 9.19): the value is
right, it just arrives one half cycle late.

usage:
    python3 lag_census.py --model gen/nl6502_seq.v --dump /tmp/t_notaken.nodes
    python3 lag_census.py --model gen/nl6502_flat.v --dump /tmp/t_notaken.nodes --lag 15
"""
import argparse
import os
import re
import subprocess
import sys
import tempfile


def records(path):
    data = open(path, 'rb').read()
    assert len(data) % 216 == 0, '%s is not a multiple of 216 bytes' % path
    return [data[i:i + 216] for i in range(0, len(data), 216)]


def bits(rec, n):
    """bit n of a 216-byte record (LSB first, as tb_cosim compares it)"""
    return (rec[n >> 3] >> (n & 7)) & 1


def hexbits(txt, n):
    """bit n of a %h dump of an n-bit value"""
    val = int(txt, 16)
    return (val >> n) & 1


def run(model, dump, keep=None):
    tb = open('gen/tb_cosim.v').read()
    if '$display("F %0d %h", h, nd_dbg);' not in tb:
        # the golden record for this half cycle is latched here; print the
        # whole model state at exactly the point the comparison uses.
        anchor = 'for (b = 0; b < 216; b = b + 1) gold[b] = bytes[b];'
        if tb.count(anchor) != 1:
            sys.exit('lag_census: anchor not found in gen/tb_cosim.v (tb changed?)')
        tb = tb.replace(anchor, anchor + '\n        $display("F %0d %h", h, nd_dbg);')
    t = tempfile.NamedTemporaryFile('w', suffix='.v', delete=False, dir='.')
    t.write(tb)
    t.close()
    vvp = '/tmp/lag_census.vvp'
    src = [t.name, model]
    # the flat formulation is three submodules plus a top; the sequential one is
    # a single file.  Pull in whichever siblings the model needs and exist.
    for sib in ('gen/nl_cloud.v', 'gen/nl_buf.v', 'gen/nl6502_synth_ff.v'):
        if sib != model and os.path.exists(sib):
            src.append(sib)
    r = subprocess.run(['iverilog', '-g2012', '-o', vvp, '-s', 'tb'] + src,
                       capture_output=True, text=True)
    if r.returncode:
        sys.exit('iverilog failed:\n' + r.stderr[-2000:])
    r = subprocess.run(['vvp', vvp, '+dump=' + dump], capture_output=True, text=True)
    os.unlink(t.name)
    if keep:
        open(keep, 'w').write(r.stdout)
    frames = []
    for line in r.stdout.splitlines():
        if line.startswith('F '):
            frames.append(line.split()[2])
    if not frames:
        sys.exit('lag_census: no F records -- run failed?\n' + r.stdout[-2000:])
    return frames


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--model', default='gen/nl6502_seq.v')
    ap.add_argument('--dump', default='/tmp/t_notaken.nodes')
    ap.add_argument('--lag', type=int, default=15,
                    help='report nodes whose behind count is at least this')
    ap.add_argument('--top', type=int, default=12)
    ap.add_argument('--all', action='store_true', help='report every node that is not exact')
    ap.add_argument('--nodes', default='',
                    help='also report these node numbers, e.g. --nodes 413,414,488')
    a = ap.parse_args()

    gold = records(a.dump)
    frames = run(a.model, a.dump)
    n = len(frames)
    last = min(n, len(gold) - 1)

    names, owner = {}, {}
    for line in open('gen/name_table.csv'):
        p = line.strip().split(',')
        if len(p) >= 2 and p[0].isdigit():
            names[int(p[0])] = p[1]
    for line in open('gen/flat_residual.csv'):
        p = line.strip().split(',')
        if len(p) >= 3 and p[0].isdigit():
            owner[int(p[0])] = p[2]

    # `%h` prints x/z for undriven bits; treat those as unknown (never a match)
    vals, known = [], []
    for f in frames:
        vals.append(int(re.sub('[xXzZ]', '0', f), 16))
        k = 0
        for nib in f:
            k = (k << 4) | (0xF if nib not in 'xXzZ' else 0)
        known.append(k)
    gbits = [[bits(r, node) for r in gold] for node in range(1725)]
    stat = {}
    for node in range(1725):
        g = gbits[node]
        m = b = ah = o = 0
        for h in range(1, last + 1):
            got = (vals[h - 1] >> node) & 1
            if not (known[h - 1] >> node) & 1:
                o += 1
            elif got == g[h]:
                m += 1
            elif got == g[h - 1]:
                b += 1
            elif h + 1 <= len(gold) - 1 and got == g[h + 1]:
                ah += 1
            else:
                o += 1
        stat[node] = (m, b, ah, o)

    exact = sum(1 for v in stat.values() if v[0] == last)
    lagging = sorted((v[1], -v[0], k) for k, v in stat.items() if v[1] >= a.lag)
    print('%s vs %s: %d halves, %d nodes' % (a.model, a.dump, last, len(stat)))
    print('  exact %d halves           : %d nodes' % (last, exact))
    print('  behind >= %-2d halves      : %d nodes' % (a.lag, len(lagging)))
    print('  behind >= 1               : %d nodes' % sum(1 for v in stat.values() if v[1]))
    print()
    print('  %-6s %-18s %-5s %5s %5s %5s %6s %6s' % ('node', 'name', 'owner', 'match', 'behind', 'ahead', 'other', 'sum'))
    rows = [(-v[1], -v[2], -v[3], k) for k, v in stat.items() if v[1] or v[2] or v[3]]
    rows.sort()
    sel = [r[3] for r in rows] if a.all else [r[3] for r in rows[:max(a.top, len(lagging))]]
    for node in [int(x) for x in a.nodes.replace(' ', '').split(',') if x]:
        if node not in sel:
            sel.append(node)
    for node in sel:
        m, b, ah, o = stat[node]
        print('  %-6d %-18s %-5s %5d %5d %5d %6d %6d'
              % (node, names.get(node, '?')[:18], owner.get(node, '?')[:5], m, b, ah, o, m + b + ah + o))


if __name__ == '__main__':
    main()
