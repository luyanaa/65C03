# GATE 1 (equivalence) + GATE 2 (X audit) — CPU core, MAC, ZP-ALU

Repo `/home/debian/6503`, branch `main`. Nothing committed or pushed; `SPEC.md`,
`README.md`, `MEMORY.md` untouched. yosys 0.68 in
`hpretl/iic-osic-tools:latest` (`--skip`), repo mounted at `/work`, `~/TR10` at
`/TR10`; `python3` and `iverilog` on the host. Every number below is copied from
the log named next to it.

```
yosys scripts   work/equiv_cpu.ys      block (a)   -> work/out/equiv_work/equiv_cpu.log
                work/equiv_mac.ys      block (b)   -> work/out/equiv_work/equiv_mac.log
                work/equiv_zpalu.ys    block (c)   -> work/out/equiv_work/equiv_zpalu.log
lib support     work/gen_cellmodels.py            -> work/out/equiv_work/tr10_cellmodels.v
X benches       work/gen_xaudit_tb.py  (CPU, same stimulus as work/gen/tb_cosim.v)
                work/gen/tb_xmac.v     (MAC)       work/gen/tb_xzpalu.v (ZP-ALU)
```

---

## 0. At a glance (one row per block)

| block | GATE 1 (vars / clauses) | cones proven / skipped | state bits | X-carrying state bits (4-state sim) | X on outputs (4-state sim) | verdict |
|---|---|---|---|---|---|---|
| (a) CPU core | **proven**, 444253 / 1158717, one sweep | 7/7 outputs — `ab` 16, `dout` 8, `oe` 8, `we`, `sync`, `q_dbg` 410, `nd_dbg` 1725 — plus the all-in-one `trigger`; **0 skipped, nothing too big** | 423 (410 loaded `q` + 13 `loop_q`) | **245 of 410** ever X; 146 at half 1, max 224 (half 14); 7 of the 13 dynamic nodes | `ab[15:8]`, `sync`, and the 8 data-bus pads, in 78–80 of the 80 half cycles; `ab[7:0]`, `dout`, `oe`, `we` never | proven; X *does* reach outputs |
| (b) MAC `array` | **proven**, 46136 / 122693 | 3/3 — `rdata` 8, `acc` 16, `busy`; 0 skipped | 37 | 0 (0 in every cycle) | none after reset; 16 netlist bits at power-up only | proven; X-free after reset |
| (b) MAC `serial` | **proven**, 38681 / 101626 | 3/3 — `rdata`, `acc`, `busy`; 0 skipped | 74 | 37 at power-up (`sr`/`mcand`/`mb0`/`cnt`/`run`), 0 after reset | `busy` (1 bit) at power-up only | proven; X-free after reset |
| (c) ZP-ALU | **proven**, 30680 / 80827 | 6/6 — `hold`, `bus_req`, `bus_ab` 16, `bus_we`, `bus_do` 8, `busy`; 0 skipped | 55 | 0 (0 in every cycle) | 10 bits, cycles 0–1 only (RTL `always @*`-at-t0 artefact, §4.2); netlist 0 from cycle 1 | proven; X-free after reset |

"Too big" never happened: every block closed in a single SAT sweep. The
per-output runs in §3 are the same miter restricted to one `cmp_*` signal, done
to fill the table, not to fit in memory.

---

## 1. How the proofs are built (and why in this shape)

**The gate netlist is the one the project's own flow writes.** Each `equiv_*.ys`
first runs the same commands as the corresponding `syn_*.ys`
(`read_verilog`, `hierarchy -top`, `synth -flatten`, `read_liberty -lib`,
`dfflibmap -liberty`, `abc -liberty`, `opt_clean -purge`) and writes the mapped
netlist (`cpu_gate.v`, `mac_array_gate.v`, `mac_serial_gate.v`,
`zpalu_gate.v`). "gold" is the same RTL passed through `prep -top … -flatten`
only, so it is still the RTL as written.

