#!/usr/bin/env python3
"""gen_cellmodels.py -- functional Verilog model of the TR10 cmp_sc cells.

The files under ~/TR10/libs.ref/*/verilog/ are *empty* boxes (ports only), so
yosys cannot use them for a SAT/equivalence proof: a SAT solver needs the
boolean function of every cell.  This script rebuilds that function from the
Liberty file (the `function` / `ff` attributes are the same source ABC uses
when it maps), and prints one Verilog module per cell.

Usage:
    python3 work/gen_cellmodels.py LIB OUT.v [CELL ...]

With no CELL arguments all cells of the library are emitted.

Conversion of the Liberty expression syntax (see the Liberty reference):
    !a        negation            -> ~a
    a*b       AND                 -> (a&b)
    a+b       OR                  -> (a|b)
    a^b       XOR                 -> (a^b)
    a'b       postfix NOT of a    -> (~a&b)
    '         apply to the whole preceding term
Constants 0/1 stay.  The langauge has no parentheses of its own, so a small
operator-precedence parser is used instead of a regex rewrite.

Sequential cells (`ff (IQ, IQN) { next_state, clocked_on, clear, preset }`)
become an `always @(posedge CK ...)` register with asynchronous clear/preset
(the liberty `clear`/`preset` are the asynchronous ones, `SR` is the
synchronous set/reset).

Outputs are declared in the port order of the cell, inputs after them, so a
netlist that connects by name works unchanged.
"""

import re
import sys


# --------------------------------------------------------------- expression
class Parser:
    """Recursive descent over the liberty function syntax."""

    def __init__(self, s):
        self.s = s
        self.i = 0

    def peek(self):
        return self.s[self.i] if self.i < len(self.s) else ""

    def eat(self, tok):
        if self.peek() == tok:
            self.i += 1
            return True
        return False

    def parse(self):
        e = self.expr()
        if self.i != len(self.s):
            raise ValueError("trailing input: %r at %d" % (self.s, self.i))
        return e

    # lowest precedence: + (OR)
    def expr(self):
        e = self.term()
        while self.peek() == "+":
            self.i += 1
            e = "(%s|%s)" % (e, self.term())
        return e

    # * (AND)
    def term(self):
        e = self.factor()
        while self.peek() == "*":
            self.i += 1
            e = "(%s&%s)" % (e, self.factor())
        return e

    # ^ (XOR), ' (not of the preceding factor)
    def factor(self):
        e = self.unary()
        while True:
            if self.peek() == "^":
                self.i += 1
                e = "(%s^%s)" % (e, self.unary())
            elif self.peek() == "'":
                self.i += 1
                e = "(~%s)" % e
            else:
                return e

    def unary(self):
        if self.eat("!"):
            return "(~%s)" % self.unary()
        return self.atom()

    def atom(self):
        if self.eat("("):
            e = self.expr()
            if not self.eat(")"):
                raise ValueError("missing ) in %r" % self.s)
            return e
        m = re.match(r"[A-Za-z_][A-Za-z0-9_]*", self.s[self.i:])
        if m:
            self.i += len(m.group(0))
            return m.group(0)
        if self.eat("0"):
            return "1'b0"
        if self.eat("1"):
            return "1'b1"
        raise ValueError("bad token in %r at %d" % (self.s, self.i))


def conv(expr):
    return Parser(expr.strip()).parse()


# ---------------------------------------------------------------------- lib
def blocks(txt, head):
    """Yield (name, body) for every `head (name) { ... }` with brace matching."""
    for m in re.finditer(r"(?m)^\s*" + head + r"\s*\(\s*(\w+)\s*\)\s*\{", txt):
        depth = 0
        for j in range(m.end() - 1, len(txt)):
            if txt[j] == "{":
                depth += 1
            elif txt[j] == "}":
                depth -= 1
                if depth == 0:
                    break
        yield m.group(1), txt[m.end():j]


def cells(txt):
    """Yield (cellname, body) for each cell in the liberty file."""
    for m in re.finditer(r"(?m)^\s*cell\s*\(\s*(\w+)\s*\)\s*\{", txt):
        depth = 0
        for j in range(m.end() - 1, len(txt)):
            if txt[j] == "{":
                depth += 1
            elif txt[j] == "}":
                depth -= 1
                if depth == 0:
                    break
        yield m.group(1), txt[m.end():j]


