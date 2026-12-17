#!/usr/bin/env python3
"""analyze_latch_rule.py -- which next-state *rule* does each latch obey?

analyze_latch_transition.py already answers "does our rule reproduce the golden
transition?" (eval / hold / other) for the single rule the model uses

    A  eval  : en ? (~dn & up) : hold

This script answers the question that matters for a divergence that survives any
capture-slot choice: *is the golden value a function of (en, dn, up, H) at all?*
It evaluates four rules on the golden record r (teacher-forced, nothing
accumulates) and compares each with the golden value at r+1:

    A  eval      : en ? (~dn & up) : H          -- what gen_seq.py emits today
    B  charge    : dn ? 1'b0 : (up ? 1'b1 : H)  -- charge node: hold when undriven
    C  gated     : en ? (dn ? 0 : up ? 1 : H) : H
    D  charge+en : (dn & en) ? 0 : ((up & en) ? 1 : H)

B/C/D need no new inputs -- they are the same three signals with hold semantics.
If a latch is explained by one of them, the fix is in the generator (equation
form).  If none of them explains the transition, the level depends on something
that is not in (en, dn, up, H) at all: charge sharing with a neighbour, i.e. the
L1 residual of SPEC.md 7.1/7.3.

usage:  python3 analyze_latch_rule.py [group ...]     (default: address + buses)
"""
import re
import sys
from collections import Counter

DUMP, REC, LATCHES = 'out/m2.nodes', 216, 410

flat = open('gen/nl6502_flat.v').read()
ff = open('gen/nl6502_synth_ff.v').read()
q_map = {int(k): int(n) for n, k in re.findall(r'assign nd\[(\d+)\] = q\[(\d+)\];', flat)}
gin_map = {int(i): int(n) for i, n in re.findall(r'assign g_in\[(\d+)\] = nd\[(\d+)\];', flat)}
names = {}
for line in open('gen/name_table.csv'):
    p = line.strip().split(',')
    if len(p) >= 2 and p[0].isdigit():
        names[int(p[0])] = p[1]

en = {int(k): v.strip() for k, v in re.findall(r'wire en(\d+) = (.*?);', ff)}
dn = {int(k): v.strip() for k, v in re.findall(r'wire dn(\d+) = (.*?);', ff)}
up = {int(k): v.strip() for k, v in re.findall(r'wire up(\d+) = (.*?);', ff)}
dnext = {int(k): v.strip() for k, v in re.findall(r'assign d\[(\d+)\] = (.*?);', ff)}


def convert(s):
    s = s.strip()
    depth = 0
    for i, ch in enumerate(s):
        if ch == '(':
            depth += 1
        elif ch == ')':
            depth -= 1
        elif ch == '?' and depth == 0:
            d2 = 0
            for j in range(i + 1, len(s)):
                if s[j] == '(':
                    d2 += 1
                elif s[j] == ')':
                    d2 -= 1
                elif s[j] == ':' and d2 == 0:
                    return '(%s if %s else %s)' % (convert(s[i + 1:j]), convert(s[:i]),
                                                   convert(s[j + 1:]))
    s = re.sub(r"1'b0", '0', s)
    s = re.sub(r"1'b1", '1', s)
    s = re.sub(r'gin\[(\d+)\]', lambda m: 'GI_%s' % m.group(1), s)
    s = re.sub(r'\bq\[(\d+)\]', lambda m: 'Q_%s' % m.group(1), s)
    s = re.sub(r'\bd\[(\d+)\]', lambda m: 'D_%s' % m.group(1), s)
    s = re.sub(r'\b(en|dn|up)(\d+)\b', lambda m: '%s_%s' % (m.group(1).upper(), m.group(2)), s)
    s = s.replace('~', ' not ')
    s = s.replace('|', ' or ')
    s = s.replace('&', ' and ')
    return s


sig = {}
for k in en:
    sig['EN_%d' % k] = convert(en[k])
    sig['DN_%d' % k] = convert(dn[k])
    sig['UP_%d' % k] = convert(up[k])
for k in dnext:
    sig['D_%d' % k] = convert(dnext[k])
NAME_RE = re.compile(r'\b([EDU][NUP]?|D)_(\d+)\b')


def resolve(name, base, memo):
    if name in memo:
        return memo[name]
    expr = sig[name]
    local = {'__builtins__': {}}
    for a, b in NAME_RE.findall(expr):
        sub = '%s_%s' % (a, b)
        if sub in sig:
            local[sub] = resolve(sub, base, memo)
    local.update(base)
    memo[name] = int(bool(eval(expr, {'__builtins__': {}}, local)))
    return memo[name]


def signals(k, rec):
    memo, base = {}, {}
    for i, n in gin_map.items():
        base['GI_%d' % i] = rec[n]
    for kk, n in q_map.items():
        base['Q_%d' % kk] = rec[n]
    return tuple(resolve(x, base, memo) for x in ('EN_%d' % k, 'DN_%d' % k, 'UP_%d' % k))


data = open(DUMP, 'rb').read()
nrec = len(data) // REC
recs = []
for r in range(nrec):
    base = r * REC
    recs.append([(data[base + n // 8] >> (n % 8)) & 1 for n in range(1725)])


RULES = {
    'A eval':      lambda e, d, u, h: (1 - d) & u if e else h,
    'B charge':    lambda e, d, u, h: 0 if d else (1 if u else h),
    'C gated':     lambda e, d, u, h: (0 if d else (1 if u else h)) if e else h,
    'D charge+en': lambda e, d, u, h: 0 if (d & e) else (1 if (u & e) else h),
}

def main():
    stats = {k: {r: 0 for r in RULES} for k in range(LATCHES)}
    for r in range(nrec - 1):
        rec = recs[r]
        for k in range(LATCHES):
            h = rec[q_map[k]]
            g = recs[r + 1][q_map[k]]
            e, d, u = signals(k, rec)
            for nm, fn in RULES.items():
                stats[k][nm] += (fn(e, d, u, h) == g)

    print('transitions per latch: %d' % (nrec - 1))
    print('%-14s %-4s %-4s %-6s %-6s %-6s %-6s %-6s'
          % ('name', 'node', 'q', 'A', 'B', 'C', 'D', 'n'))
    sel = [k for k in range(LATCHES)
           if re.match(r'^(adh|adl|pcl|pch|idb|sb|abh|abl|ab)\d+$', names.get(q_map[k], ''))]
    for k in sorted(sel, key=lambda k: names.get(q_map[k], '')):
        s = stats[k]
        print('%-14s %-4d %-4d %-6d %-6d %-6d %-6d %-6d'
              % (names.get(q_map[k], ''), q_map[k], k, s['A eval'], s['B charge'],
                 s['C gated'], s['D charge+en'], nrec - 1))

    print()
    print('whole latch set, total matches over %d transitions:' % ((nrec - 1) * LATCHES))
    for nm in RULES:
        t = sum(stats[k][nm] for k in range(LATCHES))
        print('  %-12s %6d (%.2f%%)' % (nm, t, 100.0 * t / ((nrec - 1) * LATCHES)))
    best = Counter()
    for k in range(LATCHES):
        best[max(RULES, key=lambda nm: (stats[k][nm], nm))] += 1
    print('  best rule per latch: %s' % dict(best))


if __name__ == '__main__':
    main()
