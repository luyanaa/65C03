import numpy as np, sim, nl
names = nl.load_v6502_names()
def nm(i): return '/'.join(names.get(i, ['n_%d' % i]))

ref = np.unpackbits(np.fromfile('out/t24.nodes', dtype=np.uint8).reshape(-1, 216),
                    axis=1, bitorder='little')[:, :1725]
c = sim.Chip()
img = open('../src/FPGA-netlist-tools/6502-test-code/AllSuiteA.bin', 'rb').read()
c.mem[0x4000:0x4000 + len(img)] = img
c.mem[0xFFFC] = 0x00; c.mem[0xFFFD] = 0x40
c.reset()
got = np.array(c.val)
d = np.nonzero(got != ref[0])[0]
print('post-reset: %d mismatches' % len(d))
print([(int(i), nm(int(i)), int(got[i]), int(ref[0][i])) for i in d[:40]])
