#!/usr/bin/env python3
"""analyze_zpalu.py -- independent check of a trace_zpalu run.

Nothing here shares code with work/zpalu_c.c.  The expected bus transactions and
the expected arithmetic are recomputed from the *image* with plain Python
integers (the same idea as the reference model inside work/mac/tb_zpalu.v), and
the whole zero page is then rebuilt half cycle by half cycle from the trace:
every byte that changed must be accounted for by either a CPU write (read off
<prefix>.io) or a coprocessor transaction (read off the log).

usage:
  ./analyze_zpalu.py <prefix> <log> <image.bin>

prints, all measured from the files and nothing assumed:
  1. what the model did (instructions, transactions, changed bytes)
  2. the transactions and the resulting zero page vs the reference model
  3. per escape opcode: CPU halves, stall halves, total halves, program cycles
  4. the frozen address bus during every stall window
  5. a half-by-half dump of one stalled instruction (ADDZ)
  6. the transaction log excerpt for ADDZ and INCW

exit status 0 = every check passed; the PASS line at the end is the evidence.
"""
import sys

MNEM = {0x04: "LDZ", 0x80: "MOVZ", 0x44: "ADDZ", 0x64: "SUBZ",
        0x82: "INCW", 0x89: "DECW", 0xC2: "ADDW", 0xE2: "SUBW"}

errors = []
checks = 0


def chk(cond, msg):
    global checks
    checks += 1
    if not cond:
        errors.append(msg)


def ref_apply(zp, dptr, op, x):
    """(transaction list, new D).  txn = (addr, rw, data), rw 1 = read.
    Order = the micro-sequencer order S1..SN of work/mac/nl6502_zpalu.v."""
    t = []
    lo, hi = zp[x], zp[(x + 1) & 0xFF]
    dl, dh = zp[dptr], zp[(dptr + 1) & 0xFF]
    if op == 0x04:                                   # LDZ zp : D <- zp
        return t, x
    if op == 0x80:                                   # MOVZ zp
        t += [(x, 1, zp[x]), (dptr, 0, zp[x])]
        zp[dptr] = zp[x]
        return t, dptr
    if op == 0x44:                                   # ADDZ zp
        r = (dl + zp[x]) & 0xFF
        t += [(x, 1, zp[x]), (dptr, 1, dl), (dptr, 0, r)]
        zp[dptr] = r
        return t, dptr
    if op == 0x64:                                   # SUBZ zp
        r = (dl - zp[x]) & 0xFF
        t += [(x, 1, zp[x]), (dptr, 1, dl), (dptr, 0, r)]
        zp[dptr] = r
        return t, dptr
    if op in (0x82, 0x89):                           # INCW / DECW zp
        v = lo + 256 * hi
        v = (v + 1) & 0xFFFF if op == 0x82 else (v - 1) & 0xFFFF
        t += [(x, 1, lo), ((x + 1) & 0xFF, 1, hi),
              (x, 0, v & 0xFF), ((x + 1) & 0xFF, 0, (v >> 8) & 0xFF)]
        zp[x] = v & 0xFF
        zp[(x + 1) & 0xFF] = (v >> 8) & 0xFF
        return t, dptr
    # ADDW / SUBW zp
    a = dl + 256 * dh
    b = lo + 256 * hi
    v = (a + b) & 0xFFFF if op == 0xC2 else (a - b) & 0xFFFF
    t += [(x, 1, lo), ((x + 1) & 0xFF, 1, hi),
          (dptr, 1, dl), ((dptr + 1) & 0xFF, 1, dh),
          (dptr, 0, v & 0xFF), ((dptr + 1) & 0xFF, 0, (v >> 8) & 0xFF)]
    zp[dptr] = v & 0xFF
    zp[(dptr + 1) & 0xFF] = (v >> 8) & 0xFF
    return t, dptr


def read_image(path):
    """the raw 64K image written by trace_zpalu --save-image"""
    data = open(path, "rb").read()
    chk(len(data) == 65536, "image %s is %d bytes, expected 65536" % (path, len(data)))
    return {a: data[a] for a in range(len(data))}


