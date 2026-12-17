import csv, sys
import numpy as np
import nl

p = nl.load_perfect6502()
names = nl.load_v6502_names()
byname = {}
for i, v in names.items():
    for x in v:
        byname.setdefault(x.lstrip('#~'), i)
nm = lambda i: (names.get(i) or ['n_%d' % i])[0]
raw = np.fromfile('out/a20k.nodes', dtype=np.uint8)
X = np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :1725]

q = int(sys.argv[1])
en = byname[sys.argv[2]]
d = int(sys.argv[3])
print('q=%d %s  en=%d %s  d=%d %s' % (q, nm(q), en, nm(en), d, nm(d)))
print('k clk q en d   model')
bad = 0
for k in range(0, 40):
    pred = X[k, en] * X[k, d] + (1 - X[k, en]) * X[k, q]
    flag = '' if pred == X[k + 1, q] else '  <-- model predicts %d' % pred
    print('%2d %d   %d  %d  %d   %d%s' % (k, (k + 1) % 2, X[k, q], X[k, en], X[k, d], X[k + 1, q], flag))
