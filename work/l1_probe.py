#!/usr/bin/env python3
"""l1_probe.py -- measure one generator variant on both rulers + ab_probe.

    python3 l1_probe.py TAG [GEN_VAR=value ...]

Regenerates the model into /tmp (never into gen/), then runs:

    free    gen/tb_cosim.v                 -> node samples wrong, first bad node
    forced  gen/tb_force.v                 -> latch transitions wrong (the 5.73 % ruler)
    nodes   work/ab_probe.py               -> errors, nodes_with_errors, per-node counts
    first   the first (half cycle, node) where the model leaves the golden trace,
            over the same 1527-node compare set ab_probe.py uses

and reports the L1 group (gen/l1_group.csv) separately: per-node error counts and
the group's share of the residual.

Nothing is written into gen/ or out/ except out/ab_probe.txt, which ab_probe.py
owns; its content is copied to /tmp/l1_<tag>_nodes.txt and restored at the end by
work/l1_probe.py --restore.

usage:  python3 l1_probe.py base
        python3 l1_probe.py l1pre2iter1 L1_BUS=1 L1_PRE=2 L1_ITER=1
"""
import csv
import json
import os
import re
import shutil
import subprocess
import sys

import ab_probe as A

GEN = 'gen/nl6502_seq.v'
GROUP = 'gen/l1_group.csv'


def group():
    if not os.path.exists(GROUP):
        return {}
    return {int(r['node']): r for r in csv.DictReader(open(GROUP))}


def gen_model(tag, over):
    out = '/tmp/nl_%s.v' % tag
    env = dict(os.environ, SEQ_OUT=out)
    env.update(over)
    r = subprocess.run([sys.executable, 'gen_seq.py'], env=env,
                       capture_output=True, text=True)
    if r.returncode:
        print(r.stdout[-2000:], r.stderr[-2000:])
        sys.exit('gen_seq.py failed for %s' % tag)
    return out, [l for l in r.stdout.splitlines() if 'L1 sub-phase' in l]


def run_free(model):
    subprocess.run(['iverilog', '-g2012', '-o', '/tmp/c_%s.vvp' % os.path.basename(model),
                    '-s', 'tb', 'gen/tb_cosim.v', model], check=True)
    o = subprocess.run(['vvp', '/tmp/c_%s.vvp' % os.path.basename(model)],
                       check=True, capture_output=True, text=True).stdout
    m = re.search(r'errors=(\d+) first_bad_node=(-?\d+)', o)
    return dict(free=int(m.group(1)), free_first_bad=int(m.group(2)))


def run_forced(model):
    vvp = '/tmp/f_%s.vvp' % os.path.basename(model)
    subprocess.run(['iverilog', '-g2012', '-o', vvp, '-s', 'tb', 'gen/tb_force.v', model],
                   check=True)
    o = subprocess.run(['vvp', vvp, '+dump=out/m2.nodes'], check=True,
                       capture_output=True, text=True).stdout
    m = re.search(r'errors=(\d+) \(([\d.]+)%\) first_bad_q=(-?\d+)', o)
    return dict(forced=int(m.group(1)), forced_pct=float(m.group(2)),
                forced_first_bad_q=int(m.group(3)))


def run_probe(model, tag):
    nd = '/tmp/ab_%s.nd' % tag
    env = dict(os.environ, SEQ=model, ND=nd)
    o = subprocess.run([sys.executable, 'ab_probe.py'], env=env,
                       capture_output=True, text=True).stdout
    m = re.search(r'errors=(\d+)  nodes_with_errors=(\d+) of (\d+)', o)
    if not m:
        print(o[-3000:])
        sys.exit('ab_probe failed for %s' % tag)
    ntxt = '/tmp/l1_%s_nodes.txt' % tag
    shutil.copy('out/ab_probe.txt', ntxt)
    return dict(probe_errors=int(m.group(1)), nodes=int(m.group(2)),
                compare_nodes=int(m.group(3)), nd=nd, nodefile=ntxt)


def first_divergence(nd):
    """first half cycle and node at which the model leaves the golden trace"""
    G = A.records()
    prod = set(A.produced_nodes())
    nm = A.name_of()
    rows = [l.split() for l in open(nd) if l.strip()]
    for line in rows:
        h, bits = int(line[0]), line[2]
        if h == 0 or h >= len(G):
            continue
        for n in sorted(prod):
            if A.mbit(bits, n) != A.tbit(G[h], n):
                return dict(first_half=h, first_node=n, first_name=nm.get(n, ''),
                            first_owner=owner().get(n, '-'))
    return dict(first_half=None, first_node=None, first_name='', first_owner='-')


_OWN = None


def owner():
    global _OWN
    if _OWN is None:
        flat = open('gen/nl6502_flat.v').read()
        _OWN = {int(a): b for a, b in re.findall(
            r'assign nd\[(\d+)\] = .*?;\s*// (latch|buf|cloud|pad|residual)', flat)}
    return _OWN


def node_errors(path):
    out = {}
    for line in open(path):
        f = line.split()
        if len(f) >= 4 and f[0] == 'node':
            out[int(f[1])] = int(f[3].split('=')[1])
    return out


def main():
    if sys.argv[1:2] == ['--restore']:
        os.remove('out/ab_probe.txt')
        subprocess.run([sys.executable, 'ab_probe.py'], check=True,
                       capture_output=True)
        print('out/ab_probe.txt regenerated for the committed model')
        return
    tag = sys.argv[1]
    over = dict(a.split('=', 1) for a in sys.argv[2:])
    model, l1lines = gen_model(tag, over)
    r = dict(tag=tag, model=model, overrides=over, l1=l1lines)
    r.update(run_free(model))
    r.update(run_forced(model))
    r.update(run_probe(model, tag))
    r.update(first_divergence(r['nd']))
    g = group()
    ne = node_errors(r['nodefile'])
    r['group_errors'] = {g[n]['name']: ne.get(n, 0) for n in sorted(g)}
    r['group_total'] = sum(r['group_errors'].values())
    r['group_share'] = round(100.0 * r['group_total'] / r['probe_errors'], 1) \
        if r['probe_errors'] else 0.0
    json.dump(r, open('/tmp/l1_%s.json' % tag, 'w'), indent=1)
    print('%-14s free=%-6d forced=%-5d (%s%%)  nodes=%-4d  first=%s/%s(%s)  '
          'group_errs=%-4d (%.1f%%)'
          % (tag, r['free'], r['forced'], r['forced_pct'], r['nodes'],
             r['first_half'], r['first_node'], r['first_name'],
             r['group_total'], r['group_share']))
    if l1lines:
        print('   ' + l1lines[-1])
    return r


if __name__ == '__main__':
    main()
