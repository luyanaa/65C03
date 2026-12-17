# Is the 27.73% contract fidelity a one-half-cycle sampling artefact?

**No.** No offset in `N = -2..+2` explains the number: the best row is `N = 0` (or `N = -1`
tied to within 8 samples of 16640, because the golden address bus does not move across the
phi1→phi2 boundary at all, so a half-cycle shift cannot touch the class that owns 60% of the
misses), the model's own phase node 421 is *in phase* with the trace in 1280/1280 halves at
`N = 0` and *antiphase* in 0/1280 at `N = ±1`, and the 1527-node comparison is twice as good at
`N = 0` as at either neighbour. What is left is not a convention: the address-latch chain stops
following the trace at half 7 (`m2`, `sweep256`) / half 3 (`klaus`), collapses to all-zero, and
the AB pads read `0xFFFF` on 34/40, 297/300 and 294/300 phi2 halves — a genuine defect, 7164 of
the 12026 misses. The other 4843 misses are the instrument, not the CPU: the db pad nodes are
wired to `din` and the model's `dout`/`oe` exports are `x`, so the data bus was never measured.
`rw`/`sync`, the two phase-coded single bits, are 98.5% correct.

Scope: repo `/home/debian/6503`, branch `main`, model `gen/nl6502_seq.v` and the three golden
traces untouched. Nothing committed, nothing pushed; `SPEC.md`, `README.md`, `MEMORY.md` not
edited. Every number below comes from the logs named in §4.

---

## 0. The instrument change (what "align" means here)

`work/gen_pad_cosim.py` gained `--align N` (compiled default, overridable per run with
`+align=<N>`); `work/analyze_pad_cosim.py` gained `--align N` (detailed report) and
`--aligns L` (the table). The generated testbench pre-reads the golden dump into a
`reg [7:0]` memory, so the sample of half `h` is compared against **record `h+N`** instead of
record `h`.

Only the *compare* moves. The stimulus is untouched: `clk0` toggles, the `clk` pulse, the
held pads, the memory model on the db pads, `resid_in` from record `h`, and the `q_init`
bring-up are all the same. That is deliberate — it is the same simulation reinterpreted, so a
"the residues are one phase ahead" argument cannot be confused with the measurement. (A
protocol that also shifted the *inputs* would just be the same run started one record later,
i.e. `N = 0` again by construction.)

Because the per-half-cycle dump already holds the model's own 26 bits, the N table needs **no
new simulation at all**: `--aligns` re-reads the existing `/tmp/pad_<tag>.txt`
(`m2` 80 halves, `klaus` 600, `sweep256` 600).  The `+align` path exists so that the
1527-node column and the testbench's own counters can be shifted too, and so the offline shift
can be cross-checked against the in-simulation one (§1.3).

At `--align 0` the new testbench is the old one: the emitted Verilog differs only by the added
lines, and `vvp /tmp/pad_a0.vvp +dump=out/m2.nodes` prints the committed
`contract_mismatch_phi2=650 contract_mismatch_all=1321 clean_phi2_halves=3 phase_err=0`
(`/tmp/pad_m2_a0.log`), while `--full` prints the committed `full_mismatch_all=12694`
(`/tmp/padfull_m2_a0.log`).

---

## 1. The N table

### 1.1 Contract (26 signals, phi2 halves, mismatches / samples)

```
python3 analyze_pad_cosim.py m2 klaus sweep256 --dir /tmp --aligns -2,-1,0,1,2
```

| N | `m2` | `klaus` | `sweep256` | total |
|---|---|---|---|---|
| -2 | 678 / 1040 = 65.19% | 5888 / 7800 = 75.49% | 5925 / 7800 = 75.96% | 12491 / 16640 = 75.07% |
| -1 | 650 / 1040 = 62.50% | **5624 / 7800 = 72.10%** | **5744 / 7800 = 73.64%** | 12018 / 16640 = 72.22% |
| **0** | **650 / 1040 = 62.50%** | 5632 / 7800 = 72.21% | **5744 / 7800 = 73.64%** | **12026 / 16640 = 72.27%** |
| +1 | 683 / 1014 = 67.36% | 5918 / 7800 = 75.87% | 5946 / 7800 = 76.23% | 12547 / 16614 = 75.52% |
| +2 | 686 / 1014 = 67.65% | 5917 / 7800 = 75.86% | 5946 / 7800 = 76.23% | 12549 / 16614 = 75.53% |

