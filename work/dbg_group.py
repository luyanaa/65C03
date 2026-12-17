import numpy as np, sim, nl, sys

NODES = 1725
names = nl.load_v6502_names()
def nm(i):
    return '/'.join(names.get(i, ['n_%d' % i]))

ref = np.unpackbits(np.fromfile('out/t24.nodes', dtype=np.uint8).reshape(-1, 216),
                    axis=1, bitorder='little')[:, :NODES]
c = sim.Chip()
img = open('../src/FPGA-netlist-tools/6502-test-code/AllSuiteA.bin', 'rb').read()
c.mem[0x4000:0x4000 + len(img)] = img
c.mem[0xFFFC] = 0x00
c.mem[0xFFFD] = 0x40
c.val = [int(x) for x in ref[0]]

first = None
for k in range(1, ref.shape[0]):
    c.step()
    got = np.array(c.val)
    d = np.nonzero(got != ref[k])[0]
    if len(d):
        print('first divergence at half-cycle %d: %d nodes' % (k, len(d)))
        for i in d[:12]:
            print('   node %4d %-24s mine=%d c=%d' % (i, nm(int(i)), got[i], ref[k][i]))
        first = k
        break

if first:
    # print the group of the first differing node in the *reference* state
    for target in [int(x) for x in d[:4]]:
        for label, vals in (('mine', [int(x) for x in got]), ('c', [int(x) for x in ref[k]])):
            c.val = list(vals)
            c._group, c._group_set = [], set()
            c._seen = c._group_set
            gv = c._add(target, sim.NOTHING)
            print('node %d (%s) group value %d -> %d ; members: %s' %
                  (target, nm(target), gv, 1 if gv in (4, 2, 1) else 0,
                   [(m, nm(m), vals[m], 'PU' if c.pullup[m] else '') for m in c._group]))
