# Address-bus divergence: first half cycle, first node, mechanism

Scope: why the extracted model's `ab0..ab15` leaves the golden switch-level trace, and
whether the generator can be fixed. Baseline is the committed model
`gen/nl6502_seq.v` (SEQ_MODE=4, SETTLE_ITER=4, `LATCH_SLOT` from `gen/latch_slot.csv`).
Nothing in this work was committed or pushed; `SPEC.md` / `README.md` / `MEMORY.md`
were not edited.

Yardsticks before/after (all numbers from logs):

| ruler | command | baseline |
|---|---|---|
| teacher-forced state bits | `iverilog -g2012 -o /tmp/f.vvp -s tb gen/tb_force.v gen/nl6502_seq.v && vvp /tmp/f.vvp +dump=out/m2.nodes` | **1878 (5.73 %)** of 32800 |
| free-running node samples | `iverilog -g2012 -o /tmp/c.vvp -s tb gen/tb_cosim.v gen/nl6502_seq.v && vvp /tmp/c.vvp` | **15557** of 122160 (12.73 %) |
| nodes_with_errors | recomputed, see below | **618 of 1527** |

`gen/tb_cosim.v` prints `nodes_with_errors=0` always: `integer nerr[0:1724]` is never
initialised, so `nerr[k] != 0` is `x != 0` = false. `work/ab_probe.py` recomputes the
same counter from the same run and gets 618 — the tb's own line is the broken one.

---

## 1. Instrument, not guess

New instrument (added, not committed):

```
work/ab_probe.py            dump the model's whole 1725-bit node vector per half cycle
                            (bit by bit: Icarus 12 corrupts %h on very wide vectors),
                            diff it against out/m2.nodes record by record, and
                            reproduce the official 15557 exactly
work/analyze_ab_first.py    first divergent half cycle per node: the frontier + the
                            per-family and per-node rows used in the table below
work/analyze_ab_mechanism.py evaluate the model's own en/dn/up on the golden record and
                            classify every miss (conflict / dn-lost / up-lost /
                            floating / other)
work/analyze_latch_rule.py   four candidate next-state *rules* (eval / charge / gated /
                            charge+en) against the golden transitions
work/try_slot.py            refit experiments: regenerate the model with a modified
                            LATCH_SLOT into /tmp and measure both yardsticks
work/fit_slot4.py           fit_slot.py for the current 4-slot schedule (writes only
                            into /tmp; emits the 410x4 match matrix)
```

`python3 ab_probe.py` reproduces `errors=15557 nodes_with_errors=618 of 1527`, so the
per-node detail below is the yardstick run itself, not a neighbouring run.

### 1a. First disagreement, model vs trace — the frontier

`python3 analyze_ab_first.py` (per-node first divergent half cycle, all 1725 nodes,
halves 1..80):

| half | nodes that first diverge | what they are |
|---|---|---|
| 1 | 1 | `vcc` (657) — **not a model error**: `vcc`/`vss` are excluded from the compare set (the trace dumps the rail as 0 in all 80 records) |
| **2** | **54 = 16 latches + 38 cloud** | **all 8 `adh0..7` (slot 0) and all 8 `idb0..7` (slot 0)** |
| 3 | 2 | `n_106`, `sync` (539) |
| 4 | 44 | `sb1..sb7`, `dasb*`, `alu5/6`, `#DA-ADD2` — the ALU operand bus |
| 5 | 20 | `dor*`, `notdor*`, `#aluresult*` |
| **6** | **35** | `adl0..adl5` (slot 0), `dpc29_0ADH17`, `alua*`, `pipe#WR.phi2` |
| **7** | **71** | `ab0..ab5` (buf), **`ab8` (latch q60)**, `#ABL0..5` (slot 2), `n_381`, `n_826`, `#ABH0`, `n_1315`, `abh0`, `abl0..5`, the ALU products `AxB*`, `#(A+B)*`, `#aluresult6` |
| 9 | 16 | `ab6`, `abl6`, `n_1191`, `n_1254`, `#ABL6` |
| 12 | 37 | `adl6`, `ab9`, `abh1..7` |
| 13 | — | `ab11..ab14` |
| 17 | — | `ab7`, `ab10`, `ab15` |

So the model's address bus is already wrong **before** the pads move: `adh` at half 2,
`adl` at half 6, and the pads at **half 7**. From half 14 the AB is `$FFFF` and never
leaves it (`analyze_rdy_cosim.py`'s report is confirmed, and it is *not* an RDY effect:
`rdy` is 1 in every one of the 80 records here).