The `N = 0` column is exactly the committed gate (12026 / 16640 = 72.27% wrong = 27.73%
correct). `N = +1/+2` sample counts are smaller (1014 rather than 1040) because the last
record has no successor.

**Read this table as "flat", not as "minimum at 0":**

* `m2` and `sweep256` are *identical* at `N = -1` and `N = 0` (650 = 650, 5744 = 5744);
* `klaus` differs by 8 samples (5624 vs 5632 = 0.10 percentage point of 7800);
* `N = ±1` on the other side (`+1`) is clearly worse, `N = ±2` worse still.

A half-cycle registration artefact would show a large drop at one particular `N`. Nothing in
`-2..+2` moves the number by more than 0.1 pp downward, and the direction that must win if the
model were late (`-1`) buys 8 samples in one trace out of three.

### 1.2 Per class at each N (phi2 samples)

| N | trace | ab (/640, /4800) | db (of which model `x`) | rw | sync |
|---|---|---|---|---|---|
| -2 | `m2` | 425 / 640 | 219 / 320 (208) | 10 / 40 | 24 / 40 |
| -1 | `m2` | 431 / 640 | 219 / 320 (208) | 0 / 40 | 0 / 40 |
| **0** | `m2` | 431 / 640 | 219 / 320 (208) | **0 / 40** | **0 / 40** |
| +1 | `m2` | 437 / 624 | 212 / 312 (200) | 10 / 39 | 24 / 39 |
| +2 | `m2` | 437 / 624 | 215 / 312 (200) | 10 / 39 | 24 / 39 |
| -2 | `klaus` | 3292 / 4800 | 2316 / 2400 (2240) | 6 / 300 | 274 / 300 |
| -1 | `klaus` | 3303 / 4800 | 2316 / 2400 (2240) | 0 / 300 | 5 / 300 |
| **0** | `klaus` | 3303 / 4800 | 2324 / 2400 (2240) | **0 / 300** | **5 / 300** |
| +1 | `klaus` | 3314 / 4800 | 2323 / 2400 (2240) | 6 / 300 | 275 / 300 |
| +2 | `klaus` | 3314 / 4800 | 2322 / 2400 (2240) | 6 / 300 | 275 / 300 |
| -2 | `sweep256` | 3425 / 4800 | 2300 / 2400 (2296) | 39 / 300 | 161 / 300 |
| -1 | `sweep256` | 3430 / 4800 | 2300 / 2400 (2296) | 13 / 300 | 1 / 300 |
| **0** | `sweep256` | 3430 / 4800 | 2300 / 2400 (2296) | **13 / 300** | **1 / 300** |
| +1 | `sweep256` | 3447 / 4800 | 2300 / 2400 (2296) | 39 / 300 | 160 / 300 |
| +2 | `sweep256` | 3447 / 4800 | 2300 / 2400 (2296) | 39 / 300 | 160 / 300 |

Two facts matter more than the totals:

* **`ab` is invariant under `N = -1`** (431 = 431, 3303 = 3303, 3430 = 3430). Not "nearly" —
  identical, digit for digit, in all three traces. It is not a bug in the instrument: the golden address bus is *identical at record `h` and record `h-1` on
  40/40, 300/300 and 300/300 phi2 halves*, because the 6502 changes the address at the
  phi2→phi1 boundary, not at phi1→phi2. A half-cycle shift of a phi2 sample therefore lands on
  the same address, and the one class that owns 60% of all misses cannot be moved by it.
  `N = ±2` (a full cycle) does move `ab` (425, 3292, 3425), so the scan is live.
* **`db` is invariant too** for `m2` (219 = 219) and `sweep256` (2300 = 2300) and moves by 8
  samples in `klaus`, because 98% of db misses are the model's `x` and an `x` is wrong in every
  alignment.

### 1.3 Controls (what actually pins the convention)

| control | `N = -2` | `N = -1` | `N = 0` | `N = +1` | `N = +2` |
|---|---|---|---|---|---|
| phase node 421, model vs trace, halves in phase | 1277/1277 | **0/1280** | **1280/1280** | **0/1280** | 1278/1278 |
| 1527-node mismatches, `m2` (all halves) | 23523 / 122160 = 19.26% | 21470 / 122160 = 17.58% | **12694 / 122160 = 10.39%** | 22471 / 122160 = 18.39% | 24322 / 120633 = 20.16% |
| 1527-node mismatches, `klaus` | – | 178013 / 916200 = 19.43% | **115239 / 916200 = 12.58%** | – | – |
| 1527-node mismatches, `sweep256` | – | 185132 / 916200 = 20.21% | **123150 / 916200 = 13.44%** | – | – |