**Cell functions have to be rebuilt.** The PDK's own Verilog models
(`~/TR10/libs.ref/TR10_cmp_sc/verilog/TR10_cmp_sc.v`) are empty port stubs, so a
SAT solver cannot use them. `work/gen_cellmodels.py` parses the Liberty
`function` / `ff` attributes (the same data ABC maps against) and emits one
Verilog module per cell — e.g. `AOI21: Y = ~((A1&A2)|B)`, `MUX2: Y = (A&~S)|(B&S)`,
`DFF: always @(posedge CK) IQ <= D`. The library sanity test
`work/out/equiv_work/libtest.ys` maps one RTL expression per cell type
(AND2/3/4, AOI21/22, INV, MUX2, NAND2/3/4, NOR2/3/4, OAI21/22, OR2/3/4, XOR2,
XNOR2, DFF) through the same flow and proves the miter — it passes, so the
models and the harness are consistent before any block is touched.

**Every input is a free miter input.** `miter -equiv` turns each module input
into an `in_*` miter input and nothing in the `.ys` ties any of them:

```
block (a): in_clk in_rst in_load in_q_init[409:0] in_din[7:0] in_clk0 in_irq
           in_nmi in_res in_rdy in_so in_resid_in[182:0]      (610 input bits)
block (b): in_clk in_rst in_sel in_we in_addr[2:0] in_wdata[7:0]
block (c): in_clk in_rst in_ab[15:0] in_din[7:0] in_we in_sync in_bus_di[7:0]
```

`resid_in[182:0]` is free in every CPU query — no trace, no assumption about the
residue. After the `in_load` pinning the only constraint left in the SAT problem
is the empty set (`equiv_cpu.log:4603`: `Final constraint equation: { } = { }`).

**Compare strictness.** `miter` builds `$eqx` (x-tolerant) comparators;
every script runs `chtype -set $eq t:$eqx`, so an `x` on either side can never
make a cone pass vacuously. The CPU model also leaves two nodes undriven
(`nd[558]`, `nd[657]`, 4 `has no driver` warnings in `equiv_cpu.log:1103-1128`)
and the netlist writer emitted 29 `x` constants for the nets ABC merged away
(`cpu_gate.v:20875-20876`); `setundef -undriven -zero` + `setundef -zero` on
**both** sides forces all of those to 0 before the miter, so every compared bit
is a real 0/1 value. The step does not change the answer: the proof run with and
without it reports the same problem size (444253 / 1158717), which is what
`work/out/equiv_work/cpu_setundef.log` (the variant run made before the step was
folded into the script) shows.

**What the statements are.** A "same start state" miter is not decidable for
these designs as written, so each script pins the *base state* to the design's
own initialisation mechanism and proves steps 2..4:

* (a) `-set-at 1 in_load 1 -set-at 2 in_load 0 -set-init-zero`. The 410 `q`
  latches are loaded (`load ? q_init : d`) with `q_init` free, so the state at
  step 2 is arbitrary and identical on both sides. The 13 `loop_q` latches have
  no load and no reset at all (see §4.3) — `-set-init-zero` gives them the same
  zero start on both sides, which is the only way to write the theorem for this
  design — a free start fails *gold against itself*: 453362 vars / 1184295
  clauses, FAIL, in `work/out/equiv_work/cpu_freeinit_control.ys`
  (log `cpu_freeinit_control.log`).
* (b), (c) `-set-at 1 in_rst 1 -set-at 2 in_rst 0`. Every register is inside
  `if (rst)`, so the state at step 2 is the same known value on both sides
  whatever the power-up value was, and completeness of the reset is part of the
  proof.
* `-prove-skip 1` makes steps 2, 3, 4 the targets, so the miter checks both the
  **output function** and the **next-state function** (the state is visible as
  `q_dbg`/`acc`/… on the gold side and is compared by the same `cmp_*` signal).
* two controls per block, in the same log: **control A** = gold against gold
  (must pass; it is what fails when the formulation is wrong), **control B** =
  one cell of the netlist flipped (must fail; it is what passes when the miter
  is vacuous). Both behave as required in all three logs.

**Cone split was not needed.** All three blocks go through in a single SAT
sweep over every output at once; the per-output `sat` runs in §3 are sub-splits
of the *same* miter, done to fill the table, not because of size. Nothing was
skipped as too big.

---

## 2. Result table

