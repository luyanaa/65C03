# Gate 4 — CPU model vs netlist at the **architectural contract only**

Repo `/home/debian/6503`, branch `main`, nothing committed or pushed, `SPEC.md` / `README.md` /
`MEMORY.md` untouched. Every number below is copied from a log line (paths in §7).

---

## 1. What is measured

**Contract** (the only thing this gate judges), sampled **once per phi2 memory-access half
cycle**:

| class | signals | node ids (`work/gen/name_table.csv`) |
|---|---|---|
| address bus | `ab0..ab15` (16) | 268 451 1340 211 435 736 887 1493 230 148 1443 399 1237 349 672 195 |
| data bus | `db0..db7` (8) | 1005 82 945 650 1393 175 1591 1349 |
| control | `rw` (1) | 1156 |
| control | `sync` (1) | 539 |

**26 contract signals.** Internal nodes, mid-half charge states and the other 1699 nodes are
explicitly out of contract and are not compared by the pad instrument.

**Phase node — the model's own, named:** `phi2 = nd_dbg[421]`, node **421 = `clk2out`**
(phi2 output of the clock generator; complement `710 = cp1`, dumped as a sanity check).
421 is an *output* of the model (`gen/map_buf.csv`: `39,421,clk2out,out`) and is **not** one of
the 183 residue nodes, so the phase is computed by the model, not copied from the trace. It
matched the trace at **every** half cycle of every trace (`phase_err=0 phase_err_phi2=0` in all
three `pad:` log lines, §5/§7), so the phi2 gating is not guesswork.

**Protocol — deliberately not re-invented.** `work/gen_pad_cosim.py` is `gen_cosim_tb.py` with
(a) the compare list cut to the 26 contract signals and (b) a per-half-cycle phi2 sample. The
two teacher forcing crutches of the existing instrument are kept verbatim:

* `q_init` = the 410 latch bits of golden record 0, one `load` pulse;
* `resid_in` = the 183 residue nodes, read from the golden record of the half cycle being compared;
* the memory model sits on the db pads and is evaluated before the clock edge:
  `if (we) din = mem[ab]; else mem[ab] = dout;`
* one `clk0` toggle + one `clk` pulse per golden record: `clk0=~clk0; #1 clk=1; #1 clk=0; #1;`
* memory image generated exactly like `work/trace.c` loads it (zero-filled 64K, image at base,
  reset vector set to base if `base+len < $FFFC`).

Cross-check that the protocol is unchanged: the same generation path restricted to the full
compare list (`--full`, 1527 nodes = the list of `gen/tb_cosim.v`) reproduces the README number
**12694** on `out/m2.nodes` (§4), and the unmodified instrument `gen/tb_cosim.v` also prints
`cosim: half_cycles=80 errors=12694`.

---

## 2. Corpus — the three traces actually measured

| tag | golden netlist trace | program | window compared | opcodes in the window |
|---|---|---|---|---|
| `m2` | `out/m2.nodes` (81 records × 216 B) | AllSuiteA at `$4000` (the reference trace of `gen_cosim_tb.py`) | 80 half cycles (whole trace) | 3 distinct `IR` values (`A9 8D 00`) |
| `klaus` | `out/pad_klaus.nodes` (3001 records) | Klaus Dormann `6502_functional_test.bin`, run from `$0400` | first 600 half cycles (= 300 cycles) | 21 distinct `IR` values, 175 distinct PCs, `$0400..$FFFE` |
| `sweep256` | `out/pad_sweep256.nodes` (3401 records) | 230-opcode linear sweep image at `$0800` | first 600 half cycles (= 300 cycles) | 42 distinct `IR` values, 203 distinct PCs |

* `out/m2.nodes` is the existing trace; it was regenerated bit-for-bit to validate the driver
  (§7, `cmp … && echo`), it is not a new corpus member.
* Both new traces come from `work/trace.c` (`./trace_pad`, the driver that exists).
  **The 5th argument is a dump-record count, not a half-cycle count**, and record 0 is the
  post-reset state: `3000` half cycles need `3001`, `3400` need `3401`
  (`./trace_pad out/pad_klaus.bin 0 1500 out/pad_klaus 3001`).
* Klaus: the shipped `.bin` is assembled with `ROM_vectors=1`, i.e. its `$FFFC` vector points at
  `res_trap` = `jmp *` (`.lst` lines 14344-14351). Under a reset-based harness the test has to be
  started at `code_segment`/`start` = `$0400` (`.lst` lines 115, 739), so
  `work/gen_pad_corpus.py` writes `out/pad_klaus.bin` = the shipped image **with only the two
  reset-vector bytes changed** `$37A3 -> $0400`.
