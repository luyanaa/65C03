# MEMORY.md — for whoever picks this up next (including future me)

Not a design document (those are README.md and SPEC.md); only what is easy to forget and costly
to rediscover.

## 1 Deleted, unrecoverable

The 27-chapter round-by-round prose log (`6502-notes.md`, 3749 lines) and its archive were deleted at
the user's request. Before deletion the conclusions were migrated to:

| Content | Where it lives now |
|---|---|
| L2 positioning, current metrics, variant parameters, known limitations | `README.md` §1-§5 |
| Register/port contract, A/X/Y/S are logical registers | `SPEC.md` §1-§6 |
| Why the model looks like this, refuted hypotheses, fixed/open defects | `SPEC.md` §7 |
| Method and reasoning of each round | the docstring of the corresponding script (`README.md` §7 indexes them) |
| Hard constraints, node ledger, `LATCH_SLOT`/`DYN_INIT` | `work/gen/nl6502_seq.v` header |

**Lost for good**: the intermediate number tables of earlier rounds. Redoing that work means
re-running the scripts.

## 2 Two yardsticks

```bash
cd ~/6503/work && python3 gen_seq.py          # the checkout is work/, wherever it lives
iverilog -g2012 -o /tmp/c.vvp -s tb gen/tb_cosim.v gen/nl6502_seq.v && vvp /tmp/c.vvp
#   expect: errors=10826   (L1_BUS on, the default; L1_BUS=0 gives 15557)
iverilog -g2012 -o /tmp/f.vvp -s tb gen/tb_force.v gen/nl6502_seq.v && vvp /tmp/f.vvp +dump=out/m2.nodes
#   expect: errors=1829 (5.58%)
```