| block | mapped netlist | TR10 cells (DFF) | miter cells | SAT vars / clauses | result |
|---|---|---|---|---|---|
| (a) CPU core | `work/out/equiv_work/cpu_gate.v` | 3300 (423) | 20913 | 444253 / 1158717 | **proven** |
| (b) MAC `IMPL="array"` | `…/mac_array_gate.v` | 802 (37) | 1649 | 46136 / 122693 | **proven** |
| (b) MAC `IMPL="serial"` | `…/mac_serial_gate.v` | 615 (74) | 1346 | 38681 / 101626 | **proven** |
| (c) ZP-ALU `RDY_MODE=0` | `…/zpalu_gate.v` | 431 (55) | 1078 | 30680 / 80827 | **proven** |

State bits compared: (a) 410 + 13 = 423, (b) 37 / 74, (c) 55. Output bits
compared: (a) 16 `ab` + 8 `dout` + 8 `oe` + `we` + `sync` + 410 `q_dbg` +
1725 `nd_dbg`, (b) 8 `rdata` + 16 `acc` + `busy`, (c) `hold`, `bus_req`,
16 `bus_ab`, `bus_we`, 8 `bus_do`, `busy`.

| control | (a) | (b) array | (b) serial | (c) |
|---|---|---|---|---|
| A gold vs gold → must pass | pass (606807 / 1587163) | pass (31742 / 89100) | pass (30250 / 82066) | pass (26318 / 71440) |
| B one cell flipped → must fail | fail | fail | fail | fail |

---

## 3. Per-output cones (same conditions as §2)

| block | cone (`cmp_*`) | vars / clauses | result |
|---|---|---|---|
| (a) | `cmp_ab`, `cmp_dout`, `cmp_oe`, `cmp_we`, `cmp_sync`, `cmp_q_dbg`, `cmp_nd_dbg` | 444253 / 1158717 each | 7 × proven |
| (b) array | `cmp_rdata` / `cmp_acc` / `cmp_busy` | 46136 / 122693, 46136 / 122693, 46129 / 122671 | 3 × proven |
| (b) serial | `cmp_rdata` / `cmp_acc` / `cmp_busy` | 38681 / 101626 each | 3 × proven |
| (c) | `cmp_hold`, `cmp_bus_req`, `cmp_bus_ab`, `cmp_bus_we`, `cmp_bus_do`, `cmp_busy` | 30680 / 80827 each | 6 × proven |

No cone of any block was skipped.

---

## 4. GATE 2 — X audit

### 4.1 CPU core: the two models, same trace, same stimulus

`work/gen_xaudit_tb.py` copies `work/gen/tb_cosim.v` byte-for-byte, adds the
instrumentation and nothing else (stimulus, memory model, the 1725 node compares
and the existing `cosim:` line are untouched), so the x counts belong to the
same 80 half cycles of `out/m2.nodes` that the project's cosim runs.

| model | latches X at half 1 | max X (half) | ever-X of 410 | halves with 0 X | X on `ab` | X on `sync` | X on `we` | X on `dout`/`oe` | X on the 8 `db` pads | X node-samples of 1725 | cosim errors |
|---|---|---|---|---|---|---|---|---|---|---|---|
| flat core `nl6502_flat.v`+`nl_cloud`+`nl_buf`+`nl6502_synth_ff` | **146** | **224** (h=14) | **245** | 0 of 80 | `ab[15:8]`, 78–80 of 80 halves (worst `ab[15]`/`ab[9]` 79–80) | 79 of 80 | 0 | 0 | 79 of 80 | 483 (h=1) … 653 max, Σ 43181 | 52091 |
| `nl6502_seq.v` (the L2 model the cosim ships with) | 0 | 21 (h=57) | 44 | 29 of 80 | never | never | never | 8 (see 4.2) | 51 of 80 | 0 (h=1) … 101 max, Σ 3080 | 12694 |

`work/out/equiv_work/cosim_xaudit_flat.log`, `…/cosim_xaudit.log`. Of the 13
dynamic (`loop_q`) nodes the flat core has up to 7 X at a time and 7 ever; the
L2 model up to 2.

Reading of the two rows:

* The **flat core is what gets synthesised**, and in 4-state simulation it is
  never X-free: 146 → 224 of its 410 latches carry X, all 80 half cycles have an
  X in the address high byte or in `sync`, and 79 of 80 have X on the data-bus
  pads. So an X can and does reach an output.
* The **L2 model** (`nl6502_seq.v`, the file `tb_cosim.v` actually compiles
  against) is much cleaner: no X on `ab`/`we`/`sync` at any half cycle, 44
  latches ever X, 21 at once — but it is a behavioural model, not the netlist
  the question is about.