* Sweep: `out/pad_sweep256.bin` is one site per opcode, `[op][b1][b2]` followed by
  `jmp <next site>` placed at `site+LEN[op]` (`LEN` read from `gen/oplens.h`, the table `mkvec.c`
  uses); operands `$12/$34`, the 8 relative branches get offset 0 (still linear). 230 of the 256
  opcodes can appear in one free-running chain; the 14 control-transfer opcodes
  (`00 10 20 30 40 4C 50 60 6C 70 90 B0 D0 F0`) and the 12 JAM opcodes
  (`02 12 22 32 42 52 62 72 92 B2 D2 F2`) redirect PC or lock the CPU up and are excluded **by
  construction** — the full image covers 232 distinct `IR` values, the model never gets there
  because it derails at half 8.
* Window size: 600 halves per long trace (not 3000/3400) because the host ran at load average
  6.5-8.3 during the measurements; a run costs ~1-2 s per half cycle under that load. The window is a *prefix* of
  the trace, so nothing is cherry-picked; §5 shows the contract is already broken at half 2/8 and
  never recovers, so a longer window only re-weights the same percentages.

---

## 3. Result table — contract mismatches / contract samples

| trace | halves | phi2 halves | contract samples (26 × phi2 halves) | **contract mismatches** | **%** | phi2 halves fully clean | full-node mismatches (1527 nodes) | full-node % |
|---|---|---|---|---|---|---|---|---|
| `m2` (AllSuiteA) | 80 | 40 | 1040 | **650** | **62.50 %** | 3 / 40 | 12694 / 122160 | 10.39 % |
| `klaus` | 600 | 300 | 7800 | **5632** | **72.21 %** | 0 / 300 | 115239 / 916200 | 12.58 % |
| `sweep256` | 600 | 300 | 7800 | **5744** | **73.64 %** | 3 / 300 | 123150 / 916200 | 13.44 % |
| **total** | **1280** | **640** | **16640** | **12026** | **72.27 %** | **6 / 640** | 251083 / 1954560 | 12.85 % |

Same data as *fidelity*: **contract 27.73 % correct vs node 87.15 % correct.** The gap is the
whole point of this gate:

* the full-node number is dominated by the ~1500 clock/control nodes that stay right;
* **the 8 db pads are not in the 1527-node list at all** (they are model *inputs*:
  `gen/nl6502_seq.v` has `v[1005]=din[0] … v[1349]=din[7]`, and `gen/flat_residual.csv` marks them
  `owner=pad`), so the existing instrument can say nothing about the data bus;
* the 16 ab pads *are* in the list, and they are wrong almost always.

Non-phi2 samples for completeness (not contract): `m2` 1321/2080 = 63.51 %,
`klaus` 11533/15600 = 73.93 %, `sweep256` 11643/15600 = 74.63 %.

Per class, phi2-gated:

| trace | `ab0..15` | `db0..7` | `rw` | `sync` |
|---|---|---|---|---|
| `m2` | 431 / 640 = 67.34 % | 219 / 320 = 68.44 % | **0 / 40 = 0 %** | **0 / 40 = 0 %** |
| `klaus` | 3303 / 4800 = 68.81 % | 2324 / 2400 = 96.83 % | **0 / 300 = 0 %** | 5 / 300 = 1.67 % |
| `sweep256` | 3430 / 4800 = 71.46 % | 2300 / 2400 = 95.83 % | 13 / 300 = 4.33 % | 1 / 300 = 0.33 % |

`rw` and `sync` are essentially perfect at phi2 (13 + 6 mismatches in 1280 half cycles; every one
of them is after the address bus has already frozen); the contract fails on the two buses only.
The db mismatches are mostly *undefined*, not wrong-valued: 208 of 219 (`m2`), 2240 of 2324
(`klaus`), 2296 of 2300 (`sweep256`) carry an `x`. `db = din = mem[ab]`, so the model's data bus
goes `x` once a write with an `x` `dout` has touched that RAM cell — i.e. it is the known
data-bus/charge-latch inexactness (`README` §5.1) surfacing on the pad, not a pad equation.

---

## 4. The full-node cross-check, same traces, same window, same log