The in-simulation shift and the offline re-read agree row for row: `+align` reproduces the
offline column exactly (`m2`: 678 / 650 / 650 / 683 / 686 contract misses for
`N = -2 / -1 / 0 / +1 / +2`, `/tmp/padfull_m2_a*.log`), so the table above is not an artefact of
re-reading a dump.

The phase row is the sharpest statement in this report: node 421 (`clk2out`) is computed by the
model, is not a residue node, and matches the trace in **every** half at `N = 0` while being
exactly antiphase at `N = ±1` and back in phase at `N = ±2`. A model that was registered one
half cycle late would show the opposite pattern. The aligned `--full` runs say it in their own
counters: `phase_err=600 phase_err_phi2=300` of 600 halves at `N = -1`
(`/tmp/padfull_klaus_a-1.log`, `/tmp/padfull_sweep256_a-1.log`) against `phase_err=0` at
`N = 0`. The same for the whole 1527-node vector: the model reproduces 87.15% of it at `N = 0`
and only 80.6% (`klaus`), 79.8% (`sweep256`) and 81.6-82.4% (`m2`) at `N = ±1`. (The `N = -1` rows
are new `--full` runs at `+max=600`, the committed `N = 0` rows are
`/tmp/padfull_{m2,klaus,sweep256}.log`, reproduced for `m2` by the aligned testbench.)

---

## 2. Residual mismatches at `N = 0` (the best row), class by class

`python3 analyze_pad_cosim.py m2 klaus sweep256 --dir /tmp`

| trace | contract | ab | db | db `x` | db definite-wrong | rw | sync | clean phi2 halves |
|---|---|---|---|---|---|---|---|---|
| `m2` | 650 / 1040 = 62.50% | 431 / 640 | 219 / 320 | 208 | 11 | 0 / 40 | 0 / 40 | 3 / 40 |
| `klaus` | 5632 / 7800 = 72.21% | 3303 / 4800 | 2324 / 2400 | 2240 | 84 | 0 / 300 | 5 / 300 | 0 / 300 |
| `sweep256` | 5744 / 7800 = 73.64% | 3430 / 4800 | 2300 / 2400 | 2296 | 4 | 13 / 300 | 1 / 300 | 3 / 300 |
| **total** | **12026 / 16640 = 72.27%** | **7164 / 10240 = 69.96%** | **4843 / 5120 = 94.59%** | **4744 (98.0% of db)** | **99** | **13 / 640 = 2.03%** | **6 / 640 = 0.94%** | 6 / 640 |

### 2.1 `ab` (16 signals, nodes 268 451 1340 211 435 736 887 1493 230 148 1443 399 1237 349 672 195) — a real defect, not `x`

The pads are pushed high, not left undriven:

* model `ab == 0xFFFF` on **34/40, 297/300, 294/300** phi2 halves; the trace is `0xFFFF` on
  **0** phi2 halves in any of the three traces;
* the bus is only ever right while the reset address sits on it: model `ab` = trace `ab` on
  halves 1-6 (`m2`, `sweep256`, all of them `00FF`) and on **no** half at all in `klaus`, whose
  very first sample is already 5 bits off (`FFAA` vs `FFFE`);
* first contract miss: `m2` half 8 `ab0` (node 268) model `00FF` vs trace `01C0`; `sweep256`
  half 8 the same; `klaus` half 2 `ab6` (node 887) model `FFBE` vs trace `FFFE` — a single pad
  bit, with the latch stage still exact;
* the 16-bit address-latch probe (`--diag`, nodes `ABL0..7`/`ABH0..7` =
  153 107 707 825 364 1513 1307 28 / 1062 907 768 92 668 1128 289 429) agrees with the trace in
  **every** half up to the divergence point and then never recovers: first differing half 7
  (`m2`), 3 (`klaus`), 7 (`sweep256`); 74/80, 598/600, 594/600 halves differ; the vector
  collapses to all-zero at half 12 (`m2`), 8 (`klaus`), 14 (`sweep256`) and stays there. The
  pads are downstream of those bits — node 268 (`ab0`) is pulled low from `v[855]` (one of the
  latch bits) plus a block of charge terms, against a pull-up, `gen/nl6502_seq.v:1768` — so a
  chain held at zero reads as an all-ones bus;