Any change in either number means the model was broken (or deliberately improved — then update
`README.md` §1, `SPEC.md`, `work/zw_gate.py`'s WANT_* and the RTL header too).

The third yardstick is the architectural contract (3 traces, 26 signals, phi2 samples):

```bash
cd work && python3 gen_pad_cosim.py --tb gen/tb_pad_cosim.v --mem gen/pad_mem.hex
iverilog -g2012 -o /tmp/pad_m2.vvp -s tb gen/tb_pad_cosim.v gen/nl6502_seq.v
vvp /tmp/pad_m2.vvp +dump=out/m2.nodes +rtl=/tmp/pad_m2.txt      # 3 traces: see out/pad_contract_report.md
python3 analyze_pad_cosim.py m2 --dir /tmp
#   expect: CONTRACT phi2 564 / 1040; the three traces total 9641 / 16640 = 57.94% wrong
```

`vvp` only writes the model dump when `+rtl=` is given, and the analyzer reads it from `--dir`
(`/tmp` here); forgetting either prints a `FileNotFoundError` for `pad_m2.txt`, not a wrong number.

## 3 Tool semantics (mistakes already made)

- **There is no system `ngspice` on this machine** (`sudo apt remove ngspice` is in the history; only
  `libngspice.so` is left), and an unrelated PDK's `spiceinit` prints 30 osdi/PDK "Error:" lines if it is
  read. `work/spice/run.sh` therefore falls back to `nix-shell -p ngspice --run ...`, and the decks are
  invoked as `ngspice -n -b` so the deck's own model card is the only model. Verified: ngspice-45 gives
  the committed 41841/41884 accepted points and a byte-identical `ratio_perhalf.csv`.

- `trace.c`'s 5th argument is the **number of dumps**, not a stride ("every N half cycles").
- `initAndResetChip()` needs about **8 cycles** before the chip leaves reset; before that `readX` /
  `readSP` are garbage (`X=C0 S=C0`).
- The teacher-forcing testbench's index table must map `q_index → node`; using the node column the
  other way inflates the error threefold.

## 4 Open items

1. Nodes **695 / 700** are charge nodes classified as combinational (`q_C34_619` is 100% wrong) —
   fix in the extractor.
2. 12 nodes wrong in all 80 samples; list in `work/out/resid_node.csv` (`errors==80`).
3. `work/gen/blocks.csv` is a coarse "bus + address path" partition (ctrl still holds 717 nodes);
   emitting per-block RTL must **split blocks by evaluation contiguity**, otherwise the numbers drift.
4. A/X/Y/S physical nodes are ruled out three ways; `SPEC.md` §6 settles them as logical registers.
5. `FEAT=stz`: decode hook known (`v[925]`, condition in `SPEC.md` §9.2), data side open — five of
   the eight db pull-down gates are latches and there is no reference trace containing `0x64`.

## 5 Conventions

- New findings go into a **script docstring** and `SPEC.md`; no new prose logs.
- Every number must come with the command that reproduces it; numbers without a command do not
  belong in the docs.

## Open: MAC peripheral (SPEC.md §9.7/§9.8)

- `work/mac/` is **hand-written**, not generated from the netlist: the MAC is memory-mapped
  hardware outside the CPU, so it must never be turned into a `FEAT=` patch (that would make the
  regression yardsticks meaningless).
- It takes `$C0-$C7` out of the system memory map. `$C0-$FF` is the segment `FEAT=zw` never
  translates, so windows and no-windows binaries both work — but any test program that expects RAM
  at `$C0` will now see the MAC.
- `IMPL="serial"` was the buggy one first (a 16-bit "shift the partial product left" loop is wrong;
  the classic form keeps the multiplier in the low byte and shifts the *whole* register right).
  The saturation rail must follow the sign bit of the wrapped sum, not `sub`.
- Still open: an 8-bit DSP benchmark program (FIR 8 taps) to measure cycles per tap with and without
  the zero-page window, which is the only honest way to say whether the window pays for itself.

## ZP as a register file: the escape-opcode coprocessor (SPEC.md §9.9)

- **Never patch the netlist for a new *data* instruction.** The coprocessor route costs 428 cells
  (12.8% of the CPU) and buys 8 instructions at once; one PLA surgery buys one instruction and has
  no golden reference.
- **The split is by flags, not by taste.** Anything that must set `C/Z/N/V` goes inside the netlist
  (`CMPZ`, `CMPW`, `BLT/BGE`); anything that produces a memory result goes into the coprocessor.
- The escape opcodes `$04/$44/$64/$80/$82/$89/$C2/$E2` are **spent**. They were measured write-free
  on all 65536 RAM bytes before being used. `$64` used to be reserved for `FEAT=stz`; `MOVZ` subsumes
  `STZ`, so nothing was lost, but the slot is gone.
- `RDY` semantics are measured, not assumed (`work/trace_rdy.c`): boundary effect, bus frozen and
  re-presented every phi2, state survives, pending writes deferred. The one thing still open is which
  `RDY_MODE` the real integration needs.
- **The chain is closed for data instructions**: the coprocessor lives in `perfect6502.c` too
  (`work/zpalu_c.c`, hook patch in `work/`), the golden trace `out/zpalu.nodes` + `out/zpalu_trans.txt`
  exists, and the RTL replays it exactly (`tb_zpalu_replay`, 456 checks). `RDY_MODE=0` and a 2-half
  hold per stolen cycle are measured facts now, not parameters. Do not re-open them without a new
  measurement.
- **Still open, and it is an extractor blocker**: the extracted L2 model does not honour RDY at all --
  `n[89] = ~1'b0` in `gen/nl_cloud.v`, `cn_89 = ~1'b0` in the seq core, and the `rdy` port only drives
  the observed pad bit (SPEC §9.9.7: driving it from the trace changes exactly node 89 and nothing
  else; 248/958 are wrong exactly as many halves as `rdy` is low). Fix = classify node 89 as a
  boundary input like `res/irq/nmi/so/clk0` **and** restore node 248's pull-down in `nl_buf`.
  **Both are done** (guard: with `rdy` high the RTL is md5-identical, so the rulers did not move), and
  the freeze now reproduces all nine golden stalls in the teacher-forced protocol.
- **Next, and it is the real one**: the 13 dynamic/charge nodes are only assigned under `if (load)`, so
  `gen_seq.py`'s `l_items` is empty and 248 and friends are frozen at their load value -- which is why
  the free-running co-sim still cannot freeze. Moving those ten equations into the settle loop measures
  17244 -> 15557 and 1966 -> 1878 (5.73%) in a throwaway probe. Do that next, then re-run the ten-trace
  sweep; it is the last blocker for CPU+coprocessor co-simulation.
- **The verification chain is now sharp** (SPEC §9.9.5 item 0): the L2 model replays the PC and the
  instruction length (`pipeT2out`/`pipeT-SYNC` are residual inputs), so the golden trace must be
  produced by the C simulator **with the coprocessor already inside `handleMemory`**. Plug the same
  peripheral into `perfect6502.c`, dump a trace, and the RTL pair (CPU + coprocessor) can finally be
  co-simulated. Do not try to "model the residue" first; it is the wrong task.
- **Signed branches are not a `FEAT=` task.** `v[1544]` (`#BRtaken`) has no consumer in the extracted
  model -- forcing it changes zero address-bus bits. `BLT/BGE/BLE/BGT`, `CMPZ`, `CMPW` and `BRA` all
  wait for the extractor, and even then they would have to steal legal branch opcodes.

## The 5.58% floor is L1, not extraction (work/ab_probe.py, out/ab_divergence_report.md)

- First divergence is **half cycle 2**: all 8 `idb` have `en` high in 80/80 halves and every miss is a
  lost up/down -- sub-phase charge. The four candidate rules agree on the extracted signals, so no rule
  or slot change can fix it. Forcing `idb`+`sb` removes 19% of the errors; the 54 bus latches own 29.2%.
- The address bus adds one **real generator defect**: `ab8` is committed in the same slot as its two
  drivers, so it captures the previous half. `q60 -> slot 3` fixes the node (free 15556, forced
  unchanged) but not the bus, which is downstream of the L1 charge. Not applied.
- Consequence: address-level RDY, `(zp)+`, EAR and CPU+coprocessor co-sim all wait for the same thing,
  and it is **not** an extraction bug -- it is the L1 charge model that was declared out of scope at the
  start. If that scope is ever reopened, start at `idb`/`sb` with the four rules already refuted.

## L1 reopened, narrowly, and it worked (work/gen_seq.py L1_BUS, out/l1_bus_report.md)

- Scope is **netlist-derived**, not a hand list: 32 nodes precharged by the same `cclk`->VCC device,
  31 of them latches and all in slot 0, `sb0` a residual input. The precharge term was already in both
  `up` and `en`; only its *time* was missing, so the fix is two settles per half (precharge, evaluate),
  not a new term.
- 15557 -> 12694 free, 1878 -> 1829 forced, and it *saves* 151 cells / 0.184 mm2.
- **Shipped as the default** (`L1_BUS=1`, `L1_PRE=1`): `zw_gate.py` now guards 10826/1829 and
  README/SPEC carry the new figures (3149 cells / 4.773 mm2, 409 FDRE / 1277 LUT / 107 MUXF). `L1_BUS=0`
  restores 15557 / 1878 / 3300 / 4.957 / 118 exactly -- use it to compare against anything older.
- Still L1-adjacent and still not modelled: `pcl`/`pch` (charged through a pass gate, two hops) and the
  keeper/precharge ratio (the 196 remaining group errors). The AB-pad defect at half 7 is separate and
  unaffected.

## Contract fidelity is 27.7% at the current sampling convention -- NOT the 90% I predicted

Gate 4 gave 27.73%. **The one-half-cycle-skew hypothesis is now measured and dead**: N = -2..+2 puts
the best row at N = 0 (12026/16640), the model's own clk2out is in phase 1280/1280 at 0 and antiphase
at +-1, and the ab count cannot move under a half-cycle shift because the golden address is identical
at h and h-1 on every phi2. The earlier "399/399" note is withdrawn (399 is ab11's node id).
What the misses really are: 7164 ab pads = a real defect (the 16 address-latch bits freeze at half 7 /
half 3 and collapse to zero -> pads read FFFF), 4843 db pads = **the instrument** (db nodes are wired
to din, and dout_r[node]/oe_r[node] writes into an 8-bit reg leave dout/oe x, poisoning the harness
memory), 19 rw+sync. Fix the pad export first; it is the cheapest and it unblocks the data-bus
measurement entirely.
Also note db0..7 are not in the 1725-node compare at all (they are inputs), so this is the first gate
that ever looked at the data bus.

## Synthesis is proven equivalent; X is the real risk (SPEC 9.11)

- Gate 1: CPU 3300 cells, MAC 802/615, ZP-ALU 431 -- all **proven** equivalent to the RTL with every
  input free (183 resid_in + 410 q_init included). abc did not change the machine.
- Gate 2: 245 of 410 latches can be X in the flat core and the pads that carry them (ab[15:8], sync,
  db0..7) are X in ~80 of 80 halves. A netlist cannot carry X, so simulation and silicon may differ
  **there** -- close it with q_init (FPGA) or a reset (ASIC), not by re-running abc.
- MAC/ZP-ALU: X-free from the reset edge, 0 differences vs the mapped netlist in every cycle.
- Two bugs recorded, not fixed: nl6502_seq.v indexes dout/oe by node number (`dout_r[82]`), so they are
  X forever in the shipped model; and the CPU model has 13 unloaded registers + 2 combinational loops,
  which is why its proof needs `load` for the base state.

## Pad export was silently constant (fixed): rulers 12694 -> 10826

- Root cause was a chain of three: pad_wire() fell back to 1'b0 when its pattern missed (the flat core
  says `assign do_dn0 = ...`, not `wire do_dn0 = ...`), the export loop used the pad NODE as the bit
  index (16 out-of-range writes into reg [7:0]), and the pad was `din[k]` instead of the wired-OR.
- Evidence that nothing else moved: teacher-forced 1829 and force_pair.csv byte-identical; the free
  ruler's -1868 comes from 210 nodes, all downward, and from the harness loop becoming well-defined.
- The data bus had never been measured before this. It is now 48.2% wrong with 0 x: 2349/2468 of the
  misses are read halves (address chain's fault), 119/296 on write halves (59.8% of CPU-driven samples
  right) -- that write-half number is the one to watch next.
- Lesson worth keeping: a generator that silently degrades to a constant is worse than one that
  crashes. Both pad_wire() and the bit-index loop now assert.

## L1 does NOT extend to the address chain -- measured, not assumed (SPEC 9.13)

- The criterion that scoped the 32-node bus group is **saturated** netlist-wide: re-running it on the
  97-node address-output chain returns 0 nodes, and on all 1725 nodes it returns exactly the bus group.
- The 16 address latches have **no rail device at all**; their `cclk` gate lands on a second dynamic
  node cross-tied to them, i.e. charge sharing with a ratio, not a precharge. In the equations: `cclk`
  is bare in the bus latches' `up` (31/31) and only ANDed with a partner here (16/16).
- Borrowing the mechanism anyway (falsification): free -240 and contract -448 look good, but
  teacher-forced +852 (1829 -> 2681) with every new error inside the class being fixed, and the
  contract "gain" is ab9 moving from stuck-at-1 to stuck-at-0. Not shipped.
- So the 70% ab class is a *ratio/continuous-time* problem, not a schedule one. Do not reopen L1 for it
  without a ratio model; slot moves were already measured as losses.

## ASIC power-up solved without touching the verified state function (SPEC 9.14)

- `work/soc/nl6502_por.v` drives the core's EXISTING load mux from a counter cleared by the `res` pin,
  with a constant 410-bit init vector = golden record 0 (verified 4 ways, including a fixed-point check
  against the model's own equations and 5 memory images giving the same vector).
- N=1 is enough; proven formally for every initial state and every free input, whole 410-bit state, on
  both the RTL and the TR10-mapped netlist. Controls fail as they must.
- Cost +323 cells / +19 LUT / +4 flops -- and 304 cells SMALLER than the shipped RTL because a constant
  init folds the 410-bit load mux. That is the reason to prefer this over 423 reset flops: it keeps
  gate 1 (equivalence) intact.
- Still required by somebody else: a real POR cell on the res pin, RAM initialisation, and the 13
  loop_q registers (4 of 13 disagree with the record -- pre-existing, documented here).

## The address chain is ratio-deterministic -- measured in ngspice (SPEC 9.15)

- 175-device slice from the pmonta SPICE extraction (node numbering maps to netlist_6502.h: 2865/2869
  resolvable devices land on a transdef, the 541 unmappable ones touch nothing in the slice).
- ngspice: 80/80 halves converge, 1280/1280 samples clean, two populations only (3.97-4.00 V and
  0-0.17 V). NOTE the high level is VDD-VT0 = 4.0 V (pass-gate source follower) -- do not test against
  0.9*VDD.
- Agreement 1222/1280 overall and **640/640 at phi2** (the class the contract compares); the 58 misses
  are phi1-only and are a once-per-half forcing artefact (data arrives inside the half), proven by the
  20 ns flip when applied one half later.
- Ratios measured with 0 V ammeters: cross pull-down 9.0 (ABL) / 6.3 (ABH) against a data pass gate of
  1.33 / 0.92 -- every decision won by >= 6:1. So a discrete strength model is viable, and L2 needs
  three levels plus charge (hi-pg / lo-ratio / hi-float), not two.
- Next: fit the strength model on one trace and validate on the other two (do not fit and validate on
  the same trace).

## The strength model works, and the two bugs to remember (work/strength/, SPEC 9.16)

- Fit on `out/m2.nodes`, validate on `out/m1.nodes` and `out/t300.nodes` -- **0 errors at phi2 on all
  three** (640, 12784, 4784 samples), and **0 mismatches against the ngspice slice** on 90 nodes x
  200 halves for both validation traces. Nothing was fitted: strength = `(W/L)*overdrive**2`, tau = 1.
- The margin is **7.27:1 at worst** over 479 contested decisions, i.e. tau anywhere in 1..7 gives the
  same answer and tau = 8 breaks it. That is the falsification test; keep it in the report.
- **Two bugs cost three attempts and will come back if the engine is "simplified":**
  1. a device whose own Vds is 0 carries no current but *still pins* the node. Evaluate the contest on
     `Vg - min(vd,vs) - VT0`, never on the present current, or the latch oscillates with period 2;
  2. an ON transistor **merges** its terminals (union-find), it does not pull one node toward the
     other's present value. Two pass gates in series (`n1668 -> n705 -> ABH0`, all on in phi1) collapse
     to 0 under pairwise tug-of-war, while the circuit charges both to 4.0 V.
- **Two settles per half**, in the deck's order (data at 0..20 ns, clk0 at 50..90 ns). One settle at
  the end-of-half configuration keeps the old state, because there `q` is already pulled down by
  `abh0`. Same lesson as `L1_BUS`, two abstraction levels down.
- The 58 "phi1 errors" of the strength model are the *same set* as the SPICE slice's 58 (halves 1, 3,
  17, 27, 39, 51, 63, 75). They belong to the instrument, not to either model; do not "fix" them.
- `out/d4.nodes` is the D=4 sub-phase grid (four records per half) and `out/short.nodes` has clk0 = 1
  in all six records: neither is a consecutive-half trace, so neither can be replayed per half. Flows
  that silently treat them as such would produce meaningless numbers.
- Still open, on purpose: charge sharing when a region has no supply path (members keep their own
  level, not the C-weighted average), the three time regimes inside a half, `pcl`/`pch`, and the
  keeper ratio. Feeding three levels back into the synthesizable generator is a new netlist, not a
  `FEAT=` switch -- do not start it without deciding that first.

## The three-level L2 was built and priced: 2.1x the CPU (SPEC 9.17, work/gen_tri.py)

- The block: 16 cells, 5 nodes per bit as 2-bit levels (0/4/5 V) = 160 flops, one 13-input table per
  cell filled by *running the reference model* over all 1944 reachable rows (unreachable -> hold =
  the charge state). Replay: 0/40, 0/799, 0/299 phi2 samples on m2, m1, t300.
- Cost: **160 FDRE / 2327 LUT / 1483 MUXF** on xc7 and **7543 cells / 10.11 mm2** on TR10, against the whole CPU's
  409 / 1277 / 107 and 4.773 mm2. It is `abc`-minimised, so that is the floor.
- Therefore: do not feed the ladder back into the synthesizable path. If the `ab` class must close in
  hardware it is a *circuit* change (static, ratio-latched address register with a keeper), not a
  modelling change.
- Traps: the tables are trace-independent (only the vectors change); the system yosys 0.52 **segfaults**
  on the TR10 liberty; the user's `nix-shell /opt/librelane` gives yosys 0.62 and runs the TR10 flow; and
  the absolute area is tool-dependent (0.62: CPU 3879 cells, chain 9216 / 12.03 mm2; 0.70: chain
  7543 / 10.11 mm2), so quote the **ratio** (2.4x) with the tool, never the absolute alone.
- The block's clock is the half cycle, not clk0: the table already contains both settles.

## The second slice (PCL/PCH): the ratio is 1.38:1, and two level models agree against the golden trace (SPEC 9.18)

- Slice 1 cannot see the PC group: walking **all 3918** devices from the 16 latches, the closure is
  16+32+16 = 64 nodes and hop 3 is empty. `pcl`/`pch` are 48 nodes, none reachable. A second cut
  (`work/spice/slice2.py`, seeded on the names) is hop 1 = 90 solved / 289 devices / 103 forced.
- Same instrument as 9.15 (teacher forcing + sample at the end of each half), new node set:
  **ngspice 130/3840 wrong (3.4%)**, strength model 142/3840 (3.7%), but **the two models agree on
  3697/3840 (96.3%)** and **129 of their disagreements with golden are the same samples**. Over PC +
  `adh`: 4462/4480 agree (99.6%), 244 of 262 golden disagreements shared. So the open question in this
  group is why `perfect6502` writes a different value on a node both level models agree about.
- Answer: the levels are a 4-rung ladder {0, ~0.9, ~2, 4} V with **0 of 4480 samples within 0.2 V of
  the 2.5 V threshold**. The ~2 V rung is a *ratio equilibrium* (18% of PC samples, 30% of `adh`); the
  strength model has no rung for it and rounds it to the held charge (0 V x 2648 / 4 V x 404 / 5 V x
  1428), which is exactly where the golden trace parts company. Golden's value there is a charge
  statement, not a level.
- The debt item "keeper/precharge ratio" is now a number: **min 1.38:1, median 1.92, 388 of 534
  decisions under 2:1** in this group, against 7.27:1 minimum on the address chain. The tightest fight
  is not the keeper but **two pass gates writing one node at once** (M5076 W/L 3.14 from 5 V vs M4232
  W/L 2.29 to 0 V, both gates at 5 V = 1.37:1), and the self-gated depletion keeper (W/L 0.56-0.68,
  overdrive `v-2`) is weaker than both.
- `adh` is why the 196 group errors cannot be closed in RTL: precharge `M4464` (cclk -> vcc, W/L 3.29)
  against one pull-down (W/L 1.75) settles at **~1.1 V** (measured median 0.90 V), and the golden
  phases do not overlap (5/35 halves with 0/1 pull-downs while cclk is high). A bit at 0.9 V has no
  boolean value. Same conclusion as 9.17 from the other end: it is a circuit change, not a model fix.
- Joined to the RTL budget (`work/analyze_rung.py`): the committed `out/resid_*.csv` were the
  pre-`L1_BUS` run (15557 / 618 nodes) -- regenerating them (`gen_resid_tb.py` is byte-reproducible)
  gives **10826 on 574 nodes**, and within slice 2's 56 nodes the ones that *always* end in the clean
  band carry **1.38%** errors per node-sample while the ones that live at 0.9-2 V carry **8.27%**
  (**6.0x**). The group is only 1.9% of the budget; the budget is `latch-phi2` 43.5%, `leaf` 25.2%,
  `cloud` 23.0%, `latch-phi1` 4.7%, `buf` 3.4%, and **pad/rail are now zero** (9.12's fix).
- But the level split does **not** generalise: slice 1 (address chain, 80 nodes) carries **4330 = 40.0%**
  of the budget with 67.5% per sample on level-clean nodes vs 71.4% on no-level nodes -- no
  discrimination. The budget is a *divergence-duration* quantity: a diverged node mismatches ~69 of its
  remaining 73 halves, the 78 nodes with >=50 errors carry 46.5%, half the budget is in 87 nodes, and the
  top of the list is `ab8` (71, first at 7) with its two drivers right behind it. Leverage = stop the
  divergence in the 16 address latches; a level question only decides whether a divergence is avoidable.
- Two claims in the open-issues list were re-measured against the shipped netlist and one changed:
  "12 nodes wrong in all 80 samples" is **stale** (now no node at 80; max 71 = `ab8`; 1151 nodes at 0),
  and the `q60 -> slot 3` snapshot fix is still worth exactly **1 error** (`try_slot.py slot q60=3`:
  free 10826 -> 10825, forced 1829 unchanged) -- so `ab8`'s half-7 divergence is not the snapshot bug.
- Open defect, found on the way and *not* patched: `gen/tb_cosim.v` prints `nodes_with_errors=0`
  because `nerr[]` is never initialised (X+1 stays X, `X != 0` is false). `gen_rdy_cosim_tb.py` does
  initialise it but writes `gen/tb_rdy_cosim.v`; `gen_cosim_tb.py` writes a *different* TB to the same
  name `gen/tb_cosim.v`. Decide the owner before touching it -- regenerating rewrites quoted artefacts.
- Two traps: (1) `probe_pcl.py` first walked the *cut's* 175 devices, so its hop table described the
  cut, not the netlist -- it now walks `b['D']` and the hop count happens to be the same, but the
  device/keeper listings were empty before and are not now; (2) `m1`/`t300`/`a20k` share their first
  81 records with `m2` byte for byte, so they are *deeper*, not independent -- "validated on m1" means
  halves 81..200 of the same run.

## The branch fanout is two charge nodes, and the mask is the T-state cone (SPEC 9.19)

- 9.9.5 item 0 said `v[1544]` (`#BRtaken`) has no resolvable consumer. With the right dependency rule
  (gate -> its channel, channel joins its ends, d/s -> gate is *not* a dependency) there is a **10-hop**
  path to `pcl0`, and exactly **two** residue nodes sit on it: `pipeIPCrelated` (832) and
  `q_cclk_526` (526), each a single `cclk` pass gate and nothing else.
- `work/gen_seq.py` has a `DYN_PASS` knob that models such a residue as `dn ? 0 : up ? 1 : hold` (up =
  OR of `gate & src`, dn = OR of `gate & ~src` plus pull-downs). Off = byte identical. Measured:
  unset 1829/10826, `832,526` **1817**/10925, `40,537` 1876/10826, `967` 1829/10826, `all` 2863/27693.
  So it is the best teacher-forced number in the repo and still not shippable: +99 free, and the 183
  residues are not one class (blanket = catastrophic).
- Forcing `#BRtaken` still moves no address bit, on `m2` **or** on the probe's BCC trace: the decision
  term is masked (`cn_586 = ~(cn_1619 | (cn_967 & cn_1544))`), and `967` (nnT2BR) is itself a residue.
  The next attempt must model the PLA pipeline class as sampled charge nodes; `all` shows that doing it
  by brute force is worse.
- Environment trap: `src/perfect6502/perfect6502.o` shipped as an **aarch64** object in an x86-64 tree,
  so `branch_probe.py --trace`, `sweep7` and every `trace.c` build failed to link
  ("Relocations in generic ELF (EM: 183)"). Rebuild it with `cc -O3 -c src/perfect6502/perfect6502.c`.

## The PLA pipeline class, and where the branch is really lost (SPEC 9.19 continued)

- `DYN_SAMPLE` models a single-pass residue as a *sampled* charge node (hold through the half cycle,
  sample its source at the end = a half-cycle-delayed sample, the PLA's pipeline delay). Measured
  forced/free: `40,537` 1875/10826, `832,526` 1876/10935, `pipe` (16) 2813/19106, `cclk` (74)
  3486/21475, all worse than the residue (1829/10826). `DYN_PASS=pipe` (transparent) 1876 forced.
  Conclusion: leave the class as residues; a delay is not what they do.
- The branch is lost in **two half cycles**: on the BCC trace, halves 37 and 38 are the only ones where
  `nnT2BR`(967)=1 and `z_1619`(1619)=0 -- the only ones where the mask opens -- and the model is wrong
  on 967 exactly there (1544 at 32,33; 1619 at 29,30 and 63,64). Everything else matches the trace.
  So it is the `behind` (one-settle) class at the window edges, not a missing node or a missing mask.

## Correction and the lag census on the branch path (SPEC 9.19 continued)

- `nnT2BR` (967) is **cloud, not resid** (`cn_967 = ~cn_636`, `cn_636 = ~cn_1239`,
  `cn_1239 = ~(cn_996 | cn_971 | cn_26 | cn_1576 | cn_1384)`): the whole T-state cone on that path is
  computed. My earlier "967 is a residue, the window is supplied by the trace" was wrong; fixed in SPEC.
- Per-node lag on the BCC trace (80 halves): `t2`/`notir4`/`cclk`/`pch0` are 80/80 exact, the PLA row
  (1239/636/967) is 78/80 with 1 behind + 1 ahead, `z_1619` 76/80, `n586` 74/80, and **`pcl0` 56/80
  with 15 halves behind** -- the lag lives in the PC bit itself.
- `SETTLE_ITER=6` and `=8` both give exactly 1829 / 10826: the sweep is already at its fixpoint, so the
  residual lag is a *schedule* property, not a convergence one. Don't "just iterate more".

## The phase/slot levers are inert -- the `behind` class is structural (SPEC 9.19)

- `PHI2_MINFAIL=1` (191 latches in phi2 instead of 53) measures **exactly** 1829 / 10826, same as
  shipped; `SETTLE_ITER` 6/8 likewise. In SEQ_MODE=4 the half cycle is a pure fixpoint of its inputs at
  the sample point, so commit order / slot / phase cannot move a value. The residual lag (pcl0 15 halves
  behind) is therefore structural: which nodes are state, not when they are captured.

## The lag census, and why the 4 lagging nodes cannot be fixed by a commit form (SPEC 9.19)

- New instrument `work/lag_census.py`: patches one `$display("F %0d %h", h, nd_dbg)` into
  `gen/tb_cosim.v` at the golden-record comparison point, compiles it with `--model`, and classifies all
  1725 nodes as match/behind/ahead/other over the 80 halves in **11 s**.  `--nodes 413,414` adds rows.
  It reproduces the 9.19 numbers exactly (935 exact, 5 with behind >= 15), so it is the reference tool
  for any future lag claim -- do not recount by hand.
- The lag set is **4 nodes plus an echo**: `sync` 539 (22 behind), `pcl0` 1139 (15), `n246` 246 (15),
  `n106` 106 (15); `z_937` is literally `cn_937 = ~v[1139]`, so its row is pcl0's row (15/4/5).  Stop
  treating `n_937` as an independent node.
- `ENUNION_SET=<latch ids>` (new, default empty, byte-identical when empty) = `ENUNION` for an explicit
  list, commit form `(en | ep) ? (~dn & up) : v[q]`.  Measured 273 / 130 / 106 / 246 and all four:
  **1829 / 10826 every time**, and `out/force_pair.csv` (32800 transitions) byte-identical for the
  four-latch run.  So the enable is *not* the miss -- `en_start == en_now` at the sample point.  Any
  future "the pulse closed before we sampled" story must beat this.
- `sync`'s `en`/`dn`/`up` cone (`n417` | `z_445`, `z_445`, `n417`) is 80/80 exact and it still lags 22
  halves: the drive cone is not the miss either.  What is left is one capture per node per half cycle,
  which is a fidelity level (`L1_BUS` sub-phase shape), not a knob.
- Traps: (1) **both** `gen/nl6502_seq.v` and `gen/nl6502_flat.v` declare `module nl6502_flat`, so every
  tb silently measures whichever file you pass -- `grep -n '^module'` before trusting a number;
  (2) `+dump=` in these tbs is the golden **input**; a bad path makes the tb print nothing and truncate
  `out/force_pair.csv` / `out/force_val.csv` to 0 bytes (restore with `git checkout --`);
  (3) `%h` prints `x` for undriven bits, which the census counts as `other`.

## Correction: node ids are not latch ids -- and the sub-phase is the lever that works

- **The trap.** The census names *state nodes* (539, 1139, 106, 246).  Every knob takes *latch* ids.
  They are not the same numbers: `v[106] = d_30`, `v[246] = d_62`, while `v[426] = d_106` and
  `v[1008] = d_246` are the neighbours.  So the four latches are **130, 273, 30, 62** -- and the first
  ENUNION_SET run (273,130,106,246) was aimed at two wrong flops.  Its 1829 / 10826 still reproduces
  with 273,130,30,62 (and the forced trace is byte-identical again), so the conclusion survived, but
  only by luck of the neighbours being irrelevant.  Always resolve node -> latch with
  `grep -n 'v\[<node>\] = d_'`, never by the node number.
- `SUBPHASE_SET` (new knob, default empty, byte-identical when empty): two sampling instants per listed
  latch, the network before the clock-chain flip and the settled network after, decided by the 7.1
  charge rule `v[q] = (dnA|dn) ? 0 : (upA|up) ? 1 : v[q]`.  Measured forced/free:
  `273` 1805/10759, `130` 1817/10814, `30,62` 1824/10819, `273,130,30,62` **1788/10740**,
  `all` (410 latches, the control) **2075/13754**.  First lever in this whole thread that moves both
  rulers down; the `all` control is what shows it is not a generic "sample more".
- Per-node effect (`SUBPHASE_SET=273,130,30,62`, match/behind/ahead/other): sync 58/22/0/0 -> 69/11/0/0,
  n106 65/15/0/0 -> 73/7/0/0, pcl0 56/15/4/5 -> 56/2/3/19 (lag converted to scatter -- its two controls
  need opposite instants), n246 unchanged (latch 62 inert), z_937 identical to pcl0 as always.
- **Default is still off.**  Every number in 9.10 / 9.18 / 9.19 is quoted against 1829/10826; turning the
  knob on by default means re-measuring the contract figures (9641/16640) in the same commit.  The
  one-line change is `SUBPHASE_SET = {130, 273, 30, 62}` unconditionally in `gen_seq.py`.

## Per-path split of the two sub-phase instants: a no-op (SPEC 9.19)

- `SUBPHASE_SPLIT=<latch>:<node>` restricts the *pre-flip* drive sample to the terms of one pass path
  (the `|` terms of `dn/up` that read that node); the other path then acts only at the post-flip sample.
  For pcl0 both assignments are generated correctly (`dna_273 = (v[898] & ~v[488])` for `273:898`,
  `(v[414] & ~v[413])` for `273:414`) and both measure **1805 / 10759** -- exactly the un-split union.
  With the other three latches: **1788 / 10740**, again unchanged.
- Read this together with the inert enable envelope: the network's drive at the pre-flip instant already
  equals the drive at the post-flip instant for these latches, so no assignment of instants can move a
  value.  pcl0's 19 `other` halves are the *cost* of taking a second sample at all, not a phase error.
  Do not re-open this from the "wrong instant" angle; the lever is finished.
- The `SUBPHASE_SET=census` default flip is **not** done: it needs the third ruler (contract
  9641/16640), which comes from `analyze_pad_cosim.py` over the three pad-cosim traces and therefore a
  regeneration of `out/pad_*.nodes` with the new model.  Recipe when someone does it: flip the default,
  rerun `gen_pad_cosim.py` + the pad cosim for each of the three traces, then `analyze_pad_cosim.py`,
  and re-quote every 1829/10826/9641 in 9.10 / 9.18 / 9.19 in the same commit (26 + 17 occurrences
  in SPEC/MEMORY -- grep them first).
