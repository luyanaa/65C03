import sys
import numpy as np
import nl

p = nl.load_perfect6502()
names = nl.load_v6502_names()
nm = lambda i: names.get(i, ['n_%d' % i])[0]
raw = np.fromfile('out/a20k.nodes', dtype=np.uint8)
X = np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :1725]

q, en, d = int(sys.argv[1]), int(sys.argv[2]), int(sys.argv[3])
print('q=%s en=%s d=%s' % (nm(q), nm(en), nm(d)))
print('k  clk q en d')
for k in range(0, 24):
    print('%2d %d   %d  %d  %d' % (k, (k + 1) % 2, X[k, q], X[k, en], X[k, d]))