def read_dump(path):
    mem = {}
    with open(path) as f:
        for line in f:
            if line.startswith("#"):
                continue
            v = line.split()
            if not v:
                continue
            base = int(v[0], 16)
            for i, b in enumerate(v[1:17]):
                mem[base + i] = int(b, 16)
    return mem


def read_io(path):
    """trace_zpalu's .io: decimal columns, except ab/db/pc/ir which are hex."""
    hexcols = ("ab", "db", "pc", "ir")
    rows = []
    with open(path) as f:
        head = f.readline().strip().split(",")
        for line in f:
            v = line.strip().split(",")
            if len(v) < len(head):
                continue
            rows.append({k: (int(x, 16) if k in hexcols else int(x))
                         for k, x in zip(head, v)})
    return rows


def read_log(path):
    instrs, zlines = [], []
    with open(path) as f:
        for line in f:
            v = line.split()
            if not v:
                continue
            if v[0] == "I":
                instrs.append({"pc": int(v[1], 16), "op": int(v[2], 16),
                               "x": int(v[3], 16), "txn": []})
            elif v[0] == "T":
                chk(instrs, "T line before any I line")
                instrs[-1]["txn"].append((int(v[1], 16), int(v[2]), int(v[3], 16)))
            elif v[0] == "Z":
                zlines.append((int(v[1], 16), int(v[2], 16)))
            else:
                chk(False, "bad log line: %r" % line.rstrip())
    return instrs, zlines