### 1b. The per-half-cycle bus dump (halves 0..15 of 80)

`python3 ab_probe.py` prints `model|trace` for every cell that differs (`=` when
equal); hex, one column per bus, the same run as the yardstick. Half 0 is the load
state (the model's non-latch nodes start at 0 and settle), so it is not an error:

| half | ab model\|trace | idb | adh | adl | pcl | pch | sb |
|---|---|---|---|---|---|---|---|
| 0 | 00FF | FF | FF | FF | FF | 00 | FE\|FF |
| 1 | 00FF | 00 | 00 | FF | FF | 00 | FF |
| 2 | 00FF | 00\|FF | 00\|FF | FF | FF | 00 | FF |
| 3 | 00FF | 00 | 00 | FF | FF | 00 | FF |
| 4 | 00FF | 00\|FF | 00 | FF | FF | 00 | 01\|FF |
| 5 | 00FF | 01\|FF | 00 | FF | FF | 00 | 01\|FF |
| 6 | 00FF | FF\|00 | 00\|01 | FF\|C0 | FF | 00 | 55\|FF |
| **7** | **00FF\|01C0** | FF\|00 | FF\|01 | FF\|C0 | FF | 00 | FF |
| 8 | 00FF\|01C0 | 00\|FF | FF | 80\|BF | FF | 00 | FF |
| 9 | 00FF\|01BF | 00\|FF | 01\|FF | 80\|BF | FF | 00 | FF |
| 10 | 00FF\|01BF | 00\|22 | 01\|FF | 80\|BE | 00\|FF | 00 | FF |
| 11 | 00FF\|01BE | 00\|22 | FF | 80\|BE | 00\|FF | 00 | FF |
| 12 | 02FF\|01BE | 00\|FF | FF | BE\|FC | 00\|FF | 00 | BD |
| 13 | 86FF\|FFFC | 20\|FF | FF | FF\|FC | 00\|FF | 00 | BD |
| 14 | FFFF\|FFFC | FF | FF | FC\|FD | 00\|FF | 00 | D5\|FF |
| 15 | FFFF\|FFFD | 00 | FF | FC\|FD | 00\|FF | 00 | FF |

The pads are the *last* thing to move in both traces (they are buffered from
ADH/ADL/ABH/ABL), which is why ADH errors at half 2 only reach `ab` at half 7 —
and why "AB is wrong from half 7" is a statement about the buffered copy, not about
the first wrong node.

### 1c. The table asked for (half cycle, node, model, trace, slot, owner)

Rows from `python3 analyze_ab_first.py` (owner/slot from `gen/latch_slot.csv` +
`gen/latch_attr.csv`, and the flat model's own `// latch|buf|cloud` comments):

| half | node | name | owner | slot | model | trace | 1st-wrong chain |
|---|---|---|---|---|---|---|---|
| 2 | **13** | `adh6` | latch (q4) | 0 | 0 | 1 | first node of the whole model |
| 2 | 52,315,407,483,1160,1539,1651 | `adh1,3,0,5,4,7,2` | latch | 0 | 0 | 1 | same half, same slot |
| 2 | 493,833,892,991,1108,1302,1473,1503 | `idb7,6,4,1,0,3,2,5` | latch | 0 | 0 | 1 | the precharged internal data bus |
| 6 | 413,684,1242,1282,1437,1630 | `adl0,3,2,1,4,5` | latch | 0 | 1 | 0 | ADL follows IDB |
| **7** | **230** | **`ab8`** | **latch (q60)** | **0** | **0** | **1** | **first AB pad bit** |
| 7 | 268,451,1340,211,435,736 | `ab0..ab5` | buf | – | 1 | 0 | follow `abl0..5` ← `#ABL0..5` |
| 7 | 153,107,707,825,364,1513 | `#ABL0..5` | latch (q41,31,175,201,88,356) | **2** | 0 | 1 | ALU result latched into ABL |
| 7 | 1062 | `#ABH0` | latch (q254) | 0 | 1 | 0 | ABH precharge pair |
| 7 | 381 / 826 | `n_381` / `n_826` | latch (q93) / (q202) | 0 / 0 | 1 / 0 | 0 / 1 | drives `ab8` |
| 9 | 887 | `ab6` | latch (q218) | 0 | 1 | 0 | |
| 13 | 349,399,1237,672 | `ab13,ab11,ab12,ab14` | latch | 0 | 0 | 1 | |
| 14 | – | all 16 pads | – | – | `FFFF` | `FFFC/FFFD/4000…` | bus stuck high for the rest of the trace |

---

## 2. Mechanism, with evidence

There are **two** independent defects on the address path, and the report's
"half 7 / all of AB" claim is the sum of them.

### 2a. Half 2 (`adh6` + all `idb`) : L1 charge on the precharged data bus

* `idb0..7` are modelled as latches but their `en` is high in **80 of 80** golden
  halves (`python3 analyze_ab_mechanism.py`, column `en_hi/80 = 1.00`) — in the model
  they are never closed, i.e. they are not state at all, just a `dn`-priority mux.
* Their equations are *complete*: classifying every miss of `idb0..7` over the 80
  transitions gives **160 `dn-lost` + 160 `up-lost`, 0 `conflict`, 0 `floating`,
  0 `other`**. `other = 0` is the important one: no term is missing from `en/up/dn`
  — the node simply does not follow the drive that is present.
* The four candidate rules are *indistinguishable* here
  (`work/analyze_latch_rule.py`): A eval = B charge = C gated = D charge+en =
  29925/32800, because the extracted signals satisfy `en ⇒ (up xor dn)` in every
  sample. So "hold instead of eval" is not an available fix — the hold branch is
  unreachable.
* Concretely at the first miss (`q4 = adh6`, node 13, golden record 1, one settle):

  ```
  en4 = v[41] | v[48] | v[140] | v[203] | v[943] | d_286
  dn4 = (v[41]&~v[1014]) | (v[48]&~d_367) | (v[140]&~d_314) | v[203] | (d_286&~v[652])
  up4 = (v[41]& v[1014]) | (v[48]& d_367) | (v[140]& d_314) | v[943] | (d_286& v[652])
  # golden record 1: v[41]=1 (dpc42_DL/ADH), v[1014]=0, v[48]=1 (dpc30_ADHPCH), v[943]=0
  # -> en=1, dn=1, up=0 -> model says 0 ; golden ADH6 at record 2 is 1
  ```

  Two ADH load gates (`DL/ADH`, `ADHPCH`) are simultaneously "open" in the sampled
  snapshot with data 0, and the model resolves the conflict by pull-down priority.
  The netlist resolves it by charge/ratio and by *when* each gate is open inside the
  half cycle (record 2 is a `cclk=1` precharge half). That is the L1 residual.

### 2b. Half 7 (`ab8` and the AB precharge pairs) : capture phase, not charge

`ab8` (node 230, `q60`, slot 0) is `(n_381 | n_826) ? (~n_381 & n_826) : hold`. The
equation is *exact*: `ab8 == ~n_381 & n_826` in **all 81 golden records**. What is wrong
is the snapshot it is evaluated on. Both drivers are latches **in the same slot 0**, and
`emit_slot()` writes a group from one settle snapshot in q order:

```
5895:  v[230] = d_60;      <- ab8
5922:  v[381] = d_93;      <- n_381   (60 < 93 < 202)
6012:  v[826] = d_202;     <- n_826
6061:  v[1062] = d_254;    <- #ABH0
```

so `ab8` captures the *previous* half cycle's `n_381`/`n_826` — one half late.

Proof, by teacher-forcing everything except the 7 AB pad latches
(`PIN="all,!ab" python3 ab_probe.py`):

```
errors=113  (baseline 15557, all-410-pinned 42)
half 7: model 00C0  trace 01C0  differing: ab8      <- only ab8 is wrong
and over the whole trace the differing bits are exactly the seven pad *latches*
(ab6, ab7, ab8, ab11, ab12, ab13, ab14); the nine buffer bits
(ab0..ab5, ab9, ab10, ab15) are never wrong once the state is right
```

and moving that one latch (`q60`) from slot 0 to slot 3 — i.e. after the clock chain
has flipped — removes exactly that error: `errors=111`, `first AB divergence at half 9`.

The same structure repeats per address bit: `#ABH0` (`q254`) and `n_381` (`q93`) are a
cross-coupled pair clocked by `cclk` (943),

```
#ABH0 = cclk ? n_381       : (ADH/ABH ? ABH0_next : hold)   # en = ADH/ABH | cclk
n_381 = cclk ? #ABH0       : (n_1315 ? 1 : abh0 ? 0 : hold)
n_826 =        n_1315 ? 0  : (abh0   ? 1 : hold)             # no cclk term at all
# (quoted from gen/nl6502_synth_ff.v: q254, q93, q202)
# while cclk is high the two copy each other (the golden trace has them equal in all
# 80 records); while cclk is low they are driven from ABH / n_1315 / abh0
```

and `n_1315`/`abh0` complete the `ab8` drive. It is a **bistable**: a single wrong
transition locks it in the wrong self-consistent state, which is why the free-running errors of
that cluster are ~70/80 while teacher-forced they are 78/80:

```
pin everything except q93,q202,q254:  n_381:70  n_826:70  #ABH0:69  n_1315:69  abh0:69
```

and why moving the pair later in the half cycle fixes the whole cluster at once:

```
pair(q93,q202,q254) -> slot 3:  ab8 71->8  n_381 70->8  n_826 70->8  #ABH0 69->8
                                n_1315 69->8  abh0 69->8
```

So: **the first AB bit (half 7, `ab8`) is a capture-phase defect, not charge.** The
`ab0..ab5` bits that go wrong in the same half are downstream of `#ABL0..5` (slot 2),
which latch the ALU result — i.e. downstream of the 2a charge divergence plus the ALU
chain (`isolate: PIN=all,!ab leaves ab0..ab5 correct in every half`).

### 2c. Why the bus sticks at `$FFFF`

The AB precharge pairs are bistable; once tripped they stay tripped. The model trips
them at half 7 (`#ABH0`/`n_381`/`n_826` all first differ there), the pads follow
(`ab6` at 9, `ab13/11/12/14` at 13, `ab7/10/15` at 17), and by half 14 all 16 bits are
stuck at 1 — the "sits at `$FFFF` from half 14" in the report is the *consequence* of
the half-7 phase error, not a separate defect.

### 2d. What is *not* wrong

* not a frozen dynamic node: the 10 in-loop dynamic nodes (248, 534, 741, 801, 898,
  1068, 1201, 1263, 1331, 1698) are not on the half-2/7 frontier, and node 248 tracks
  `rdy` (`analyze_ab_first.py` frontier has none of them), consistent with the
  committed dynamic-node fix;
* not RDY: `rdy` = 1 in all 80 golden records, and pinning `rdy` changes nothing;
* not a missing equation term: `other = 0` in the mechanism classification, and with
  all 410 latches teacher-forced the whole 1527-node compare set is wrong only **42**
  times (0.03 %) — the equations are essentially right, the state is not.

---

## 3. Refits measured (old -> new), and the trades

Every variant below was generated into `/tmp` (`SLOT_CSV=… SEQ_OUT=… python3
gen_seq.py`) and measured on **both** rulers plus `ab_probe`:

```
python3 try_slot.py slot <group>=<slot>        # single experiment, prints all three
```

| variant | teacher-forced | free-running | nodes_with_errors | first AB half |
|---|---|---|---|---|
| **baseline (committed)** | **1878 (5.73 %)** | **15557** | **618** | **7** |
| `ADH`+`IDB` -> slot 3 | 1827 (5.57 %) | 15556 | 617 | **2** (ab9) — worse |
| `q60` (`ab8`) -> slot 3 | 1878 (5.73 %) | 15556 | 618 | 7 |
| `q93,q202,q254` -> slot 1 | 1878 | 15557 | 618 | 7 |
| `q93,q202,q254` -> slot 2 | 1884 | 15527 | 618 | 7 |
| `q93,q202,q254` -> slot 3 | 1884 (5.74 %) | **15092** | 618 | 7 |
| 7 AB pads + that pair -> slot 3 | 1884 | 15088 | 618 | 7 |
| 4-slot oracle refit of the whole table | 1868 (5.70 %) | **15649** | 618 | 7 |
| `DOUBLE=1` (re-commit slots 1..3) | 1878 | 15557 | 618 | 7 |
| second pass over slot 0 (ripple) | 2328 (7.10 %) | 16205 | 643 | 2 |

Reading:

1. **The slot table is already at its oracle.** Re-running `fit_slot.py` with the
   current model and `SEQ_MODE=4, NSLOT=4` gives `all-in-slot-0 92.99 %`,
   `slot-2 94.14 %`, `slot-3 93.87 %`, fitted mix 94.54 % oracle — the committed mix
   gives 94.27 % (1878). Only **4 of 410** latches want a different slot and are
   strictly better (`ABH1 +4`, `ABH6 +4`, `s3 +1`, `s5 +1`). Per-latch rows for the
   address latches (`/tmp/latch_slot_matrix.csv`, `slot0/1/2/3` over 80 records):
   `adh6 66/66/66/66`, `idb0 39/39/39/36`, `ab8 78/78/78/78`, `n_381 78/78/78/78`,
   `#ABH0 78/78/72/72`, `#ABL0 49/49/64/64` — the address latches have **no slot
   preference at all** for this fit, which is why a global refit cannot fix them.
   Caveat on the instrument: `fit_slot.py` evaluates slot *s* in a world where **all**
   410 latches use slot *s*, so it measures a global schedule, not one latch's
   preference; the decisive test for a latch is the targeted `try_slot.py` variant
   below (which is why the pair move in point 3 can win 465 samples even though the
   matrix shows no per-latch preference).
2. **The 4-slot oracle refit trades**: −10 teacher-forced but **+92 free-running**
   (15557 -> 15649). Rejected: it makes a yardstick worse.
3. **The only free-running win is a phase move of the AB precharge pair**
   (`q93,q202,q254` -> slot 3): −465 free-running node samples (3.0 % of the residual,
   `ab8`/`n_381`/`n_826`/`#ABH0`/`n_1315`/`abh0` from ~70 to 8 each) at the price of
   **+6 teacher-forced** state bits (1878 -> 1884). It also does *not* move the first
   AB divergence off half 7, because `ab0..ab5` are still fed by `#ABL0..5`, which is
   fed by the 2a charge divergence. Under the project gate ("a fix must not make either
   yardstick worse") it is **not applied**; the trade is exactly +6 state bits for
   −465 node samples.
4. `DOUBLE=1` is a no-op for slot 0 (the generator only doubles slots 1..3), and an
   explicit second pass over slot 0 is much worse (2328 / 16205) — the simultaneous
   capture of a slot *is* the clock edge and must stay simultaneous.
5. `q60 -> slot 3` is technically compliant (1878 / 15556, i.e. −1 free, +0 forced) but
   worth 1 node sample out of 15557 and it leaves the first AB divergence at half 7, so
   it is reported, not applied.

---

## 4. RDY sweep — skipped

Per the instruction, the ten-trace sweep is only re-run if the AB no longer diverges
before the first stall. It still does: first AB divergence **half 7**, earliest stall in
the nine stall traces **half 16** (`out/trace_rdy_s7_phi1_fetch.sum`:
`stall_half=16`; the others are 17, 20, 21, 21, 26, 27, 34, 35), and the base trace has
`stall_half=-1` (no stall at all). The sweep would measure RDY behaviour behind a bus
that is already `$FFFF` — **sweep skipped, precondition not met**.

---

## 5. How much of the 15557 lives where (L1 accounting)

Attribution by teacher-forcing one block at a time back to the trace
(`PIN=<group> python3 ab_probe.py`; a pinned latch's own capture is replaced by the
golden bit, everything else runs free). Errors are counted over the same 1527 compare
nodes, `h = 1..80`:

| pinned to the trace | errors | delta | nodes_with_errors |
|---|---|---|---|
| nothing (baseline) | 15557 | – | 618 |
| `idb` (8) | 13698 | −1859 | 563 |
| `sb` (7) | 14139 | −1418 | 579 |
| **`idb`+`sb` (the charge bus)** | **12599** | **−2958 (19.0 %)** | 527 |
| `pcl` (8) | 14684 | −873 | 591 |
| `adl` (8) | 15009 | −548 | 611 |
| `adh` (8) | 15158 | −399 | 609 |
| `pch` (8) | 15263 | −271 | 603 |
| all 54 bus latches (adh,adl,pcl,pch,idb,sb) | 11019 | −4538 (29.2 %) | 457 |
| + the 7 AB pad latches | 9742 | −5815 (37.4 %) | 429 |
| the 356 unnamed latches | 3765 | −11792 | 190 |
| everything (410) | **42** | −15515 | 18 |

Per-node ownership of the 15557 (same run, `out/ab_probe.txt`):

| node group | errors |
|---|---|
| `ab0..15` pads | 866 |
| `abh*`/`abl*` buffers | 866 |
| AB drive pairs (`n_381`, `n_826`, `#ABH0`, `n_1315`, `n_524`, `n_1195`, `n_1100`) | 454 |
| `idb0..7` | 301 |
| `pcl`/`pch` | 260 |
| `adh`/`adl` | 254 |
| `sb0..7` | 238 |
| everything else | 12318 |

So the address-bus block itself owns **2186** samples (14.0 %) and, through the memory
model (a wrong address reads the wrong byte), pinning just the 7 AB pad latches removes
**1278** errors.

### What the L1 residual would have to compute

For the `idb`/`sb` block (and the AB precharge pairs), the missing physics is *not* a
boolean term that was dropped — `other = 0` in the miss classification. What a residual
would have to compute is:

1. **the node's own retained charge** — the level from the previous sub-phase, used
   whenever no gate is *effectively* open, which the extracted `en` cannot express
   (`idb*`: `en` is high in 80/80 halves; the `hold` branch of
   `en ? (~dn & up) : q` is unreachable because `en ⇒ up xor dn`);
2. **the order of the gates inside a half cycle** — `adh6` at record 1 has both
   `DL/ADH` and `ADHPCH` open in the same snapshot with data 0, and the golden value is
   the precharge level of the *next* half: the level is decided by which gate is open
   when, i.e. a second sample point per half cycle;
3. **charge ratio when a precharge and a driver are both active** — the model gives the
   driver priority (`~dn & up`), the netlist gives it to whichever has the stronger
   path. 160 `dn-lost` and 160 `up-lost` misses on `idb0..7`, a coin flip, is exactly
   what that looks like.

That is SPEC.md §7.1's L1 ("continuous-time charge, sub-phase events") and §7.3's
floor of the one-commit-per-half-cycle abstraction. It is **not** a slot, a missing
equation, or a frozen dynamic node.

---

## 6. Verdict

**The first divergence of the model (half 2, node 13 `adh6`, latch `q4`, slot 0,
together with all eight `idb` bits at slot 0) is L1 and out of scope.** The extracted
`en/dn/up` for those latches is complete (`other = 0`), no capture slot reproduces the
golden next state (`adh6` 66/80 in *every* slot, `idb0` 39/39/39/36), the four
candidate rules are provably equivalent on the extracted signals, and the golden level
follows neither the drive nor a hold. 19 % of the 15557 errors sit behind the
`idb`+`sb` charge bus alone, 29 % behind the 54 bus latches.

**The address bus itself is a generator defect, not L1 — but no compliant fix exists
yet.** The first AB bit (half 7, `ab8`) is one half cycle late because a pseudo-latch
(`ab8`, `en`=1 in 80/80 halves) is committed in the same slot as its two drivers, and
within a slot the group is emitted from one snapshot; proved by isolating it
(`PIN=all,!ab` leaves `ab8` as the only wrong bit at half 7) and by fixing it with a
slot move. The rest of the bus is downstream of the bistable `#ABH`/`n_381`/`n_826`
precharge pair, which locks into the wrong self-consistent state after one wrong transition and
drags the pads to `$FFFF` from half 14. Moving that pair later in the half cycle fixes
the whole cluster (70 -> 8 errors each) and takes the free-running ruler from 15557 to
15092, but costs +6 teacher-forced state bits (1878 -> 1884), so under the project gate
it is rejected, and it still does not move the first AB divergence off half 7 because
`ab0..ab5` come from `#ABL0..5`, which ride on the L1 charge divergence.

Net: **no change committed.** The 5.73 % / 15557 residual is dominated by L1; the
address path adds one real generator defect worth ~465 free-running samples but which
the teacher-forced ruler refuses to pay for. Anything better needs a second sample
point per half cycle (a phase-aware latch or an explicit charge level), which is L1 by
definition and out of scope for `FEAT=`-style generator work.

---

## 7. Reproduce

```bash
cd ~/6503/work
python3 ab_probe.py                    # 15557 / 618, first AB half 7
python3 analyze_ab_first.py            # the frontier + the table rows
python3 analyze_ab_mechanism.py        # miss classification per latch group
python3 analyze_latch_rule.py          # four rules, all identical on these signals
PIN=idb python3 ab_probe.py            # 13698   (charge-bus attribution)
PIN="all,!ab" python3 ab_probe.py      # 113     (AB pads isolated)
PIN=all python3 ab_probe.py            # 42      (equations alone)
python3 try_slot.py slot q93=3 q202=3 q254=3     # 1884 / 15092
SEQ_MODE=4 NSLOT=4 python3 fit_slot4.py          # 4-slot fit (-> /tmp/latch_slot_fit4.csv,
                                                 #    /tmp/latch_slot_matrix.csv)
```