The `--full` build of the same testbench adds the exact 1527-node list of `gen/tb_cosim.v`
(verified: the node set of `gen/tb_padfull_cosim.v`'s full block equals the node set of
`gen/tb_cosim.v`, `diff` empty apart from the 8 db pads which belong to the contract block).

| trace | full-node mismatches / compares | % | full-node, phi2 samples only | % |
|---|---|---|---|---|
| `m2` | 12694 / 122160 | 10.39 % | 6113 / 61080 | 10.01 % |
| `klaus` | 115239 / 916200 | 12.58 % | 52494 / 458100 | 11.46 % |
| `sweep256` | 123150 / 916200 | 13.44 % | 57670 / 458100 | 12.59 % |

`m2` additionally reproduces the published number: `cosim: half_cycles=80 errors=12694`
(= `README` §1) and `padfull: nodes=1527 …`. Offline recomputation agrees with the testbench
counters on every trace (`cross-check: (True, True)`, §5 output).

---

## 5. The mismatching (half cycle, signal, model, trace) lists

Full lists are written by the analyzer, one row per (`half cycle`, `phi2`, `signal`, `model`,
`trace`):

* `work/out/pad_mismatch_m2.csv` — 1321 rows
* `work/out/pad_mismatch_klaus.csv` — 11533 rows
* `work/out/pad_mismatch_sweep256.csv` — 11643 rows

First rows and the per-phi2-half aggregation, verbatim from
`python3 analyze_pad_cosim.py <tag> --dir /tmp --details 12`:

`m2` — phi2 half cycles **fully clean: 2, 4, 6** only; from half 8 on every phi2 sample carries
at least one contract mismatch:

```
| half | phi2 | signal | model | trace |     phi2 half -> signals
|-----|------|--------|-------|-------|     --------------------------------------------
| 3   | 0    | sync   | 0     | 1     |      8 -> ab0 ab1 ab2 ab3 ab4 ab5 ab8
| 5   | 0    | sync   | 1     | 0     |     10 -> ab6 ab8
| 7   | 0    | ab0    | 1     | 0     |     12 -> ab0 ab6 ab8 ab9
| 7   | 0    | ab1    | 1     | 0     |     14 -> ab0 ab1
| 7   | 0    | ab2    | 1     | 0     |     16 -> ab1 db6
| 7   | 0    | ab3    | 1     | 0     |     18 -> ab0 ab1 ab2 ab3 ab4 ab5 ab6 ab7 ab8 ab9
| 7   | 0    | ab4    | 1     | 0     |            ab10 ab11 ab12 ab13 ab15 db0 db3 db5 db7
| 7   | 0    | ab5    | 1     | 0     |     20 -> ab1 ab2 ab3 ab4 ab5 ab6 ab7 ab8 ab9 ab10
| 7   | 0    | ab8    | 0     | 1     |            ab11 ab12 ab13 ab15
| 8   | 1    | ab0    | 1     | 0     |     22 -> ab0 ab2 ab3 ab4 ab5 ab6 ab7 ab8 ab9 ab10
| 8   | 1    | ab1    | 1     | 0     |            ab11 ab12 ab13 ab15 db0 db2 db3 db7
| 8   | 1    | ab2    | 1     | 0     |     24 -> ab2 ab3 ab4 ab5 ab6 ab7 ab8 ab9 ab10 ab11
                                             ab12 ab13 ab15 db4
```

Signals wrong at the *phi1* half 7 are `ab0 ab1 ab2 ab3 ab4 ab5 ab8` — the same 7 bits, one
half cycle before they are first seen at a phi2 sample.

`klaus`:

```
| half | phi2 | signal     | model | trace |   phi2 half -> signals
|-----|------|------------|-------|-------|   --------------------------------------------
| 1   | 0    | ab2        | 0     | 1     |    2 -> ab6 db2 db4 db6
| 1   | 0    | ab4        | 0     | 1     |    4 -> ab10 ab12 ab14 db2 db4 db6
| 1   | 0    | ab6        | 0     | 1     |    6 -> ab10 ab12 ab14 db2 db4 db6
| 1   | 0    | db0 … db7 *| 0     | 1     |    8 -> ab0 ab1 ab2 ab3 ab4 ab5 ab9 ab10 ab11
| 2   | 1    | ab6        | 0     | 1     |         ab12 ab13 ab14 ab15 db2 db4 db6
| 2   | 1    | db2        | 1     | 0     |   10 -> ab6 ab9 ab10 ab11 ab12 ab13 ab14 ab15
| 2   | 1    | db4        | 1     | 0     |         db3 db6 db7
| 2   | 1    | db6        | 1     | 0     |   12 -> ab0 ab6 ab9 ab10 ab11 ab12 ab13 ab14
                                             ab15 db3 db6 db7
```