### 4.2 Two things in the measurement that are model/tool artefacts, not X from the CPU

* `nl6502_seq.v` drives its `dout`/`oe` ports from `dout_r`/`oe_r`, whose only
  assignments use *node numbers* as bit indices (`dout_r[82]`,
  `oe_r[1005]`, …) on a `reg [7:0]`. Out-of-range bit-select writes are
  discarded, so `dout`/`oe` read X in all 80 halves **for that model**. The real
  data-bus behaviour is visible on the pad nodes (`nd_dbg[1005]` … ), which is
  what the table reports. This is a defect of `gen/nl6502_seq.v`, not of the CPU
  model and not of the netlist.
* ZP-ALU: iverilog does not execute an `always @*` block at time 0 (verified
  with a 4-line test: `r = 2'd3` in `always @*` reads `xx` at t=1 ns), so the
  decode signals `asel`, `bwr`, `wdata` are X for the first cycles of the RTL
  run even though yosys reports *"No latch inferred"* for every one of them
  (`equiv_zpalu.log:162-170`). Not a design issue.

### 4.3 CPU: where the X comes from, and why "free start" is undecidable

* The 13 `loop_q` latches (`nl6502_flat.v:12`, driving `nd[248]`, `nd[534]`,
  `nd[654]`, `nd[710]`, `nd[741]`, `nd[801]`, `nd[898]`, `nd[943]`,
  `nd[1068]`, `nd[1201]`, `nd[1263]`, `nd[1331]`, `nd[1698]`) are written
  unconditionally every clock and are **not** covered by `load`. They start X,
  and their next state depends on themselves, so they never converge to a common
  value between two copies of the same design — that is why a miter with a free
  initial state fails gold-vs-gold (453362 vars, FAIL) and why `-set-init-zero`
  is part of the formulation.
* `scc` reports **2 real combinational loops** in the CPU model
  (`equiv_cpu.log:4170`): one SCC spans `nl_buf.v:12` and `nl_buf.v:123`
  (25 cells), the other is `nl_cloud.v:544` (4 cells) — 29 cells in total. `scc` reports 0 for the MAC and
  0 for the ZP-ALU.
* Together they are exactly the "can we trust it" caveat: the RTL is a *relation*
  in 29 places and has 13 registers with no defined power-up value, so no
  statement stronger than §2 (two-valued, from a common start state) exists for
  it, by construction.

### 4.4 MAC and ZP-ALU

`work/out/equiv_work/xmac.log`, `…/xzpalu.log`. Each bench instantiates the RTL
and the mapped netlist side by side, drives reset and a bus sequence, and every
clock prints state-X, output-X of both sides and the number of output bits that
disagree.

| block | state bits | state bits X (power-up) | state bits X after reset | output bits X, RTL | output bits X, mapped netlist | RTL vs netlist differences | verdict |
|---|---|---|---|---|---|---|---|
| MAC `array` | 37 | 0 | 0 | 0 | 16 (power-up only) | 16 (power-up only), 0 in cycles 1–18 | X-free after reset |
| MAC `serial` | 74 | 37 (`sr` 16, `mcand` 8, `mb0` 8, `cnt` 4, `run` 1) | 0 | 1 (`busy` = `run`, power-up only) | 17 (power-up only) | 16 (power-up only), 0 in cycles 1–18 | X-free after reset |
| ZP-ALU | 55 | 0 | 0 | 10 (`asel[1:0]`, `bwr`, `wdata[7:0]`, cycles 0–1 only, §4.2) | 20 (power-up only) | 10 (cycles 0–1 only), 0 in cycles 2–19 | X-free after reset |

All three have a synchronous reset that covers every register — the proof in §2
shows it does, because a register left out of the reset would have shown up in
`acc`/`state` at step 2. The only X is at power-up, before the first clock edge:
the RTL's `reg … = 0` initialisers (MAC `ma`, `mb`, `acc_r`, `ctl_*`, `ovf`,
`start`; ZP-ALU `state`, `op`, `dptr`, `zptr`, `blo`, `bhi`, `alo`, `ahi`,
`cbit`) are simulation-only and do **not** survive synthesis, so the mapped
netlist is X where the RTL sim is 0 for exactly those bits — 16 output bits on
the MAC, 20 on the ZP-ALU, for one cycle. That difference is gone from the first
clock edge on, and every cycle after it has 0 X on both sides and 0 differences.

