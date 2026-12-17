"""Classify the pass nodes that had no small function: input pads vs real logic."""
import collections
import nl
from pass_extract import main as run

exact, partial, failed = run('out/a20k')
names = nl.load_v6502_names()
nm = lambda i: names.get(i, ['n_%d' % i])[0]

pads = {'res', 'irq', 'nmi', 'rdy', 'so', 'clk0'}
cls = collections.Counter()
for q in failed:
    n = nm(q)
    if n in pads or n.startswith('db') or n.startswith('ab'):
        cls['pad (external)'] += 1
    elif n.startswith('dpc'):
        cls['dpc* control'] += 1
    else:
        cls['other'] += 1
print('no-function nodes: %d' % len(failed))
for k, v in cls.items():
    print('   %-18s %d' % (k, v))
print('other examples:', [(q, nm(q)) for q in failed if not (nm(q) in pads or nm(q).startswith(('db', 'ab', 'dpc')))][:12])
print('alias examples:', [(q, nm(q), nm(S[0])) for q, S, _ in exact[:10]])
