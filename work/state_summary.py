import csv, collections
import nl

p = nl.load_perfect6502()
names = nl.load_v6502_names()
nm = lambda i: (names.get(i) or ['n_%d' % i])[0]
phases = {'cp1', 'cclk', 'clk1', 'clk2', 'clk0'}

rows = list(csv.DictReader(open('gen/state_table.csv')))
print('state bits:', len(rows))
c = collections.Counter()
for r in rows:
    ens = [x for x in r['enable_candidates'].split() if x]
    if not ens:
        c['no gating transistor'] += 1
    elif all(e in phases for e in ens):
        c['clock-gated only'] += 1
    elif any(e in phases for e in ens):
        c['clock + logic gated'] += 1
    else:
        c['logic gated only'] += 1
for k, v in c.most_common():
    print('  %-24s %d' % (k, v))

# how many state bits have an architecturally meaningful name
named = sum(1 for r in rows if not r['name'].startswith(('n', 'q_', 'z_')))
print('state bits with a visual6502 name: %d' % named)
print('state bits by phase:', dict(collections.Counter(r['phase'] for r in rows)))