(\* the eight `db0 … db7` rows of half 1 are collapsed into one line here; the CSV has them
individually. 300 of 300 phi2 half cycles carry at least one mismatch.)

`sweep256`: the first 16 rows are identical to `m2` (same reset sequence, the two images only
differ from `$0800`), i.e. first phi2 mismatch at **half 8** (`ab0 ab1 ab2 ab3 ab4 ab5 ab8`) and
db6 at half 16; from half 22 on `rw` joins (`22 -> … rw`, `24 -> … rw`, `26 -> … rw`, 13 `rw`
mismatches in total), first `sync` mismatch at half 228, and all 8 db bits are wrong from half 28.

Per-signal totals for the whole corpus are in `out/pad_mismatch_*.csv`; the analyzer prints the
per-signal `phi2_err/all_err` list (`m2`: `ab0 20/20 … ab14 5/6, db0 28/27 … db7 28/27,
sync 0/24`, no `rw` entry at all).

---

## 6. First mismatches: pad-level defect or model PC chain?

### 6.1 `m2` (and `sweep256`): **artefact of the address-latch / PC chain, not a pad defect**

* First phi2 mismatch: **half 8, signal `ab0`**, model `1`, trace `0`. (`ab0..ab5, ab8` are
  already wrong at half 7, which is a phi1 half — the capture itself fails there.)
* The model's whole AB at that half is **`00FF`**, which is *exactly the trace's AB at half 1*:
  the model is holding an old address, it has not computed a wrong new one.
* `--diag` dumps the 16 address-latch state bits (`ABL0..7` = 153 107 707 825 364 1513 1307 28,
  `ABH0..7` = 1062 907 768 92 668 1128 289 429). At half 8: **7 of the 16 latch bits differ**
  (`ABL0 ABL1 ABL2 ABL3 ABL4 ABL5 ABH0`, model `0000000011111111` vs trace
  `1111110001111111`), and those are **exactly** the 7 wrong ab pads — one-for-one. The pad
  network is a faithful function of the latches (pad `ab_i = ~latch_i`), so the pad is innocent:
  the address latch **failed to capture** the new address at half 7. First half with any
  address-latch difference: 7.
* So: node-fidelity defect of the bus/address-latch group (`README` §5.1 lists `adh/adl` there),
  i.e. the PC/address chain, not the pad driver. Control: `rw` is a pad-level buffer node too
  (`map_buf.csv: 92,1156,rw,out`) and it is **wrong 0 times in 80 halves on `m2` and 0 times in
  600 halves on `klaus`** (13 times in 600 on `sweep256`, first at half 22), so the pad-buffer
  path itself demonstrably works.

### 6.2 The AB freeze: **yes, it also happens at phi2-only samples**

| trace | AB = `FFFF` stuck from half | phi2 halves with AB=`FFFF` | phi1 halves with AB=`FFFF` | first phi2 half with AB mismatch |
|---|---|---|---|---|
| `m2` | 14 | **34 of 40** | 33 | 8 |
| `klaus` | 8 | 297 of 300 | 296 | 2 |
| `sweep256` | 14 | 294 of 300 | 293 | 8 |

The known `FFFF` freeze is therefore **not** an artefact of the free-running sample grid: at
phi2-only samples AB is `FFFF` for 34/40 (`m2`), 297/300 (`klaus`) and 294/300 (`sweep256`) of the
contract samples. It is the same failure, sampled at phi2.

### 6.3 `klaus`: the first one there **is** a pad-level defect

* First phi2 mismatch: **half 2, signal `ab6`**, model `0`, trace `1` (the second half cycle of
  the run). At that half **0 of the 16 internal `ABL/ABH` latch bits differ** — the bus is right —
  and the node that is wrong is **node 887 = `ab6` itself**, which the model implements as a
  state bit (`gen/nl6502_seq.v: v[887] = d_218`, `d_218 = en218 ? (~dn218 & up218) : v[887]`;
  `map_synth.csv: 218,887,ab6,out,phi2`). The pad's own dynamic latch did not take the value the
  (correct) bus presented. That is a pad-level capture defect: it comes one half cycle before the
  internal latch group itself starts to diverge (first `ABL/ABH` difference: half 3), i.e. it is a
  different failure from 6.1 — six half cycles before `m2`/`sweep256` show the same kind of fault.
