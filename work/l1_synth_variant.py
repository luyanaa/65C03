#!/usr/bin/env python3
"""l1_synth_variant.py -- the *hardware* content of the L1 sub-phase, for yosys.

The sub-phase model of gen_seq.py (L1_BUS=1) writes, for the group nodes only:

    precharge step : v[n] = <precharge level>            (the cclk -> VCC device)
    settle
    evaluate step  : v[n] = d_n = en ? (~dn & up) : v[n]  (v[n] is now the level)

so the next state of a group latch is

    d = en ? (~dn & up) : 1'b1          the hold branch is the precharge level,
                                        not the previous state (charge retention)

and the cone of `dn`/`up` is evaluated with *every* group node at its precharge
level 1 (that is what the settle between the two steps computes).  Both are
substitutions on the shared FF block, which is what this script writes:

    --hold    only the hold branch (d = en ? (~dn&up) : 1'b1)
    --bus     hold branch + every group node inside the group's own en/dn/up
              replaced by 1'b1        (the faithful rendering; default)

Nothing else in the netlist changes, and nothing outside the group is touched.
Writes a variant of gen/nl6502_synth_ff.v into work/synth_l1/ so the yosys flow
can be pointed at it without touching gen/.

usage: python3 l1_synth_variant.py [--hold|--bus] [--out DIR]
"""
import csv
import os
import re
import sys

FF = 'gen/nl6502_synth_ff.v'
FLAT = 'gen/nl6502_flat.v'
GROUP = 'gen/l1_group.csv'


def main():
    mode = 'bus' if '--hold' not in sys.argv else 'hold'
    out_dir = 'synth_l1'
    for i, a in enumerate(sys.argv):
        if a == '--out':
            out_dir = sys.argv[i + 1]
    rows = [r for r in csv.DictReader(open(GROUP)) if int(r['q_index']) >= 0]
    gq = sorted(int(r['q_index']) for r in rows)
    gnode = {int(r['node']) for r in rows}

    flat = open(FLAT).read()
    q_node = {int(k): int(n) for n, k in
              re.findall(r'assign nd\[(\d+)\] = q\[(\d+)\];\s*// latch', flat)}
    node_q = {n: k for k, n in q_node.items()}
    gin_node = {int(i): int(n) for i, n in
                re.findall(r'assign g_in\[(\d+)\] = nd\[(\d+)\];', flat)}
    node_gin = {n: i for i, n in gin_node.items()}

    def token(n):
        if n in node_q:
            return 'q[%d]' % node_q[n]
        if n in node_gin:
            return 'gin[%d]' % node_gin[n]
        return None

    src = open(FF).read()
    changed = {'en': 0, 'dn': 0, 'up': 0, 'd': 0}
    for k in gq:
        for pat in ('en', 'dn', 'up'):
            m = re.search(r'wire %s%d = (.*?);' % (pat, k), src)
            expr = m.group(1)
            new = expr
            if mode == 'bus':
                for n in sorted(gnode):
                    t = token(n)
                    if t:
                        new = re.sub(re.escape(t) + r'\b', "1'b1", new)
                        new = new.replace("1'b1[", "1'b1[")   # no vector forms here
            if new != expr:
                changed[pat] += 1
                src = src.replace('wire %s%d = %s;' % (pat, k, expr),
                                  'wire %s%d = %s;' % (pat, k, new), 1)
        m = re.search(r'assign d\[%d\] = (.*?);' % k, src)
        old = m.group(1)
        body = 'en%d ? (~dn%d & up%d) : 1\'b1' % (k, k, k)
        src = src.replace('assign d[%d] = %s;' % (k, old),
                          'assign d[%d] = %s;   // L1 sub-phase: hold = precharge level'
                          % (k, body), 1)
        changed['d'] += 1

    dst = os.path.join(out_dir, 'nl6502_synth_ff.v')
    open(dst, 'w').write(src)
    print('mode=%s  group latches=%d  rewired: en %d, dn %d, up %d, d %d -> %s'
          % (mode, len(gq), changed['en'], changed['dn'], changed['up'], changed['d'], dst))


if __name__ == '__main__':
    main()
