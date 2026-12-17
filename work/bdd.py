"""A minimal ROBDD package (variables are netlist node ids)."""


class BDD:
    def __init__(self):
        self.nodes = {}          # id -> (var, low, high)
        self.unique = {}
        self.next_id = 0
        self.FALSE = self.mk(1 << 30, 0, 0)   # var sentinel, low=high=0
        self.TRUE = self.mk(1 << 30, 1, 1)
        self.apply_cache = {}
        self.not_cache = {}

    def mk(self, var, low, high):
        if low == high:
            return low
        key = (var, low, high)
        if key in self.unique:
            return self.unique[key]
        i = self.next_id
        self.next_id += 1
        self.nodes[i] = key
        self.unique[key] = i
        return i

    def var(self, v):
        return self.mk(v, self.FALSE, self.TRUE)

    def _top(self, a, b):
        va = self.nodes[a][0] if a in self.nodes else 1 << 30
        vb = self.nodes[b][0] if b in self.nodes else 1 << 30
        return min(va, vb)

    def apply(self, op, a, b):
        if a in (self.FALSE, self.TRUE) or b in (self.FALSE, self.TRUE):
            if op == 'and':
                if a == self.FALSE or b == self.FALSE:
                    return self.FALSE
                return b if a == self.TRUE else a
            else:
                if a == self.TRUE or b == self.TRUE:
                    return self.TRUE
                return b if a == self.FALSE else a
        key = (op, a, b)
        if key in self.apply_cache:
            return self.apply_cache[key]
        var = self._top(a, b)
        a_lo, a_hi = (a, a) if a not in self.nodes or self.nodes[a][0] != var else self.nodes[a][1:]
        b_lo, b_hi = (b, b) if b not in self.nodes or self.nodes[b][0] != var else self.nodes[b][1:]
        lo = self.apply(op, a_lo, b_lo)
        hi = self.apply(op, a_hi, b_hi)
        r = self.mk(var, lo, hi)
        self.apply_cache[key] = r
        return r

    def AND(self, a, b):
        return self.apply('and', a, b)

    def OR(self, a, b):
        return self.apply('or', a, b)

    def NOT(self, a):
        if a == self.FALSE:
            return self.TRUE
        if a == self.TRUE:
            return self.FALSE
        if a in self.not_cache:
            return self.not_cache[a]
        var, lo, hi = self.nodes[a]
        r = self.mk(var, self.NOT(lo), self.NOT(hi))
        self.not_cache[a] = r
        return r

    def support(self, a):
        out = set()
        stack = [a]
        seen = set()
        while stack:
            n = stack.pop()
            if n in (self.FALSE, self.TRUE) or n in seen:
                continue
            seen.add(n)
            var, lo, hi = self.nodes[n]
            out.add(var)
            stack += [lo, hi]
        return out

    def size(self, a):
        seen = set()
        stack = [a]
        while stack:
            n = stack.pop()
            if n in (self.FALSE, self.TRUE) or n in seen:
                continue
            seen.add(n)
            var, lo, hi = self.nodes[n]
            stack += [lo, hi]
        return len(seen)