* the model's phi2 `ab` equals the *trace's* `ab` one record earlier in only **3/40** (`m2`),
  **0/300** (`klaus`), **3/300** (`sweep256`) halves, and two records earlier in 4/40, 1/300,
  4/300.

That last row is the measured refutation of the `AB_rtl(h) == AB_trace(h-1)` premise: it does
not reproduce on these traces (that claim appears in `MEMORY.md`/`SPEC.md` without a command
behind it). The model is not holding the previous address either — `m2` half 8 holds the
address of *halves 1-6* (`00FF`), seven halves stale, and from half 14 it holds nothing at all.
Note also that node **399** is the id of `ab11`; a "399/399" figure invites exactly that
mix-up.

### 2.2 `db` (8 signals, nodes 1005 82 945 650 1393 175 1591 1349) — not a CPU measurement at all

Of the 4843 db misses, 4744 (98%) are the model's bit being `x` and 99 are a definite `0/1`
that disagrees. Split by the trace's own `rw` at the compared record:

| | `m2` | `klaus` | `sweep256` | total |
|---|---|---|---|---|
| `x` on a **read** half (trace rw=1) | 176 | 2224 | 2064 | 4464 |
| `x` on a **write** half (trace rw=0) | 32 | 16 | 232 | 280 |
| definite-wrong on a read half | 11 | 79 | 4 | 94 |
| definite-wrong on a write half | 0 | 5 | 0 | 5 |

**This class cannot support a conclusion about the CPU, in either direction, and the reason is
two defects in the instrument, both measured — not "the model is x-optimistic":**

1. **The 8 db pad nodes are wired to `din`, i.e. to the harness's drive.** `gen/nl6502_seq.v`
   assigns `v[1005] = din[0]`, `v[82] = din[1]`, `v[650] = din[3]`, `v[1393] = din[4]`,
   `v[175] = din[5]`, `v[1591] = din[6]`, `v[1349] = din[7]`, `v[945] = din[2]` and nothing
   else. So at the pins the model *echoes the tester*, and the CPU's own data output is absent
   from the compared set. (`gen/flat_residual.csv` classes these eight as `pad`, not `lat`.)
2. **The CPU's `dout`/`oe` ports are `x`,** so the harness's memory model writes `x` into the
   address the model is pointing at and every later `din` — and therefore every db pad — is
   `x`. `gen/nl6502_seq.v:378` declares `reg [7:0] dout_r, oe_r;` but the only assignments are
   `dout_r[82]`, `dout_r[175]`, `dout_r[650]`, `dout_r[945]`, `dout_r[1005]`, `dout_r[1349]`,
   `dout_r[1393]`, `dout_r[1591]` (and the same for `oe_r`) — *node indices* written into an
   8-bit vector, i.e. out of range and dropped, so `dout = dout_r` is never assigned. Measured
   directly, not read off the source: `/tmp/tb_dout.v` instantiates the core and prints
   `dout=xxxxxxxx oe=xxxxxxxx we=1` on the first three halves.

The value pattern follows from those two facts and nothing else, and it closes exactly:

* while nothing has been written at the model's stuck address, `din = mem[0xFFFF] = 0`, so the
  pads read `00` and disagree with the trace's real data — `m2` phi2 halves 2-28, all `00`;
* the first write half in `m2` is **h = 28** (`rw = 0`): the harness executes
  `mem[0xFFFF] = dout` with `dout = x`;
* from the next phi2 half (**h = 30**) every db bit is `x` for the rest of the run — `m2` shows
  exactly that (halves 2-28 `00000000`, 30-80 `xxxxxxxx`).

So the 4843 db misses are the instrument's own data bus: the module does not drive the pins,
and the testbench's memory is poisoned at `0xFFFF` because the exported `dout` is `x`. The
"db x-optimism" seen earlier (208/219 in `m2`) is real but is a symptom of the harness write
of `x`, not of a CPU that declines to drive. **The contract gate as built has no data-bus
measurement in it.**

