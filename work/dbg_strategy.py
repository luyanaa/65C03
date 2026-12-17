"""Try alternative stabilisation strategies and see which reproduces the C reference."""
import numpy as np, sim

NODES = 1725
ref = np.unpackbits(np.fromfile('out/t24.nodes', dtype=np.uint8).reshape(-1, 216),
                    axis=1, bitorder='little')[:, :NODES]


class GlobalChip(sim.Chip):
    """Relax every node until nothing changes (chaotic iteration, no worklist)."""
    def recalc(self, seeds):
        for _ in range(50):
            changed = False
            for n in range(self.n):
                self._group, self._group_set = [], set()
                gv = self._add(n, sim.NOTHING)
                newv = 1 if gv in (sim.VCC, sim.PULLUP, sim.HI) else 0
                for m in self._group:
                    if self.val[m] != newv:
                        self.val[m] = newv
                        changed = True
            if not changed:
                break


def run(cls, n=24):
    c = cls()
    img = open('../src/FPGA-netlist-tools/6502-test-code/AllSuiteA.bin', 'rb').read()
    c.mem[0x4000:0x4000 + len(img)] = img
    c.mem[0xFFFC] = 0x00
    c.mem[0xFFFD] = 0x40
    c.val = [int(x) for x in ref[0]]
    bad = 0
    for k in range(1, min(n, ref.shape[0])):
        c.step()
        got = np.array(c.val)
        d = np.nonzero(got != ref[k])[0]
        if len(d):
            bad = k
            print('  %s: first divergence at half-cycle %d (%d nodes)' % (cls.__name__, k, len(d)))
            break
    if not bad:
        print('  %s: identical for %d half-cycles' % (cls.__name__, n))
    return bad


run(sim.Chip)
run(GlobalChip)