def main():
    if len(sys.argv) < 4:
        print(__doc__)
        return 2
    prefix, logpath, imagepath = sys.argv[1], sys.argv[2], sys.argv[3]

    image = read_image(imagepath)
    zp0 = [image.get(a, 0) for a in range(256)]
    ram = read_dump(prefix + ".ram")
    rows = read_io(prefix + ".io")
    instrs, zlines = read_log(logpath)
    ntxn = sum(len(i["txn"]) for i in instrs)

    print("=" * 100)
    print("1. WHAT THE MODEL DID")
    print("   image %s" % imagepath)
    print("   log   %s" % logpath)
    print("   %d escape instructions, %d coprocessor transactions, %d changed zero-page bytes"
          % (len(instrs), ntxn, len(zlines)))
    counts = {}
    for i in instrs:
        counts.setdefault(i["op"], []).append(i)
    for op in sorted(counts):
        print("     $%02X %-4s  %d x, %d stolen bus cycles"
              % (op, MNEM[op], len(counts[op]),
                 sum(len(i["txn"]) for i in counts[op])))

    print("=" * 100)
    print("2. TRANSACTIONS AND RESULT vs AN INDEPENDENT REFERENCE MODEL")
    print("   reference: plain Python integers over the ISA table, transaction")
    print("   order S1..SN of nl6502_zpalu.v, starting from the image's zero page")
    zp = list(zp0)
    dptr = 0
    txn_bad = 0
    for i in instrs:
        exp, dptr = ref_apply(zp, dptr, i["op"], i["x"])
        if i["txn"] != exp:
            txn_bad += 1
            chk(False, "PC %04X $%02X: transactions %s, reference %s"
                % (i["pc"], i["op"], i["txn"], exp))

    # rebuild the whole zero page from the trace itself: every phi2 bus access
    # is either the coprocessor's (steal=1 -> the next T line) or the CPU's
    # (steal=0 -> the .io's ab/db/rw)
    replay = list(zp0)
    tt = 0
    txn_flat = [(i["op"], t) for i in instrs for t in i["txn"]]
    n_cpu_w = n_cp_w = 0
    cpu_written = set()
    for r in rows:
        if not r["mem"]:
            continue
        if r["steal"]:
            chk(tt < len(txn_flat), "more stolen bus cycles in the .io than T lines")
            if tt < len(txn_flat):
                (a, rw, d) = txn_flat[tt][1]
                tt += 1
                if rw == 0:
                    replay[a] = d
                    n_cp_w += 1
        else:
            if r["rw"] == 0:
                replay[r["ab"] & 0xFFFF] = r["db"]
                cpu_written.add(r["ab"] & 0xFFFF)
                n_cpu_w += 1
    chk(tt == len(txn_flat), "%d T lines but %d stolen bus cycles in the .io"
        % (len(txn_flat), tt))

    bad = [a for a in range(256) if ram.get(a, 0) != replay[a]]
    chk(not bad, "zero page after the run differs from the replay at %s"
        % " ".join("$%02X:%02X!=%02X" % (a, ram.get(a, 0), replay[a]) for a in bad))
    # the replay and the arithmetic reference may differ only where the CPU's own
    # stores landed (the CPU is not part of the coprocessor reference model)
    odd = [a for a in range(256) if replay[a] != zp[a] and a not in cpu_written]
    chk(not odd, "replay of the trace differs from the reference arithmetic at %s"
        % " ".join("$%02X" % a for a in odd))
    print("   %d transactions checked against the reference: %d mismatching instruction(s)"
          % (ntxn, txn_bad))
    print("   bytes the CPU wrote itself: %s"
          % (" ".join("$%02X" % a for a in sorted(cpu_written)) or "none"))
    print("   zero page rebuilt from the trace: %d coprocessor writes + %d CPU writes"
          % (n_cp_w, n_cpu_w))
    changed = [(a, ram.get(a, 0)) for a in range(256) if ram.get(a, 0) != zp0[a]]
    chk(zlines == changed, "Z lines %s, changed bytes %s" % (zlines, changed))
    print("   changed zero-page bytes (%d), Z lines %s: %s"
          % (len(changed), "match" if zlines == changed else "DIFFER",
             " ".join("$%02X=%02X" % c for c in changed)))

    print("=" * 100)
    print("3. PROGRAM CYCLES PER ESCAPE OPCODE, measured in <prefix>.io")
    print("   one bus cycle = 2 halves: phi1 (clk0 1->0, no access) and phi2")
    print("   (clk0 0->1, the half in which perfect6502 performs the access, mem=1).")
    print("   cpu_half  = halves with rdy high before the step (the CPU ran in them)")
    print("   stall_h   = halves with rdy low before the step (the CPU was frozen)")
    fetch = [r for r in rows if r["mem"] and r["sync"]]
    stalls = {}
    table = []
    for k, r in enumerate(fetch):
        op = r["db"]
        if op not in MNEM:
            continue
        nxt = fetch[k + 1]["half"] if k + 1 < len(fetch) else rows[-1]["half"] + 1
        win = [x for x in rows if r["half"] <= x["half"] < nxt]
        cpu = sum(1 for x in win if x["rdy_before"])
        stl = sum(1 for x in win if not x["rdy_before"])
        frozen = sorted(set((x["ab"], x["rw"]) for x in win if not x["rdy_before"]))
        if stl:
            chk(len(frozen) == 1, "PC %04X $%02X: the CPU's bus moved while rdy was low: %s"
                % (r["pc"], op, frozen))
            stalls[r["pc"]] = frozen
        chk(cpu + stl == nxt - r["half"], "half accounting does not add up at PC %04X" % r["pc"])
        table.append((op, r["pc"], cpu, stl, nxt - r["half"]))
    print()
    print("   %-9s %-6s %-9s %-9s %-9s %-7s" %
          ("opcode", "pc", "cpu_half", "stall_h", "total_h", "cycles"))
    tot_c = tot_s = 0
    for op, pc, cpu, stl, tot in table:
        tot_c += cpu
        tot_s += stl
        print("   $%02X %-4s %04X  %-9d %-9d %-9d %-7d"
              % (op, MNEM[op], pc, cpu, stl, tot, tot // 2))
    print("   %-12s %-9d %-9d %-9d" % ("total", tot_c, tot_s, tot_c + tot_s))

    print("=" * 100)
    print("4. THE FROZEN ADDRESS BUS DURING EVERY STALL")
    for pc in sorted(stalls):
        print("   PC %04X: the CPU presented exactly %s at every phi2 of the stall"
              % (pc, ["%04X rw=%d" % f for f in stalls[pc]]))
    chk(len(stalls) > 0, "no stall window found at all")

    print("=" * 100)
    print("5. ONE STALLED INSTRUCTION, HALF BY HALF (the ADDZ at $400C)")
    sel = [r for r in rows if 0x60 <= r["half"] <= 0x80 or False]
    pc = next((i["pc"] for i in instrs if i["op"] == 0x44), None)
    if pc is not None:
        r0 = next(r for r in rows if r["mem"] and r["sync"] and r["db"] == 0x44)
        win = [x for x in rows if r0["half"] - 2 <= x["half"] <= r0["half"] + 13]
        print("   half  clk0->  mem  ab    db  rw  sync  pc    ir  rdy_bef  zst  steal")
        for x in win:
            print("   %4d   %d->%d     %d  %04X  %02X   %d    %d  %04X  %02X     %d      %d     %d"
                  % (x["half"], x["clk_before"], x["clk_after"], x["mem"], x["ab"],
                     x["db"], x["rw"], x["sync"], x["pc"], x["ir"], x["rdy_before"],
                     x["zst"], x["steal"]))

    print("=" * 100)
    print("6. TRANSACTION LOG EXCERPTS")
    for want in (0x44, 0x82, 0x80):
        for i in instrs:
            if i["op"] == want:
                print("   I %04X %02X %02X        (%s)" % (i["pc"], i["op"], i["x"], MNEM[want]))
                for (a, rw, d) in i["txn"]:
                    print("   T %04X %d %02X           %s ZP[$%02X] = $%02X"
                          % (a, rw, d, "read " if rw else "write", a, d))
                break

    print("=" * 100)
    print("7. IS THE .nodes FILE REALLY THE TRACE OF THIS RUN?")
    print("   decode ab0..ab15 / db0..db7 / rw / rdy / sync straight out of the")
    print("   216-byte records (node i in bit i&7 of byte i>>3) and compare with")
    print("   the .io row by row.  Record 0 is after reset, then one per half cycle.")
    AB = [268, 451, 1340, 211, 435, 736, 887, 1493, 230, 148, 1443, 399, 1237, 349, 672, 195]
    DB = [1005, 82, 945, 650, 1393, 175, 1591, 1349]
    RW, RDY, SYNC = 1156, 89, 539
    rec = open(prefix + ".nodes", "rb").read()
    chk(len(rec) % 216 == 0, ".nodes size %d is not a multiple of 216" % len(rec))
    nrec = len(rec) // 216
    chk(nrec - 1 == len(rows), "%d records for %d half cycles" % (nrec, len(rows)))

    def bit(r, n):
        return (rec[r * 216 + (n >> 3)] >> (n & 7)) & 1
    bad = 0
    rdy_low = 0
    for r, row in enumerate(rows):
        k = r + 1
        a = sum(bit(k, AB[i]) << i for i in range(16))
        d = sum(bit(k, DB[i]) << i for i in range(8))
        if a != (row["ab"] & 0xFFFF) or d != row["db"] or bit(k, RW) != row["rw"] \
                or bit(k, RDY) != row["rdy"] or bit(k, SYNC) != row["sync"]:
            bad += 1
        rdy_low += (bit(k, RDY) == 0)
    chk(bad == 0, "%d of %d records disagree with the .io" % (bad, len(rows)))
    print("   %d records = reset record + %d half cycles, %d mismatching"
          % (nrec, len(rows), bad))
    print("   node 89 (rdy) low in %d of %d records: the .nodes bitmap itself carries"
          % (rdy_low, len(rows)))
    print("   the stall, not just the .io side file")
    chk(rdy_low > 0, "the .nodes trace never shows rdy low")

    print("=" * 100)
    if errors:
        print("ZPALU-C: FAIL  checks=%d errors=%d" % (checks, len(errors)))
        for e in errors[:25]:
            print("   ERROR: %s" % e)
        return 1
    print("ZPALU-C: PASS  checks=%d errors=0" % checks)
    return 0


if __name__ == "__main__":
    sys.exit(main())