### 2.3 `rw` (node 1156) and `sync` (node 539), separately

* `rw`: **exact** on `m2` (0/40) and `klaus` (0/300); `sweep256` has 13/300 = 3 definite
  (model 0, trace 1, halves 22/24/26) + 10 `x` (halves 48/50/118/130/248/250/450/452/474/476).
  `rw` is identical at `N = -1` and `N = 0` for all three traces, because `rw` does not change
  across the phi1→phi2 boundary either — so `rw` cannot discriminate `N` and must not be
  quoted as if it did.
* `sync`: exact on the phi2 sample for `m2` (0/40), 5/300 for `klaus` (halves 58, 84, 94, 120,
  244: model 0, trace 1) and 1/300 for `sweep256` (half 228, model `x`). **But `sync` is the
  one contract signal that really is one half cycle late as a waveform**: over *all* halves the
  mismatch count is 24/80, 279/600, 161/600 at `N = 0` and 0/80, 10/600, 2/600 at `N = -1`.
  The shape is visible in `m2`: the trace's sync pulse covers halves 3-4, 17-18, 21-22, 29-30,
  33-34 (phi1 then phi2); the model's covers 4-5, 18-19, 22-23, 30-31, 34-35. It is the same
  two-half pulse, shifted one half. It costs nothing at the contract gate because a phi2
  sample sees sync high under either convention — which is exactly why "they were exact on
  m2" holds for `rw` *and* `sync` while `sync` is nevertheless skewed.

### 2.4 The scope ladder (how much of 72.27% is a fair miss)

| reading | wrong / samples | % wrong |
|---|---|---|
| as instrumented (26 signals, phi2) | 12026 / 16640 | 72.27% |
| model `x` counted as "not compared" | 7282 / 11896 | 61.22% |
| `ab` alone (real defect) | 7164 / 10240 | 69.96% |
| `db` definite only (x excluded; still a `din` echo) | 99 / 376 | 26.33% |
| `rw` + `sync` only | 19 / 1280 | 1.48% |

Drop every `x` and two thirds of the misses remain, all of them address pads. `rw`/`sync` —
the two signals where a sampling convention would show up first, because they are single bits
with a phase-coded meaning — are 98.5% correct at `N = 0`. And the split by class is the split
by cause: 7164 address-pad misses are a real model defect, 4843 data-bus misses are the
instrument (§2.2).

---

## 3. Verdict

**The 27.73% is not a sampling-convention artefact: `N = 0` is the right convention, pinned by
three independent controls (model `clk2out` in phase in 1280/1280 halves at `N = 0` and
antiphase in 0/1280 at `N = ±1`; the 1527-node vector twice as good at `N = 0`; `ab` counts
provably immovable by a half-cycle shift), and the misses decompose by cause into one real
model defect — an address-latch chain that dies at half 7 (`m2`, `sweep256`) / half 3
(`klaus`), leaving `ab` at `0xFFFF` on 34/40, 297/300 and 294/300 phi2 halves, 7164 of the 12026
misses — and one instrument defect: the db pad nodes are wired to `din` and the model's
`dout`/`oe` exports are `x`, so the data bus was never measured (4843 misses, no conclusion
about the CPU).** The only genuine half-cycle skew in the contract set is `sync`'s trailing
half; it changes no phi2 sample.

### What would have to change in the RTL (named, not changed)

* **Not a capture slot.** The one slot defect on record — `q60` = node **230** = `ab8`, index
  60 of `gen/latch_slot.csv`, committed in **slot 0** together with its two drivers instead of
  slot 3 — is already measured in `MEMORY.md` to fix that single node and to leave the bus
  where it is, and this run agrees: the failure is not one bit capturing an old value, it is
  all 16 `ABL`/`ABH` bits (153 107 707 825 364 1513 1307 28 / 1062 907 768 92 668 1128 289
  429) freezing and then collapsing to zero. A slot move cannot put charge back into a
  dynamic node. What the pads need is the L1 precharge/evaluate pair for the address-latch
  chain (`L1_BUS`, the `cclk`→VCC precharge modelled as two settles per half), not a new
  capture slot.
* **`sync` (node 539) is the signal that would need a capture slot**, one half earlier, if its
  two-half pulse is to line up with the trace. Not applied, and it would not move the contract
  score (0/40, 5/300, 1/300 at the phi2 gate).
