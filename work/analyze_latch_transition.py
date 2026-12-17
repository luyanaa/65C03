#!/usr/bin/env python3
"""analyze_latch_transition.py -- reverse-engineer the rule of each latch.

For every latch k and every half-cycle r we have, from the golden trace:
    H = value at r          (hold)
    G = value at r + 1      (what the netlist actually did)
and, teacher-forced from the r-th record's network values, the value our current
next-state equation predicts:
    P = en ? (~dn & up) : q[k]

Classify each (latch, r) sample:
    eval  P == G   -> rule correct/at least consistent
    hold  H == G   -> the latch simply kept its charge
    other neither  -> needs a different rule (phase / charge / bug)

Aggregates per latch, prints the worst latches with names, and writes
gen/latch_rule_class.csv.
"""
import re
from collections import Counter

DUMP = 'out/m2.nodes'
REC = 216
LATCHES = 410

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

# ------------------------------------------------------------------ records
data = open(DUMP, 'rb').read()
nrec = len(data) // REC
recs = []
for r in range(nrec):
    base = r * REC
    bits = [0] * 1725
    for n in range(1725):
        byte = data[base + n // 8]
        bits[n] = (byte >> (n % 8)) & 1
    recs.append(bits)
print('records: %d (transitions %d)' % (nrec, nrec - 1))


# ------------------------------------------------------------------ eval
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
    s = re.sub(r'q\[(\d+)\]', lambda m: 'Q_%s' % m.group(1), s)
    s = re.sub(r'd\[(\d+)\]', lambda m: 'D_%s' % m.group(1), s)
    s = re.sub(r'\b(en|dn|up)(\d+)\b', lambda m: '%s_%s' % (m.group(1).upper(), m.group(2)), s)
    s = s.replace('~', ' not ')
    s = s.replace('|', ' or ')
    s = s.replace('&', ' and ')
    return s


def make_eval(idx):
    """returns f(rec) -> int for latch idx, evaluating d[idx] recursively"""
    expr = convert(dnext[idx])
    deps = [int(x) for x in re.findall(r'\bD(\d+)\b', expr)]
    for k in re.findall(r'\b(?:EN|DN|UP)_(\d+)\b', expr):
        pass
    return expr, deps


sig_expr = {}
for k in en:
    sig_expr['EN_%d' % k] = convert(en[k])
    sig_expr['DN_%d' % k] = convert(dn[k])
    sig_expr['UP_%d' % k] = convert(up[k])
for k in dnext:
    sig_expr['D_%d' % k] = convert(dnext[k])

NAME_RE = re.compile(r'\b([EDU][NUP]?|D)_(\d+)\b')


def resolve(name, base, memo):
    if name in memo:
        return memo[name]
    expr = sig_expr[name]
    local = {'__builtins__': {}}
    for prefix, idx in NAME_RE.findall(expr):
        sub = '%s_%s' % (prefix, idx)
        if sub in sig_expr:
            local[sub] = resolve(sub, base, memo)
    local.update(base)
    memo[name] = int(bool(eval(expr, {'__builtins__': {}}, local)))
    return memo[name]


def latch_next(k, rec):
    memo = {}
    base = {}
    for i, n in gin_map.items():
        base['GI_%d' % i] = rec[n]
    for kk, n in q_map.items():
        base['Q_%d' % kk] = rec[n]
    return resolve('D_%d' % k, base, memo)


stats = {k: Counter() for k in range(LATCHES)}
# toggle class: G == ~H (clock-chain structures that invert every half cycle)
for r in range(nrec - 1):
    rec = recs[r]
    for k in range(LATCHES):
        node = q_map[k]
        H = rec[node]
        G = recs[r + 1][node]
        P = latch_next(k, rec)
        if G == 1 - H:
            stats[k]['tog'] += 1
        if P == G:
            stats[k]['eval'] += 1
        elif H == G:
            stats[k]['hold'] += 1
        else:
            stats[k]['other'] += 1

rows = []
cls = {}
for k in range(LATCHES):
    c = stats[k]
    tot = c['eval'] + c['hold'] + c['other']
    rows.append((c['eval'], c['hold'], c['other'], tot, k))
    if tot and c['tog'] == tot:
        cls[k] = 'toggle'
    elif tot and c['eval'] == tot:
        cls[k] = 'eval'
    elif c['eval'] >= 0.95 * tot:
        cls[k] = 'eval'
    else:
        cls[k] = 'other'
rows.sort(key=lambda x: (-x[2], x[0]))
print('\nworst latches (other  eval  hold  n  k  node  name):')
for e, h, o, t, k in rows[:26]:
    print('  other=%3d eval=%3d hold=%3d n=%3d  q[%3d] node %4d %s'
          % (o, e, h, t, k, q_map[k], names.get(q_map[k], '')))

tot_eval = sum(r[0] for r in rows)
tot_hold = sum(r[1] for r in rows)
tot_other = sum(r[2] for r in rows)
n = tot_eval + tot_hold + tot_other
print('\nall latches: eval %d (%.2f%%), hold %d (%.2f%%), other %d (%.2f%%)'
      % (tot_eval, 100.0 * tot_eval / n, tot_hold, 100.0 * tot_hold / n,
         tot_other, 100.0 * tot_other / n))
bad = [r for r in rows if r[2] > 0]
print('latches with any "other" sample: %d' % len(bad))

from collections import Counter as _C
print('class counts: %s' % dict(_C(cls.values())))
print('toggle latches: %s' % [(k, q_map[k], names.get(q_map[k], ''))
                             for k in sorted(cls) if cls[k] == 'toggle'])
with open('gen/latch_rule_class.csv', 'w') as f:
    f.write('q_index,node,name,class,eval,hold,tog,other,n\n')
    for e, h, o, t, k in sorted(rows, key=lambda x: x[4]):
        f.write('%d,%d,%s,%s,%d,%d,%d,%d,%d\n'
                % (k, q_map[k], names.get(q_map[k], ''), cls[k], e, h,
                   stats[k]['tog'], o, t))
print('wrote gen/latch_rule_class.csv')
