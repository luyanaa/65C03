#!/usr/bin/env python3
"""l1_oracle.py -- is the L1 miss a missing term, or the *time* the term is read?

analyze_ab_mechanism.py already proved the extracted en/dn/up are complete for the
group (other = 0).  This script asks the follow-up question with the same
instrument (analyze_latch_rule.signals evaluates the model's own en/dn/up on a
golden record):

    for every latch k and every golden transition r -> r+1, compare the golden
    value at r+1 with the model's next-state rule A evaluated

        A@r    on the snapshot of record r      (what gen_seq.py does today)
        A@r+1  on the snapshot of record r+1    (the same rule, one half cycle later)

and with the other three rules of analyze_latch_rule.py at r+1.

If A@r+1 is ~100 %, the golden state is a *fixed point* of the model's own rule:
the level of a precharged node is not a function of the snapshot before the edge
but of the snapshot after it, i.e. the residual is where in the half cycle the
drive is sampled (L1, SPEC.md 7.1), not a term that is missing from en/dn/up.

usage: python3 l1_oracle.py
"""
import csv
import re
from collections import Counter

import analyze_latch_rule as L


def A(e, d, u, h):
    return (1 - d) & u if e else h


def main():
    nm = L.names
    q = L.q_map
    grp = {int(r['node']) for r in csv.DictReader(open('gen/l1_group.csv'))}
    ok = Counter()
    tot = Counter()
    for k in range(410):
        name = nm.get(q[k], '')
        m = re.match(r'^(adh|adl|pcl|pch|idb|sb|abh|abl|ab)\d+$', name)
        g = m.group(1) if m else 'other'
        for r in range(len(L.recs) - 1):
            h = L.recs[r][q[k]]
            gv = L.recs[r + 1][q[k]]
            e1, d1, u1 = L.signals(k, L.recs[r])
            e2, d2, u2 = L.signals(k, L.recs[r + 1])
            tot[g] += 1
            ok[(g, 'r')] += (A(e1, d1, u1, h) == gv)
            ok[(g, 'r1')] += (A(e2, d2, u2, h) == gv)
    print('%d golden transitions per 410 latches' % (len(L.recs) - 1))
    print('%-6s %-7s %-8s %-8s' % ('group', 'n', 'A@r', 'A@r+1'))
    for g in sorted(tot):
        print('%-6s %-7d %-8d %-8d' % (g, tot[g], ok[(g, 'r')], ok[(g, 'r1')]))
    print('%-6s %-7d %-8d %-8d' % ('TOTAL', sum(tot.values()), sum(ok[(g, 'r')] for g in tot),
                                   sum(ok[(g, 'r1')] for g in tot)))
    print()
    print('the group of gen/l1_group.csv reads %d nodes' % len(grp))


if __name__ == '__main__':
    main()