### 4.5 Can the synthesised netlist differ from simulation because of X-optimism?

Yes for the CPU, no for the MAC and the ZP-ALU — and the answer is a statement
about *which signals are ever X*, not about the netlist being wrong:

* **(a) CPU: yes.** `ab[15:8]`, `sync` and the 8 data-bus pad nodes are X in the
  4-state simulation of the flat core (79–80 of 80 half cycles), and 245 of the
  410 latches are X at some point, so for every one of those bits the gate-level
  netlist has to pick 0 or 1 where the simulation has "unknown": a 2-valued
  netlist cannot reproduce the X. GATE 1 shows the netlist's choice is the
  correct two-valued function of the same inputs (it is proven equal for *all*
  values of every input and of `q_init`), so the netlist is not "wrong" — but
  the X in the simulation is information the netlist cannot carry, and any
  comparison that expects X out of the gate level will disagree on exactly those
  bits: `ab[15:8]`, `sync`, `nd[1005]`, `nd[82]`, `nd[945]`, `nd[650]`,
  `nd[1393]`, `nd[175]`, `nd[1591]`, `nd[1349]` (the pads) and every node whose
  cone reaches one of the 245 ever-X latches — `nd_dbg` is X on 483 nodes at
  half 1 and on 653 at the worst half cycle, so the X reaches deep into the
  output cones and is only *masked* there. `ab[7:0]`, `dout`, `oe` and `we` are
  never X in this trace, so they are unaffected.
* **(b) MAC and (c) ZP-ALU: no.** After the reset edge both models are X-free for
  every state bit and every output bit, in every cycle of the run, and the RTL
  and the mapped netlist agree in all of them (0 differing bits). The only X is
  the pre-reset power-up value, where the netlist is *more* X than the RTL sim,
  which is the safe direction.

---

## 5. Findings worth knowing

1. **SPEC.md §7's X figures are stale for the current files.** SPEC says the
   flat core gives "123 of 410 latches are X" and 34590 node mismatches. The
   same trace and the same bench as shipped give **146 at half 1, max 224,
   245 ever-X** and **52091** mismatches for the flat core
   (`cosim_xaudit_flat.log`; the *uninstrumented* `cosim_base_flat.log` prints
   `half_cycles=80 errors=52091`, so the instrumentation is neutral and the
   34590 does not reproduce). The "79 of 80 halves have an undefined
   address bit" part does reproduce (`ab[15:8]` in 78–80 of 80 halves). SPEC/README
   were not edited, per the task.
2. **`gen/nl6502_seq.v` has a broken `dout`/`oe` output** (§4.2): node numbers
   used as bit indices on `reg [7:0]`, so both ports are X forever in that
   model. Everything else that the cosim checks is unaffected because it
   compares `nd_dbg`.
3. **The CPU model has 13 registers outside the load path and 2 combinational
   loops** (§4.3). Both are properties of the model as written; the mapping
   preserves them (29 loop cells are mapped and proven), but no equivalence
   statement can be stronger than "from a common start state" because of them.
4. **The written netlist contains `x` constants** (`1'hx`) for nets that ABC
   merged away — 29 entries in 2 statements, `cpu_gate.v:20875-20876` (the
   `b_out` / `nd_dbg` concatenations, e.g. `3'hx`, `1'hx`, `7'hxx`). They are
   dead names, not live logic: the proofs use strict `$eq` comparison plus
   `setundef -zero` on both sides, so a live `x` could not have passed. Worth
   knowing before anyone simulates the written netlist directly (they would see
   X on those dead nets).
5. **The netlist proven is the netlist `syn_flat_asic.ys` writes, i.e. with the
   debug ports `q_dbg` and `nd_dbg` kept.** That is what makes the CPU proof
   complete: `nd_dbg` exposes all 1725 internal nodes, so the miter compares
   every internal node, not just the bus. A future flow that strips the debug
   ports produces a *different* netlist and would need its own proof.

---

## 6. Exact commands