def attr(body, name):
    """Liberty attributes: `name : value;` or `name : "value";`."""
    m = re.search(r'(?<![\w.])' + name + r'\s*:\s*("([^"]*)"|[^;\s]+)\s*;', body)
    if not m:
        return None
    return m.group(2) if m.group(2) is not None else m.group(1)


def parse_cell(body):
    """pins: [(name, direction, function_or_None)] and the ff block."""
    pins = []
    for name, pbody in blocks(body, "pin"):
        d = attr(pbody, "direction") or "input"
        f = attr(pbody, "function")
        pins.append((name, d, f))
    ff = None
    m = re.search(r"ff\s*\(\s*(\w+)\s*,\s*(\w+)\s*\)\s*\{", body)
    if m:
        depth = 0
        for j in range(m.end() - 1, len(body)):
            if body[j] == "{":
                depth += 1
            elif body[j] == "}":
                depth -= 1
                if depth == 0:
                    break
        fbody = body[m.end():j]
        ff = {
            "iq": m.group(1),
            "iqn": m.group(2),
            "next_state": attr(fbody, "next_state"),
            "clocked_on": attr(fbody, "clocked_on"),
            "clear": attr(fbody, "clear"),
            "preset": attr(fbody, "preset"),
        }
    return pins, ff


def model(name, pins, ff):
    outs = [p for p in pins if p[1] == "output"]
    ins = [p for p in pins if p[1] == "input"]
    out_names = {p[0] for p in outs}

    lines = ["module %s (%s);" % (
        name, ", ".join([p[0] for p in outs] + [p[0] for p in ins]))]
    for p in outs:
        lines.append("  output %s;" % p[0])
    for p in ins:
        lines.append("  input %s;" % p[0])

    if ff is not None:
        iq = "IQ" + ("0" if "IQ0" in (ff["iq"] or "") else "")
        iq = ff["iq"]
        clk = ff["clocked_on"]
        # a cell can carry several ff blocks (DFF2); handled one at a time
        lines.append("  reg %s;" % iq)
        edge = "posedge %s" % clk
        for nm, key, val in (("clear", "clear", 0), ("preset", "preset", 1)):
            if ff[key]:
                lines.append("  wire %s_w = %s;" % (nm, conv(ff[key])))
                edge += " or posedge %s_w" % nm
        lines.append("  always @(%s)" % edge)
        cond = []
        for nm, key, val in (("clear", "clear", 0), ("preset", "preset", 1)):
            if ff[key]:
                cond.append("if (%s_w) %s <= 1'b%d;" % (nm, iq, val))
        nx = conv(ff["next_state"])
        if cond:
            lines.append("    %s else %s <= %s;" % (" ".join(cond), iq, nx))
        else:
            lines.append("    %s <= %s;" % (iq, nx))
        for p in outs:
            f = p[2]
            if f is None:
                continue
            if f.strip() == ff["iq"]:
                lines.append("  assign %s = %s;" % (p[0], iq))
            elif f.strip() == ff["iqn"]:
                lines.append("  assign %s = ~%s;" % (p[0], iq))
            else:
                lines.append("  assign %s = %s;" % (p[0], conv(f)))
    else:
        for p in outs:
            if p[2] is None:
                raise SystemExit("cell %s: output %s has no function" % (name, p[0]))
        for p in outs:
            lines.append("  assign %s = %s;" % (p[0], conv(p[2])))

    lines.append("endmodule")
    return "\n".join(lines)


def main():
    lib, out = sys.argv[1], sys.argv[2]
    want = set(sys.argv[3:])
    txt = open(lib).read()
    chunks = []
    for name, body in cells(txt):
        if want and name not in want:
            continue
        pins, ff = parse_cell(body)
        try:
            chunks.append(model(name, pins, ff))
        except Exception as e:  # pragma: no cover - lib parse problem
            raise SystemExit("cell %s: %s" % (name, e))
    header = ("// generated by work/gen_cellmodels.py from\n"
              "//   %s\n"
              "// do not edit; one Verilog module per TR10 cell, function taken from\n"
              "// the liberty `function` / `ff` attributes.\n\n" % lib)
    open(out, "w").write(header + "\n\n".join(chunks) + "\n")
    print("wrote %s: %d cells" % (out, len(chunks)))


if __name__ == "__main__":
    main()
