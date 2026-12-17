"""Independent Python re-implementation of perfect6502's switch-level semantics.

Mirrors netlist_sim.c exactly:
  * group_value priority ladder  nothing < hi < pullup < pulldown < vcc < vss
    (`hi` = the node's previous value: the charge-storage rule)
  * group BFS over transistors whose gate is high (recursive, adjacency in
    transistor-index order, early return on already-visited nodes)
  * worklist stabilisation with the two dependency lists of netlist_sim.c
    (dependant = both channel nodes; left_dependant = c1, or c2 if c1 is a rail)
  * external drivers (setNode) are *pullup/pulldown flags*, each followed by a
    recalcNodeList, exactly like netlist_sim.c
"""
import nl

NOTHING, HI, PULLUP, PULLDOWN, VCC, VSS = 0, 1, 2, 3, 4, 5


class Chip:
    def __init__(self, netlist=None):
        self.nl = netlist or nl.load_perfect6502()
        n = self.n = self.nl['nodes']
        self.vcc, self.vss = self.nl['vcc'], self.nl['vss']
        self.named = self.nl['named']
        self.val = [0] * n
        self.pullup = [1 if v else 0 for v in self.nl['pullup']]
        self.pulldown = [0] * n

        self.adj = [[] for _ in range(n)]      # node -> [(gate, other)] in transistor order
        self.dep1 = [[] for _ in range(n)]     # gated-by-i channel nodes, when i rises
        self.dep0 = [[] for _ in range(n)]     # ... when i falls
        for g, a, b in self.nl['transistors']:
            self.adj[a].append((g, b))
            self.adj[b].append((g, a))
        seen1 = [set() for _ in range(n)]
        seen0 = [set() for _ in range(n)]
        for g, a, b in self.nl['transistors']:
            for x in (a, b):
                if x not in (self.vcc, self.vss) and x not in seen1[g]:
                    seen1[g].add(x)
                    self.dep1[g].append(x)
            x = a if a not in (self.vcc, self.vss) else b
            if x not in seen0[g]:
                seen0[g].add(x)
                self.dep0[g].append(x)

        self.mem = bytearray(65536)
        self.listin = []

    # ---- group evaluation (netlist_sim.c: addNodeToGroup) -------------------
    def _add(self, n, val):
        if n == self.vss:
            return VSS
        if n == self.vcc:
            return val if val == VSS else VCC
        if n in self._group_set:
            return val
        self._group_set.add(n)
        self._group.append(n)
        if val < PULLDOWN and self.pulldown[n]:
            val = PULLDOWN
        if val < PULLUP and self.pullup[n]:
            val = PULLUP
        if val < HI and self.val[n]:
            val = HI
        for g, other in self.adj[n]:
            if self.val[g]:
                val = self._add(other, val)
        return val

    def recalc_node(self, n):
        self._group, self._group_set = [], set()
        gv = self._add(n, NOTHING)
        newv = 1 if gv in (VCC, PULLUP, HI) else 0
        for m in self._group:
            if self.val[m] != newv:
                self.val[m] = newv
                deps = self.dep1[m] if newv else self.dep0[m]
                for d in deps:
                    if d not in self._out_set:
                        self._out_set.add(d)
                        self.listout.append(d)

    def recalc(self, seeds):
        self.listin = list(seeds)
        for _ in range(50):
            if not self.listin:
                break
            self.listout, self._out_set = [], set()
            for n in self.listin:
                self.recalc_node(n)
            self.listin, self.listout = self.listout, []

    # ---- external drivers (netlist_sim.c: setNode) --------------------------
    def set_node(self, n, v):
        self.pullup[n] = 1 if v else 0
        self.pulldown[n] = 0 if v else 1
        self.recalc([n])

    def ids(self, names):
        return [self.named[x] for x in names]

    def read_nodes(self, ids):
        return sum(1 << i for i, n in enumerate(ids) if self.val[n])

    def write_nodes(self, ids, value):
        # netlist_sim.c writeNodes(): set all driver flags, then ONE recalc pass
        for i, n in enumerate(ids):
            v = (value >> i) & 1
            self.pullup[n] = v
            self.pulldown[n] = 1 - v
        self.recalc(list(ids))

    def db(self):
        return self.read_nodes([self.named['db%d' % i] for i in range(8)])

    def ab(self):
        return self.read_nodes([self.named['ab%d' % i] for i in range(16)])

    def step(self):
        oldclk = self.val[self.named['clk0']]
        self.set_node(self.named['clk0'], 0 if oldclk else 1)
        if not oldclk:                          # clk0 rising edge: bus cycle
            ab = self.ab()
            if self.val[self.named['rw']]:
                self.write_nodes([self.named['db%d' % i] for i in range(8)], self.mem[ab])
            else:
                self.mem[ab] = self.db()

    def reset(self):
        self.set_node(self.named['res'], 0)
        self.set_node(self.named['clk0'], 1)
        self.set_node(self.named['rdy'], 1)
        self.set_node(self.named['so'], 0)
        self.set_node(self.named['irq'], 1)
        self.set_node(self.named['nmi'], 1)
        self.recalc(list(range(self.n)))        # stabilizeChip()
        for _ in range(16):
            self.step()
        self.set_node(self.named['res'], 1)
        return self
