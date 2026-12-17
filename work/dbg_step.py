import numpy as np, sim, sys

img_path = '../src/FPGA-netlist-tools/6502-test-code/AllSuiteA.bin'
base = 0x4000
nodes = sys.argv[1] if len(sys.argv) > 1 else 'out/tiny.nodes'
ref = np.unpackbits(np.fromfile(nodes, dtype=np.uint8).reshape(-1, 216),
                    axis=1, bitorder='little')[:, :1725]
c = sim.Chip()
img = open(img_path, 'rb').read()
c.mem[base:base + len(img)] = img
c.mem[0xFFFC] = base & 0xFF
c.mem[0xFFFD] = base >> 8
c.val = [int(x) for x in ref[0]]          # start from the C reference post-reset state
print('dumps', ref.shape[0])
for k in range(1, ref.shape[0]):
    c.step()
    got = np.array(c.val)
    d = np.nonzero(got != ref[k])[0]
    print('half-cycle %d: %d mismatches %s' % (k, len(d), [(int(i), int(got[i]), int(ref[k][i])) for i in d[:12]]))