* From half 3 on, `klaus` degenerates into the same `AB = FFFF` freeze as the other two traces
  (stuck from half 8).

---

## 7. Files, and the exact commands

New files (all additive; no existing file edited):

| path | what |
|---|---|
| `work/gen_pad_cosim.py` | generator: `gen/tb_pad_*.v` + memory image (contract-only by default; `--full` adds the 1527-node column, `--diag` adds the 16 address-latch bits) |
| `work/analyze_pad_cosim.py` | analyzer: re-derives every number offline, cross-checks the testbench counters, writes `out/pad_mismatch_<tag>.csv` |
| `work/gen_pad_corpus.py` | builds the two corpus images (`out/pad_klaus.bin`, `out/pad_sweep256.bin`) |
| `work/out/pad_contract_report.md` | this report |
| `work/out/pad_mismatch_{m2,klaus,sweep256}.csv` | full mismatch lists |
| `work/gen/tb_pad_{cosim,klaus,sweep256}.v`, `work/gen/tb_padfull_{cosim,klaus,sweep256}.v`, `work/gen/tb_paddiag_m2.v`, `work/gen/pad_mem*.hex` | generated artifacts |
| `work/out/pad_{klaus,sweep256}.{bin,nodes,arch,…}`, `work/trace_pad` | corpus + driver build |

```bash
cd ~/6503/work

# ---- 0. driver (validated: reproduces out/m2.nodes byte-for-byte)
cc -O3 -I../src/perfect6502 -o trace_pad trace.c netlist_sim_i.c ../src/perfect6502/perfect6502.o
./trace_pad ../src/FPGA-netlist-tools/6502-test-code/AllSuiteA.bin 0x4000 40 /tmp/m2check 81
cmp /tmp/m2check.nodes out/m2.nodes && echo "trace driver == out/m2.nodes"

# ---- 1. corpus images and traces   (5th arg = DUMP RECORD count, record 0 = post-reset)
python3 gen_pad_corpus.py
./trace_pad out/pad_klaus.bin    0      1500 out/pad_klaus     3001
./trace_pad out/pad_sweep256.bin 0x0800 1700 out/pad_sweep256  3401

# ---- 2. m2 (AllSuiteA, the reference trace): contract only, then node cross-check, then diag
python3 gen_pad_cosim.py                                              # gen/tb_pad_cosim.v
python3 gen_pad_cosim.py --full --tb gen/tb_padfull_cosim.v           # + 1527-node column
python3 gen_pad_cosim.py --diag --tb gen/tb_paddiag_m2.v              # + 16 ABL/ABH bits
for t in pad padfull paddiag; do iverilog -g2012 -o /tmp/$t.vvp -s tb gen/tb_${t}_cosim.v \
    gen/nl6502_seq.v; done
vvp /tmp/pad.vvp     +dump=out/m2.nodes +rtl=/tmp/pad_m2.txt        | tee /tmp/pad_m2.log
vvp /tmp/padfull.vvp +dump=out/m2.nodes +rtl=/tmp/padfull_m2.txt    | tee /tmp/padfull_m2.log
vvp /tmp/paddiag.vvp +dump=out/m2.nodes +ldump=/tmp/paddiag_m2.txt  | tee /tmp/paddiag_m2.log

# ---- 3. klaus  (base 0, reset vector patched to $0400)
python3 gen_pad_cosim.py       --tb gen/tb_pad_klaus.v      --mem gen/pad_mem_klaus.hex \
        --image out/pad_klaus.bin --base 0
python3 gen_pad_cosim.py --full --diag --tb gen/tb_padfull_klaus.v --mem gen/pad_mem_klaus.hex \
        --image out/pad_klaus.bin --base 0
iverilog -g2012 -o /tmp/pad_klaus.vvp      -s tb gen/tb_pad_klaus.v      gen/nl6502_seq.v
iverilog -g2012 -o /tmp/padfull_klaus.vvp  -s tb gen/tb_padfull_klaus.v  gen/nl6502_seq.v
vvp /tmp/pad_klaus.vvp     +dump=out/pad_klaus.nodes +max=600 +rtl=/tmp/pad_klaus.txt \
    | tee /tmp/pad_klaus.log
vvp /tmp/padfull_klaus.vvp +dump=out/pad_klaus.nodes +max=600 +rtl=/tmp/padfull_klaus.txt \
    +ldump=/tmp/paddiag_klaus.txt | tee /tmp/padfull_klaus.log

# ---- 4. sweep256  (base $0800)
python3 gen_pad_cosim.py       --tb gen/tb_pad_sweep256.v      --mem gen/pad_mem_sweep256.hex \
        --image out/pad_sweep256.bin --base 0x800
python3 gen_pad_cosim.py --full --diag --tb gen/tb_padfull_sweep256.v \
        --mem gen/pad_mem_sweep256.hex --image out/pad_sweep256.bin --base 0x800
iverilog -g2012 -o /tmp/pad_sweep256.vvp     -s tb gen/tb_pad_sweep256.v     gen/nl6502_seq.v
iverilog -g2012 -o /tmp/padfull_sweep256.vvp -s tb gen/tb_padfull_sweep256.v gen/nl6502_seq.v
vvp /tmp/pad_sweep256.vvp     +dump=out/pad_sweep256.nodes +max=600 +rtl=/tmp/pad_sweep256.txt \
    | tee /tmp/pad_sweep256.log
vvp /tmp/padfull_sweep256.vvp +dump=out/pad_sweep256.nodes +max=600 \
    +rtl=/tmp/padfull_sweep256.txt +ldump=/tmp/paddiag_sweep256.txt \
    | tee /tmp/padfull_sweep256.log

# ---- 5. analysis (all tables/percentages in this report come from here)
python3 analyze_pad_cosim.py m2 --dir /tmp --details 12
python3 analyze_pad_cosim.py klaus --dir /tmp --details 12
python3 analyze_pad_cosim.py sweep256 --dir /tmp --details 12
python3 analyze_pad_cosim.py m2 klaus sweep256 --dir /tmp --md
```