* **`db` is not a capture problem and not yet a CPU question.** The eight pad nodes
  (1005 82 945 650 1393 175 1591 1349) are assigned `din[i]` — they echo the tester — and the
  CPU's `dout`/`oe` never reach a pin because `gen/nl6502_seq.v` writes `dout_r[node]`/
  `oe_r[node]` into an 8-bit reg. Both are generator bugs on the pad export in `gen_seq.py`;
  what the pads need is the wired-OR (CPU drives when `oe`, otherwise the external device). Fix
  those two first, then the db class becomes a measurement instead of a tautology. Not applied.

---

## 4. Reproduction

```bash
cd /home/debian/6503/work

# the three committed runs, unchanged numbers, with the alignment instrument
python3 gen_pad_cosim.py --tb gen/tb_pad_cosim.v --mem gen/pad_mem.hex
iverilog -g2012 -o /tmp/pad_a0.vvp -s tb gen/tb_pad_cosim.v gen/nl6502_seq.v
vvp /tmp/pad_a0.vvp +dump=out/m2.nodes +rtl=/tmp/pad_m2_a0.txt > /tmp/pad_m2_a0.log
#   pad: ... contract_mismatch_phi2=650 contract_mismatch_all=1321 clean_phi2_halves=3
for a in -2 -1 1 2; do vvp /tmp/pad_a0.vvp +dump=out/m2.nodes +align=$a \
    +rtl=/tmp/pad_m2_a$a.txt > /tmp/pad_m2_a$a.log; done     # 678, 650, 683, 686

python3 gen_pad_cosim.py --image out/pad_klaus.bin --base 0 \
    --tb gen/tb_pad_klaus.v --mem gen/pad_mem_klaus.hex
python3 gen_pad_cosim.py --image out/pad_sweep256.bin --base 0x800 \
    --tb gen/tb_pad_sweep256.v --mem gen/pad_mem_sweep256.hex

# the table (no simulation: the dumps are re-read at each offset)
python3 analyze_pad_cosim.py m2 klaus sweep256 --dir /tmp --aligns -2,-1,0,1,2

# the 1527-node control at each offset (needs --full; each klaus/sweep256 run is minutes)
python3 gen_pad_cosim.py --full --tb gen/tb_padfull_cosim.v --mem gen/pad_mem.hex
iverilog -g2012 -o /tmp/padfull_a0.vvp -s tb gen/tb_padfull_cosim.v gen/nl6502_seq.v
for a in -2 -1 0 1 2; do vvp /tmp/padfull_a0.vvp +dump=out/m2.nodes +align=$a \
    > /tmp/padfull_m2_a$a.log; done      # 23523 21470 12694 22471 24322

# the same control on the two long traces, at the one offset that must win if the
# model were late.  +max=600 is what the committed runs used (the traces are 3001 and
# 3401 records long; without it the run is five times longer for no extra evidence).
iverilog -g2012 -o /tmp/padfull_klaus.vvp -s tb gen/tb_padfull_klaus.v gen/nl6502_seq.v
iverilog -g2012 -o /tmp/padfull_sweep.vvp -s tb gen/tb_padfull_sweep256.v gen/nl6502_seq.v
vvp /tmp/padfull_klaus.vvp +dump=out/pad_klaus.nodes +max=600 +align=-1 \
    > /tmp/padfull_klaus_a-1.log       # full_mismatch_all=178013 (align 0: 115239)
vvp /tmp/padfull_sweep.vvp +dump=out/pad_sweep256.nodes +max=600 +align=-1 \
    > /tmp/padfull_sweep256_a-1.log    # full_mismatch_all=185132 (align 0: 123150)

# the full detail used in section 2
python3 analyze_pad_cosim.py m2 klaus sweep256 --dir /tmp
```

Logs: `/tmp/pad_m2_a*.log`, `/tmp/padfull_m2_a*.log`, `/tmp/padfull_klaus_a-1.log`,
`/tmp/padfull_sweep256_a-1.log`, `/tmp/padfull_klaus.log`, `/tmp/padfull_sweep256.log`,
dumps `/tmp/pad_<tag>.txt` (model bits per half) and `/tmp/paddiag_<tag>.txt` (16 address-latch
bits per half, `gen_pad_cosim.py --diag`), traces `out/m2.nodes`, `out/pad_klaus.nodes`,
`out/pad_sweep256.nodes`.
