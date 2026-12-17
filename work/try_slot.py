#!/usr/bin/env python3
"""try_slot.py -- refit experiments for the capture slot of a latch group.

    python3 try_slot.py slot IDB=3            # move a group to another slot
    python3 try_slot.py slot ADH=3 IDB=3
    python3 try_slot.py list                  # what the groups are

A "capture slot" is the settle point inside one half cycle at which a latch takes
its next value (gen_seq.py SEQ_MODE=4: slot 0 = before the clock chain flips,
slot k+1 = after the k-th of the three clock-chain nodes has flipped).  It is a
frozen structural table (LATCH_SLOT in the RTL header), so a refit means
regenerating the model with a modified gen/latch_slot.csv.

Every experiment regenerates the model into /tmp (never into gen/) and measures
*both* yardsticks plus the node-level accounting of work/ab_probe.py:

    teacher-forced   gen/tb_force.v   -> 1878 transitions (5.73%)
    free-running     gen/tb_cosim.v   -> 15557 node samples (12.73%)
    nodes_with_errors / first AB half -> work/ab_probe.py

Usage note: measurements are all from the logs of those testbenches; nothing is
estimated.
"""
import csv
import os
import re
import subprocess
import sys

NQ = 410
BASE = 'gen/latch_slot.csv'


def groups():
    """named q-index groups, from gen/latch_attr.csv names"""
    attr = {int(r['q_index']): r['name'] for r in csv.DictReader(open('gen/latch_attr.csv'))}
    g = {}
    for q, name in attr.items():
        m = re.match(r'^(adh|adl|pcl|pch|idb|sb|ab)(\d+)$', name)
        if m:
            g.setdefault(m.group(1), []).append(q)
        elif name.startswith('abh') or name.startswith('abl'):
            g.setdefault('ab', []).append(q)
    g = {k: sorted(v) for k, v in g.items()}
    named = set(q for v in g.values() for q in v)
    g['rest'] = [q for q in range(NQ) if q not in named]
    g['all'] = list(range(NQ))
    return g


def read_slots(path=BASE):
    return {int(r['q_index']): int(r['slot']) for r in csv.DictReader(open(path))}


def write_slots(slot, path):
    with open(path, 'w') as f:
        f.write('q_index,node,slot,matches,of\n')
        for r in csv.DictReader(open(BASE)):
            q = int(r['q_index'])
            f.write('%d,%s,%d,%s,%s\n' % (q, r['node'], slot.get(q, 0), r['matches'], r['of']))


def gen_model(tag, slotcsv):
    out = '/tmp/nl_%s.v' % tag
    env = dict(os.environ, SLOT_CSV=slotcsv, SEQ_OUT=out)
    subprocess.run([sys.executable, 'gen_seq.py'], check=True, env=env,
                   stdout=subprocess.DEVNULL)
    return out


def run(model):
    """returns dict with both yardsticks"""
    r = {}
    subprocess.run(['iverilog', '-g2012', '-o', '/tmp/t_force.vvp', '-s', 'tb',
                    'gen/tb_force.v', model], check=True)
    o = subprocess.run(['vvp', '/tmp/t_force.vvp', '+dump=out/m2.nodes'],
                       check=True, capture_output=True, text=True).stdout
    m = re.search(r'errors=(\d+) \(([\d.]+)%\)', o)
    r['force'] = int(m.group(1))
    r['force_pct'] = m.group(2)
    # per-latch forced errors
    cnt = {}
    for line in open('out/force_pair.csv'):
        f = line.strip().split(',')
        if len(f) == 4:
            cnt[int(f[1])] = cnt.get(int(f[1]), 0) + 1
    r['force_by_q'] = cnt

    subprocess.run(['iverilog', '-g2012', '-o', '/tmp/t_cosim.vvp', '-s', 'tb',
                    'gen/tb_cosim.v', model], check=True)
    o = subprocess.run(['vvp', '/tmp/t_cosim.vvp'], check=True,
                       capture_output=True, text=True).stdout
    m = re.search(r'errors=(\d+) first_bad_node=(-?\d+)', o)
    r['free'] = int(m.group(1))
    r['first_bad_node'] = int(m.group(2))
    return r


def probe(model, tag):
    """node-level accounting + first AB divergence, from work/ab_probe.py"""
    env = dict(os.environ, SEQ=model, ND='/tmp/ab_%s.nd' % tag)
    o = subprocess.run([sys.executable, 'ab_probe.py'], check=False, env=env,
                       capture_output=True, text=True).stdout
    r = {}
    m = re.search(r'errors=(\d+)  nodes_with_errors=(\d+) of (\d+)', o)
    if not m:
        print(o[-2000:])
        return r
    r['errors'] = int(m.group(1))
    r['nodes'] = int(m.group(2))
    # first line with a differing ab node in the per-half table
    first = None
    for line in o.splitlines():
        m2 = re.match(r'\s*(\d+)\s+[0-9A-F]{4}\s+[0-9A-F]{4}\s+\d\s+\d\s+(ab\d.*)$', line)
        if m2:
            first = (int(m2.group(1)), m2.group(2))
            break
    r['first_ab'] = first
    return r


def main():
    G = groups()
    if len(sys.argv) > 1 and sys.argv[1] == 'list':
        for k in sorted(G):
            print('%-4s %d latches q=%s' % (k, len(G[k]), G[k]))
        print('slots in use: %s' % {s: list(read_slots().values()).count(s)
                                    for s in sorted(set(read_slots().values()))})
        return

    base = read_slots()
    slot = dict(base)
    tag = []
    for a in sys.argv[2:]:
        k, _, v = a.partition('=')
        k = k.lower()
        if k.startswith('q') and k[1:].isdigit():        # one latch: q60=3
            slot[int(k[1:])] = int(v)
        else:
            for q in G[k]:
                slot[q] = int(v)
        tag.append('%s%d' % (k, int(v)))
    name = '_'.join(tag) or 'base'
    write_slots(slot, '/tmp/slot_%s.csv' % name)
    model = gen_model(name, '/tmp/slot_%s.csv' % name)
    res = run(model)
    pr = probe(model, name)
    print('variant %-14s force=%-5d (%s%%)  free=%-6d  nodes_with_errors=%-4s  first_ab=%s'
          % (name, res['force'], res['force_pct'], res['free'],
             pr.get('nodes'), pr.get('first_ab')))
    for g in sorted(G):
        n = sum(res['force_by_q'].get(q, 0) for q in G[g])
        b = sum(base[q] for q in G[g])
        print('   %-4s forced errors %3d (baseline slot%s=0)' % (g, n, ''))
    return res, pr


if __name__ == '__main__':
    main()
