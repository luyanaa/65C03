#!/usr/bin/env python3
"""Push-pull output nodes (pull-up = 0, both a path to vcc and to vss).

These are the address-bus / pad drivers:  y = OR(paths to vcc)  (the paths to
vss are the complement).  We enumerate the series paths with a bounded DFS and
verify the resulting SOP against a per-half-cycle dump, trying two forms:

    f1 = OR(vcc conds)
    f2 = OR(vcc conds) & ~OR(vss conds)
"""
import csv
import sys

import numpy as np

import nl

NODES = 1725
MAXDEPTH = 3
CAP = 64


def load_dump(path):
    raw = np.fromfile(path, dtype=np.uint8)
    return np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES].astype(bool)


def paths_to(t, target):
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
            if other == target:
                out.append(ng)
                if len(out) >= CAP:
                    return out
            else:
                stack.append((other, ng, seen + (other,), depth + 1))
    return out


def main():
    global TOUCH, VSS, VCC
    dumps = sys.argv[1:] or ['out/opvec.nodes']
    p = nl.load_perfect6502()
    VSS, VCC = p['vss'], p['vcc']
    names = nl.load_v6502_names()
    nm = lambda i: names.get(i, ['n_%d' % i])[0]
    TOUCH = {}
    for (g, c1, c2) in p['transistors']:
        TOUCH.setdefault(c1, []).append((g, c2))
        TOUCH.setdefault(c2, []).append((g, c1))

    cand = []
    for t in range(len(p['pullup'])):
        if p['pullup'][t] or t in (VSS, VCC):
            continue
        cons = TOUCH.get(t, [])
        if any(o == VCC for _, o in cons) and any(o == VSS for _, o in cons):
            cand.append(t)
    print('push-pull candidates: %d' % len(cand))

    Xs = [load_dump(d) for d in dumps]
    rows = []
    f1_ok = f2_ok = f1d1_ok = 0
    for t in cand:
        cv = paths_to(t, VCC)
        cs = paths_to(t, VSS)
        if not cv:
            rows.append((t, [], [], 'no vcc path', 0))
            continue
        cv = sorted({tuple(sorted(set(x))) for x in cv}, key=len)
        cs = sorted({tuple(sorted(set(x))) for x in cs}, key=len)
        best = 10 ** 9
        for form in ('f1', 'f2'):
            bad = 0
            for X in Xs:
                n = X.shape[0]
                up = np.zeros(n, dtype=bool)
                down = np.zeros(n, dtype=bool)
                for pr in cv:
                    c = np.ones(n, dtype=bool)
                    for g in pr:
                        c &= X[:, g]
                    up |= c
                if form == 'f2':
                    for pr in cs:
                        c = np.ones(n, dtype=bool)
                        for g in pr:
                            c &= X[:, g]
                        down |= c
                val = up & ~down
                bad += int(np.sum(val != X[:, t]))
            best = min(best, bad)
            if bad == 0:
                # -- depth-1 pull-down ------------------------------------------
                # A single transistor from the node to VSS is exact by
                # construction ("one transistor conducts or it does not"), so it
                # belongs in the emitted equation even when the pull-up-only form
                # already reproduces every sample: a form that fits the samples is
                # not the same as the netlist, and the term only shows itself when
                # the two paths fight.  Node 248 (notRdy0) is the case that
                # matters for RDY: its depth-1 path is gated by node 198, and with
                # it y[24] collapses to ~198 exactly as the dumps have it
                # (248 == ~198 in 55721 of 55721 records, 22 dumps).
                # Only the depth-1 part is added; the deeper paths stay out -- they
                # are the bounded, capped enumeration that made blanket f2 worse.
                d1 = [(g,) for g, o in TOUCH[t] if o == VSS and g not in (VSS, VCC)]
                if form == 'f1' and d1:
                    bad1 = 0
                    for X in Xs:
                        n = X.shape[0]
                        up = np.zeros(n, dtype=bool)
                        for pr in cv:
                            c = np.ones(n, dtype=bool)
                            for g in pr:
                                c &= X[:, g]
                            up |= c
                        down = np.zeros(n, dtype=bool)
                        for (g,) in d1:
                            down |= X[:, g]
                        bad1 += int(np.sum((up & ~down) != X[:, t]))
                    if bad1 == 0:
                        f1d1_ok += 1
                        rows.append((t, cv, d1, 'f1d1', 0))
                        break
                    print('  depth-1 term rejected for %-14s (%d mismatches)'
                          % (nm(t), bad1))
                f1_ok += (form == 'f1')
                f2_ok += (form == 'f2')
                rows.append((t, cv, cs, form, 0))
                break
        else:
            rows.append((t, cv, cs, 'BAD', best))
    print('exact with f1: %d, with f2: %d, with f1 + depth-1 pull-down: %d,'
          ' total exact: %d / %d'
          % (f1_ok, f2_ok, f1d1_ok, sum(1 for r in rows if r[4] == 0), len(rows)))
    bad = [r for r in rows if r[4] != 0]
    print('failing: %d (worst below)' % len(bad))
    for t, cv, cs, form, b in sorted(bad, key=lambda r: r[4])[-8:]:
        print('   %-14s bad=%-6d vcc_paths=%d vss_paths=%d' % (nm(t), b, len(cv), len(cs)))

    with open('gen/map_buf.csv', 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['index', 'node', 'name', 'dir'])
        good = [r for r in rows if r[4] == 0]
        gates = sorted({g for _, cv, cs, form, _ in good
                        for pr in (cv + (cs if form in ('f2', 'f1d1') else []))
                        for g in pr})
        for i, g in enumerate(gates):
            w.writerow([i, g, nm(g), 'in'])
        for i, r in enumerate(good):
            w.writerow([i, r[0], nm(r[0]), 'out'])
    with open('gen/nl_buf.v', 'w') as f:
        f.write('// %d push-pull output nodes\n' % len(good))
        f.write('module nl_buf(input [%d:0] in, output [%d:0] y);\n'
                % (len(gates) - 1, len(good) - 1))
        gi = {g: i for i, g in enumerate(gates)}
        for i, (t, cv, cs, form, _) in enumerate(good):
            up = ' | '.join('(' + ' & '.join('in[%d]' % gi[g] for g in pr) + ')' for pr in cv)
            if form in ('f2', 'f1d1'):
                dn = ' | '.join('(' + ' & '.join('in[%d]' % gi[g] for g in pr) + ')' for pr in cs)
                f.write('  assign y[%d] = (%s) & ~(%s);  // %s\n' % (i, up, dn, nm(t)))
            else:
                f.write('  assign y[%d] = %s;  // %s\n' % (i, up, nm(t)))
        f.write('endmodule\n')
    print('wrote gen/nl_buf.v (%d nodes, %d gates)' % (len(good), len(gates)))


if __name__ == '__main__':
    main()