No yosys / docker step was needed for this gate: it measures simulation-time fidelity, not area.
Nothing was committed or pushed. The only tracked-file dirt reported by `git status` is the
pre-existing `src/perfect6502` submodule (its `perfect6502.c/.h` carry a Dec-17 edit that was
already there; its HEAD `09fc542` is unchanged). Everything this gate produced is untracked new
files under `work/`.

Log lines the numbers were read from:

```
pad:     half_cycles=… phi2_halves=… contract_signals=26 contract_samples=…
         contract_mismatch_phi2=… contract_mismatch_all=… clean_phi2_halves=…
         phase_err=… phase_err_phi2=…
padfull: nodes=1527 half_cycles=… full_mismatch_all=… full_mismatch_phi2=…
cosim:   half_cycles=80 errors=12694                 # = README §1, protocol cross-check
```

---

## 8. Verdict

**At the architectural contract the model is not usable: over 1280 half cycles / 640 phi2
memory-access samples of three netlist traces it reproduces the 26 contract signals on only
27.73 % of them (12026 / 16640 mismatches, 6 of 640 phi2 half cycles clean), while the same runs
score 87.15 % on the 1527 compared nodes — and its first contract failure (`m2` half 8, `ab0`) is
the address latch holding the old address, i.e. the model's PC/address chain, not the pad driver,
while `rw`/`sync` stay exact (0/40 and 0/40 at phi2 on `m2`) and the AB freeze at `FFFF` is just
as true at phi2-only samples (34/40, 297/300, 294/300) as in free running.**

---

## 9. Caveats, stated up front

1. The 183 residue nodes and the 410-bit `q_init` are still teacher-forced from the trace — the
   same crutch as `gen_cosim_tb.py`. This measures the model's *free-running* contract behaviour
   from a correct start state, not a self-starting chip.
2. `db0..7` are model **inputs** (`v[db_i] = din[i]`), driven by the harness memory model, so a
   db mismatch means "the memory model does not see the same bus as the netlist", which is
   mostly the model's internal data bus being `x` (208/219, 2240/2324, 2296/2300 of the db
   mismatches carry an `x`). Their *value* fidelity is not separately measurable without
   modelling the pad's output driver.
3. The 8 db pads are outside the 1527-node full-node list, so "node fidelity 87 %" never
   included the data bus at all — that is exactly the blind spot this gate closes.
4. The long traces are compared over their first 600 half cycles (host load 6.5-8.3, ~1-2 s per
   half cycle); the prefix is not selected, the contract is already broken at half 2/8, and the
   first ~45 of the 230 sweep opcodes fall inside the compared window.
5. The Klaus and sweep images are corpus *constructions* documented in `gen_pad_corpus.py`
   (reset vector to `$0400`; 230 of 256 opcodes linearised, the rest excluded by construction).
