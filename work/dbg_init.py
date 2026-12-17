import numpy as np, sim, sys

img_path = sys.argv[1] if len(sys.argv) > 1 else '../src/FPGA-netlist-tools/6502-test-code/AllSuiteA.bin'
base = int(sys.argv[2], 0) if len(sys.argv) > 2 else 0x4000
nodes = sys.argv[3] if len(sys.argv) > 3 else 'out/tiny.nodes'

ref = np.unpackbits(np.fromfile(nodes, dtype=np.uint8).reshape(-1, 216),
                    axis=1, bitorder='little')[:, :1725]
c = sim.Chip()
img = open(img_path, 'rb').read()
c.mem[base:base + len(img)] = img
if base + len(img) < 0xFFFC:
    c.mem[0xFFFC] = base & 0xFF
    c.mem[0xFFFD] = base >> 8
c.reset()
print('ref dumps:', ref.shape[0])
for k in range(ref.shape[0]):
    got = np.array(c.val)
    d = np.nonzero(got != ref[k])[0]
    print('dump %d: %d mismatches %s' % (k, len(d), [(int(i), int(got[i]), int(ref[k][i])) for i in d[:10]]))
    if k + 1 < ref.shape[0]:
        c.step(); c.step()