```sh
# cell models (once)
python3 work/gen_cellmodels.py \
    ~/TR10/libs.ref/TR10_cmp_sc/lib/TR10_cmp_sc__typ_5p0V_25C.lib \
    work/out/equiv_work/tr10_cellmodels.v

# GATE 1, one run per block
docker run --rm -v /home/debian/6503:/work -v ~/TR10:/TR10 \
    hpretl/iic-osic-tools:latest --skip yosys -s /work/work/equiv_cpu.ys \
    > work/out/equiv_work/equiv_cpu.log 2>&1
docker run --rm -v /home/debian/6503:/work -v ~/TR10:/TR10 \
    hpretl/iic-osic-tools:latest --skip yosys -s /work/work/equiv_mac.ys \
    > work/out/equiv_work/equiv_mac.log 2>&1
docker run --rm -v /home/debian/6503:/work -v ~/TR10:/TR10 \
    hpretl/iic-osic-tools:latest --skip yosys -s /work/work/equiv_zpalu.ys \
    > work/out/equiv_work/equiv_zpalu.log 2>&1

# GATE 2, CPU: instrument the shipped cosim, run it against both models
python3 work/gen_xaudit_tb.py                       # -> work/gen/tb_xaudit.v
cd work
iverilog -g2012 -o /tmp/xa.vvp -s tb gen/tb_xaudit.v gen/nl6502_seq.v
vvp /tmp/xa.vvp +dump=out/m2.nodes                  # L2 model:  cosim_xaudit.log
iverilog -g2012 -o /tmp/xaf.vvp -s tb gen/tb_xaudit.v \
    gen/nl6502_flat.v gen/nl_cloud.v gen/nl_buf.v gen/nl6502_synth_ff.v
vvp /tmp/xaf.vvp +dump=out/m2.nodes                 # flat core: cosim_xaudit_flat.log

# GATE 2, MAC / ZP-ALU (RTL and mapped netlist side by side)
iverilog -g2012 -o /tmp/xm.vvp -s tb work/gen/tb_xmac.v work/mac/mac_array.v \
    work/mac/mac_serial.v work/mac/nl6502_mac.v work/out/equiv_work/mac_array_gate.v \
    work/out/equiv_work/mac_serial_gate.v work/out/equiv_work/tr10_cellmodels.v
vvp /tmp/xm.vvp                                     # -> work/out/equiv_work/xmac.log
iverilog -g2012 -o /tmp/xz.vvp -s tb work/gen/tb_xzpalu.v work/mac/zpalu_array.v \
    work/mac/nl6502_zpalu.v work/out/equiv_work/zpalu_gate.v \
    work/out/equiv_work/tr10_cellmodels.v
vvp /tmp/xz.vvp                                     # -> work/out/equiv_work/xzpalu.log
```

---

## 7. Verdict, one line per block

* **(a) CPU core (`nl6502_flat` + `nl_cloud` + `nl_buf` + `nl6502_synth_ff`, TR10
  3300 cells / 423 DFF): proven equivalent** to the RTL for all inputs
  (183 free `resid_in` bits included) and all `q_init`, one SAT sweep
  (444253 vars / 1158717 clauses), 7/7 output cones in addition — but the X
  audit says the netlist **may** differ from a 4-state simulation on
  `ab[15:8]`, `sync`, the 8 data-bus pads and the 483–653 X nodes that carry it,
  because 245 of its 410 latches are ever X and a 2-valued netlist cannot carry
  that X.
* **(b) MAC (`nl6502_mac`, array 802 cells / 37 DFF, serial 615 / 74): proven
  equivalent** for both IMPL values (46136/122693 and 38681/101626 vars/clauses),
  all 3 output cones each; X-free from the reset edge on (0 state-X, 0 output-X,
  0 RTL-vs-netlist differences in the 18 cycles after reset) — the only X is the RTL-only
  `reg = 0` power-up value that synthesis drops (16/17 netlist output bits for
  one cycle).
* **(c) ZP-ALU (`nl6502_zpalu`, TR10 431 cells / 55 DFF): proven equivalent**
  (30680/80827 vars/clauses), all 6 output cones; X-free from the reset edge on
  (0 state-X, 0 output-X, 0 differences in the 18 cycles after reset) — the 10 X output bits in
  the first two cycles are the iverilog `always @*`-at-time-0 artefact of the
  RTL decode block, not a latch and not present in the netlist.
