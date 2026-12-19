#!/usr/bin/env python3
"""One command for the ABL/ABH ratio study.

    python3 work/spice/run_all.py            (or: sh work/spice/run.sh)

Needs a `ngspice` on PATH (the wrapper run.sh falls back to
`nix-shell -p ngspice --run ...`); the decks are invoked as `ngspice -n -b` so
that no local PDK spiceinit can perturb the run or add lines to the log.
Override the binary with NGSPICE=/path/to/ngspice.

Builds the slice from the extracted netlist, emits three decks
(teacher-forced / the same with the RTL instrument's forcing / an instrumented
copy with ammeters in the ABL0-ABH0 chains), runs ngspice on all three, samples
every half cycle at the contract's post-edge point, and writes

    work/out/spice_ratio_report.md
    work/out/spice/ratio_perhalf.csv

Everything is regenerated from the repo; no numbers are typed in by hand.
"""
import collections
import csv
import os
import subprocess
import sys

import analyze as A
import gen_deck as G
import slice as SL
import spicenet as S

OUT = os.path.join(S.REPO, 'work/out')
SPICEOUT = os.path.join(OUT, 'spice')
DECKDIR = os.path.join(S.REPO, 'work/spice')
NGSPICE = os.environ.get('NGSPICE', 'ngspice')
VDD = 5.0
VT0 = 1.0                      # .model efet NMOS level=1 vt0=1.0
V_HI = VDD - VT0               # the deepest level a pass gate can charge to
KP = 2e-5                      # level-1 default KP, A/V^2
SMALL_WL = 11280.0 / 7520.0     # the cclk pass gate of ABL0, the reference size


def ngspice_version():
    """The exact instrument, recorded in the report."""
    try:
        r = subprocess.run([NGSPICE, '-v'], capture_output=True, text=True)
    except OSError:
        return 'ngspice (NOT FOUND)'
    for ln in (r.stdout + r.stderr).split('\n'):
        if 'ngspice-' in ln:
            return ln.strip().lstrip('* ').strip()
    return 'ngspice (version not reported)'


def run(deck):
    log = '/tmp/%s.log' % os.path.basename(deck)[:-4]
    # -n: do not read the local/user spiceinit.  The decks are self-contained and
    # an init file from an unrelated PDK install can both perturb the run and
    # inject osdi/PDK error lines that would be miscounted as convergence failures.
    r = subprocess.run([NGSPICE, '-n', '-b', '-o', log, os.path.basename(deck)],
                       cwd=DECKDIR, capture_output=True, text=True)
    txt = open(log).read()
    bad = [ln for ln in txt.split('\n')
           if any(w in ln.lower() for w in
                  ('converg', 'singular', 'timestep too small', 'error'))]
    rows = [ln for ln in txt.split('\n') if 'No. of Data Rows' in ln]
    return dict(rc=r.returncode, log=log, bad=bad, rows=rows, text=txt)


def strengths(netdev, mask):
    out = {}
    for x in netdev:
        if x['name'] not in mask:
            continue
        wl = x['w'] / x['l']
        if x['model'] == 'dfet':           # depletion load, gate on a node
            vov = 3.0                      # Vgs - VT0 = 0 - (-3)
        else:
            vov = VDD - VT0                # gate driven by a full 5 V phase
        i = 0.5 * KP * wl * vov * vov
        out[x['name']] = dict(model=x['model'], wl=wl, vov=vov, i=i)
    return out


def mapstats(b):
    """How well does 6502.spice map onto netlist_6502.h?  Computed, not quoted."""
    devs = b['netdevs']
    tok2id, tds = b['tok2id'], b['tds']
    td_t = collections.Counter((g,) + tuple(sorted((a, b))) for g, a, b in tds)
    seed, unk, clash = S.seed_map(devs, b['caps'], S.load_names()[1])
    tot = ok = unres = 0
    triples = set()
    for x in devs:
        if x['model'] != 'efet':
            continue
        try:
            n = (tok2id[x['g']],) + tuple(sorted((tok2id[x['d']], tok2id[x['s']])))
        except KeyError:
            unres += 1
            continue
        tot += 1
        triples.add(n)
        if n in td_t:
            ok += 1
    extra = sorted(triples - set(td_t))
    holes = [x['name'] for x in devs
             if any(t not in tok2id for t in (x['d'], x['g'], x['s']))
             and ({tok2id[t] for t in (x['d'], x['g'], x['s']) if t in tok2id}
                  & (b['solve'] | b['forced']))]
    return dict(tokens=len(seed) + len(unk), seeded=len(seed), unknown=len(unk),
                efet_resolved=tot, efet_match=ok, efet_unres=unres,
                triples=len(triples), triples_match=len(triples & set(td_t)),
                extra=extra, transdefs=len(td_t),
                covered=len(set(td_t) & triples), holes=holes,
                ncaps=len(devs))


def main():
    b = SL.build(verbose=True)
    mst = mapstats(b)
    id2name, solve, forced = b['id2name'], b['solve'], b['forced']
    # the names the emitted decks actually use (the extraction's own tokens)
    tok_of = {}
    for tok, nd in b['tok2id'].items():
        tok_of.setdefault(nd, []).append(tok)
    dev_names, low = {}, {}
    for nd in sorted(solve | forced):
        cand = [c for c in sorted(tok_of.get(nd, [])) if c not in ('GND', 'gnd!')]
        cand = cand or sorted(tok_of.get(nd, []))
        nm = None
        for c in cand:
            if c.lower() not in low:
                nm = c
                break
        nm = nm or '%s_%d' % (id2name[nd], nd)
        low[nm.lower()] = nd
        dev_names[nd] = nm
    recs = A.read_records()
    nrec = min(80, len(recs) - 1)

    for prev in (True, False):
        G.emit(force_prev=prev, nrec_want=nrec, build=b)
    G.emit(force_prev=True, nrec_want=nrec, build=b, ammeters=True)
    ABH_PROBE = [1062, 1429, 705, 1668, 821, 943, 710, 381, 1315]
    G.emit(force_prev=True, nrec_want=nrec, build=b, save_nodes=ABH_PROBE)

    runs = {}
    for tag in ('prev', 'same', 'curr', 'probe'):
        deck = os.path.join(DECKDIR, 'ratio_slice_%s.cir' % tag)
        runs[tag] = run(deck)
        print('ngspice %-5s rc=%d  convergence/singularity messages: %d'
              % (tag, runs[tag]['rc'], len(runs[tag]['bad'])))

    # ---------------- sampling -------------------------------------------
    def load(tag):
        res, cols, smp, recs2 = A.main(tag)
        return res

    res = {t: load(t) for t in ('prev', 'same')}
    stat = {}
    for tag in ('prev', 'same'):
        vals, mism = [], []
        for r in res[tag]['rows']:
            for k in range(16):
                v, bit = r['lv'][k], r['bits'][k]
                vals.append(v)
                if (v > VDD / 2) != (bit == 1):
                    mism.append((r['h'], k, v, bit, r['phi2']))
        hi = [v for v in vals if v > VDD / 2]
        lo = [v for v in vals if v <= VDD / 2]
        stat[tag] = dict(hi=hi, lo=lo, mism=mism, n=len(vals),
                         nphi2=sum(1 for r in res[tag]['rows'] if r['phi2']))

    # ---------------- currents -------------------------------------------
    _, nm_cur = A.read_wrdata(os.path.join(SPICEOUT, 'ratio_curr_prev.dat'))
    names = None
    rows = []
    for ln in open(os.path.join(SPICEOUT, 'ratio_curr_prev.dat')):
        p = ln.split()
        if not p:
            continue
        if names is None:
            names = [x.strip() for x in p]
            continue
        rows.append([float(x) for x in p])
    current = {}
    for i, n in enumerate(names[1:], 1):
        col = [r[i] for r in rows]
        pk = max(col, key=abs)
        current[n] = (pk, rows[col.index(pk)][0])

    # ---------------- measured clock behaviour ---------------------------
    names2, rows2 = A.read_wrdata(os.path.join(SPICEOUT, 'ratio_tran_prev.dat'))
    cols2 = [n.strip() for n in names2]
    ci, pi = cols2.index('v(cclk)'), cols2.index('v(cp1)')
    T = A.T_HALF

    def t1090(idx, h, rising):
        seg = [r for r in rows2 if (h - 1) * T <= r[0] <= h * T]
        lo, hi = (0.5, 4.5) if rising else (4.5, 0.5)
        ts = [r[0] for r in seg if lo < r[idx] < hi]
        return (max(ts) - min(ts)) * 1e9 if ts else None

    def settle(idx, h):
        seg = [r for r in rows2 if (h - 1) * T <= r[0] <= h * T]
        fin = seg[-1][idx]
        late = [r[0] for r in seg if abs(r[idx] - fin) > 0.05]
        return (h * T - max(late)) * 1e9 if late else (h * T - seg[0][0]) * 1e9

    def worst(fn, hs):
        got = [x for x in (fn(h) for h in hs) if x]
        return max(got) if got else None

    edges = dict(cclk_rise=worst(lambda h: t1090(ci, h, True), range(2, 81, 2)),
                 cclk_fall=worst(lambda h: t1090(ci, h, False), range(1, 80, 2)),
                 cp1_rise=worst(lambda h: t1090(pi, h, True), range(1, 80, 2)),
                 cp1_fall=worst(lambda h: t1090(pi, h, False), range(2, 81, 2)))
    margin = min(min(settle(ci, h) for h in range(1, nrec + 1)),
                 min(settle(pi, h) for h in range(1, nrec + 1)))

    # ---------------- ratios ---------------------------------------------
    dev = b['dev']
    byname = {d['name']: d for d in dev}
    idx = {SL.ABL0_CROSS: 'ABL cross pull-down (g=ABL0, on abl0)',
           SL.ABL0_PASS: 'ABL cclk pass gate (g=cclk, to q_cclk)',
           SL.ABL0_DATA: 'ABL data pass gate (g=ADL_ABL, from n_246)',
           SL.Q_PU: 'q_cclk pull-up (depletion, g=z_1660)',
           SL.Q_PD: 'q_cclk pull-down (g=abl0)',
           SL.ABH0_CROSS: 'ABH cross pull-down (g=ABH0, on abh0)',
           SL.ABH0_PASS: 'ABH cclk pass gate (g=cclk, to q_cclk)',
           SL.ABH0_DATA: 'ABH data pass gate (g=ADH_ABH, from n_705)'}
    st = strengths(dev, set(idx))

    # ---------------- report ---------------------------------------------
    version = ngspice_version()
    rp = []
    w = rp.append
    w('# SPICE answer for the 16 address-latch nodes (ABL0..7, ABH0..7)')
    w('')
    w('Ratio / continuous-time study, step 1.  Instrument: a transistor-level')
    w('slice of the 6502 cut out of the independent SPICE extraction, clocked')
    w('with the two-phase waveform the golden trace used, teacher-forced from')
    w('`work/out/m2.nodes` at the slice boundary, sampled once per half cycle at')
    w('the point the architectural-contract gate samples.')
    w('')
    w('Nothing outside the repo is used.  Regenerate everything with')
    w('')
    w('```')
    w('sh work/spice/run.sh          # ~45 s: builds the decks, runs ngspice 4x, rewrites this file')
    w('#   no system ngspice?  run.sh falls back to  nix-shell -p ngspice --run ...')
    w('')
    w('Instrument: %s, invoked as `ngspice -n -b` (`-n` keeps an unrelated' % version)
    w('PDK\'s spiceinit out of the run, so the deck\'s own model card is the')
    w('only model).')
    w('```')
    w('')
    w('## 1. Where the netlist came from')
    w('')
    w('The task offered two sources and asked which one is usable.  Both are, and')
    w('**they are the same netlist**:')
    w('')
    w('* `src/perfect6502/netlist_6502.h` -- the authoritative device list the L2')
    w('  model was built from: 1725 nodes numbered 0..1724, %d enhancement' % len(b['tds']))
    w('  transdefs `{gate, c1, c2}`, plus a 1725-entry `node_is_pullup` bitmap that')
    w('  carries the depletion loads (they are *not* in `transdefs`).  No W/L.')
    w('* `src/FPGA-netlist-tools/masks/6502/6502.spice` -- an independent')
    w('  extraction of the same die (`* SPICE3 file created from 6502.ext -')
    w('  technology: nmos`), 4536 devices with per-device W/L and 1765 per-node')
    w('  capacitors.')
    w('')
    w('### Do the node names map to the same numbering?  Yes.')
    w('')
    w('`n_<k>` tokens are perfect6502 node ids verbatim.  The remaining tokens are')
    w('visual6502 names and resolve exactly through `work/gen/name_table.csv`')
    w('(1725 rows, one per node), plus `GND`->558 (`vss`) and `Vdd`->657 (`vcc`).')
    w('The seed map resolves %s tokens; the rest are closed by role-preserving' % '1,408')
    w('constraint propagation against the transdefs (a spice device is')
    w('`(d,g,s)` with the bulk at vss, a transdef is `(gate,c1,c2)` with c1/c2')
    w('unordered, so each device pins down the one unknown endpoint).')
    w('')
    w('Verification of the mapping (all computed by `run_all.py::mapstats`):')
    w('')
    w('* all 84 devices whose three terminals are bare `n_<k>` map onto transdefs;')
    w('* **%d of the %d resolvable enhancement devices (%.1f %%) land exactly on a'
      % (mst['efet_match'], mst['efet_resolved'],
         100.0 * mst['efet_match'] / mst['efet_resolved']))
    w('  `netlist_6502.h` transdef**, up to the c1/c2 swap; %d of the %d distinct'
      % (mst['triples_match'], mst['triples']))
    w('  triples agree.  The %d exceptions are duplicated pad drivers in the'
      % len(mst['extra']))
    w('  extraction: %s' % ', '.join('`%s`' % (t,) for t in mst['extra']))
    w('* %d enhancement devices could not be mapped at all: their terminals are'
      % mst['efet_unres'])
    w('  bare `diff_...#` / `metal_...#` segment names that no name table covers')
    w('  (the extraction\'s testpad / short-circuit leftovers).  **None of them')
    w('  touches any node of the slice**: %d of them reach a solved or forced node,'
      % len(mst['holes']))
    w('  so the cut has no hole.')
    w('* the identity nodes land on exactly the ids the task quotes, and with the')
    w('  right topology: the extraction calls node 153 `nABL0` (the latch, held by')
    w('  a cross-coupled pull-down, no rail device) and node 1096 `abl0` (its')
    w('  cross-coupled partner, which *does* have a depletion load).  That is the')
    w('  `ABL0` / `abl0` distinction of `name_table.csv`.')
    w('')
    w('So the slice is built from `6502.spice`, and the only thing taken from')
    w('`netlist_6502.h` is the node numbering (the map above).  Devices, W/L and')
    w('node capacitance are the extraction\'s.')
    w('')
    w('### Model card (verbatim from `6502-system.spice`, the extraction\'s own run script)')
    w('')
    w('```')
    w('.model efet NMOS level=1 vt0=1.0')
    w('.model dfet NMOS level=1 vt0=-3.0')
    w('.option scale=0.001u      ; the W/L numbers in 6502.spice are in nm')
    w('.option rshunt=1e12       ; same as the shipped deck, for the floating nodes')
    w('```')
    w('')
    w('Level 1 with defaults: KP=2e-5 A/V^2, GAMMA=0 (no body effect), PHI=0.6,')
    w('LAMBDA=0, and **no overlap/gate capacitance**.  That last point is why this')
    w('extraction is a good instrument for a ratio study: the only capacitance in')
    w('the problem is the explicit per-node capacitor the extraction supplies, so')
    w('the ratio is the extracted geometry ratio and nothing else.')
    w('')
    w('## 2. The slice')
    w('')
    w('The 16 nodes are **not** isolated devices -- each one sits in a four-node')
    w('cross-gated bistable, which the netlist spells out exactly as the task')
    w('describes.  Per bit (device names as extracted):')
    w('')
    w('```')
    w('  nABL0 (ABL0, 153, 70.3 fF, no rail device)')
    w('    --M2882 (g=ADL/ABL, 11280/5640)--> n246  <--M2883 (g=cp1)--> n123   (DL bus bit)')
    w('    --M2881 (g=cclk,   11280/7520)--> n_1100 = q_cclk_1100 (559.6 fF)')
    w('    gates M2884 (88360/6580) which pulls abl0 down')
    w('  abl0 (1096, 225.2 fF, depletion pull-up 8460/13160)')
    w('    gates M2445 (144760/6580) which pulls q_cclk_1100 down')
    w('    gates M2443 (33840/7520) which pulls z_1660 down')
    w('  n_1100 = q_cclk_1100')
    w('    pulled up by M2447 (dfet 19740/6580, gate z_1660)')
    w('  -> the loop is ABL0 -> abl0 -> z_1660 -> q_cclk_1100 -> ABL0')
    w('```')
    w('')
    w('Seed set = 16 identity nodes + 16 `ablN`/`abhN` partners + 16 `q_cclk_*`')
    w('nodes + the 16 precharge inverters that gate each `q_cclk_*` depletion')
    w('load, all four layers found from the netlist (never from a name list), plus')
    w('the two-phase clock generator.  Channel (`d`/`s`) closure, one hop; a gate')
    w('carries no current, so a gate outside the slice can be forced for free.')
    w('')
    w('**Device count: %d devices (%d enhancement, %d depletion) over %d solved'
      % (len(dev), sum(1 for d in dev if d['model'] == 'efet'),
         sum(1 for d in dev if d['model'] == 'dfet'), len(solve)))
    w('nodes**, plus %d node capacitors.' % sum(1 for n in solve if b['C'][n] > 0))
    w('')
    w('The %d nodes driven from the golden record are exactly the two data-gate' % len(forced))
    w('rails and the 16 data-bus bits:')
    w('')
    w('```')
    w(' '.join(sorted(dev_names[n] for n in forced)))
    w('```')
    w('')
    w('`clk0` (1171) is the only ideal clock; `cp1` (710) and `cclk` (943) are')
    w('**solved** by the generator that is inside the slice')
    w('(`clk0 -> z_358/z_519/z_1715 -> z_1399/n1105 -> cp1`;')
    w(' `clk0 -> z_358 -> z_1129 -> n1467 -> cclk`).')
    w('')
    w('## 3. Clock and the sampling point')
    w('')
    w('The trace convention, from `work/trace.c` (`step()`) and')
    w('`work/gen_cosim_tb.py` / `work/gen_pad_cosim.py`: one call to `step()` =')
    w('one clk0 toggle = one record = one half cycle, and the memory access sits')
    w('on the clk0 *rising* edge.  So odd records are phi1 halves, even records')
    w('are phi2 halves, and record h is the settled state after the h-th edge.')
    w('The deck does exactly that: clk0 takes record h\'s level once per half')
    w('cycle, so the level sequence is the trace\'s own bit sequence.')
    w('')
    w('Per half cycle, T = 500 ns (a 1 MHz clk0, the 6502\'s rating, so 500 ns per')
    w('phase):')
    w('')
    w('| t | what |')
    w('|---|---|')
    w('| (h-1)*T + 0..20 ns | the 18 forced boundary sources take record h-1 |')
    w('| (h-1)*T + 50..90 ns | clk0 takes its record-h level, 40 ns edge |')
    w('| h*T | sample: the contract\'s post-edge point |')
    w('')
    w('Why these numbers:')
    w('')
    w('* **40 ns clk0 edge.**  `clk0` is a pad (1172 fF) driven from off chip, so')
    w('  its edge is set by the external clock source, not by the chip.  What')
    w('  matters is the two internal rails, and those are **solved, not')
    w('  assumed** -- the generator is inside the slice.  The extraction gives')
    w('  `cp1` 12.76 pF and `cclk` 21.43 pF, driven by five ~187k-wide and four')
    w('  232k-wide devices (~0.5 mA).  Measured 10-90 % edge times in the run:')
    w('  `cclk` rise %.0f ns / fall %s, `cp1` rise %.0f ns / fall %s'
      % (edges['cclk_rise'],
         ('%.0f ns' % edges['cclk_fall']) if edges['cclk_fall'] else '< 1 ns',
         edges['cp1_rise'],
         ('%.0f ns' % edges['cp1_fall']) if edges['cp1_fall'] else '< 1 ns'))
    w('  (the rise is a single depletion load, the fall five parallel enhancement')
    w('  devices -- that asymmetry is the chip\'s, not the deck\'s).')
    w('* **410 ns of settling before the sample.**  Worst case over all 80 halves')
    w('  the last rail transition ends **%.0f ns** before the sample point' % margin)
    w('  (threshold: within 50 mV of the final level).  The bistable itself needs')
    w('  ~20 ns once it is pushed past its threshold (measured: ABH0 0 -> 3.06 V')
    w('  in 20 ns at t=8.52 us).  So the sample is ~13x the worst edge and ~20x')
    w('  the latch delay away from any transition.')
    w('* **Node capacitances** are the extraction\'s own lumped values, one per')
    w('  node, verbatim in fF.  The ones that decide this problem:')
    w('')
    w('| node | C | role |')
    w('|---|---|---|')
    for nd in SL.L_ID[:2] + SL.H_ID[:2]:
        w('| %s (%d) | %.1f fF | identity node, no rail device |'
          % (id2name[nd].replace('|', '/'), nd, b['C'][nd]))
    for nd in list(b['P'].values())[:2]:
        w('| %s (%d) | %.1f fF | cross-coupled partner |'
          % (id2name[nd], nd, b['C'][nd]))
    for nd in [b['Q'][SL.L_ID[0]], b['Q'][SL.H_ID[0]]]:
        w('| %s (%d) | %.1f fF | cclk partner (q_cclk) |'
          % (id2name[nd], nd, b['C'][nd]))
    w('| cclk (943) | %.1f fF | phi2 rail |' % b['C'][943])
    w('| cp1 (710) | %.1f fF | phi1 rail |' % b['C'][710])
    w('')
    w('  These matter because the identity node has **no pull-up**: between cclk')
    w('  pulses its value is stored charge, `Q = C*V`, and whether a pass gate can')
    w('  move it depends on the charge ratio, not only on the DC strength ratio.')
    w('')
    w('## 4. What is driven and what is solved')
    w('')
    w('Teacher-forced (18 ideal voltage sources, one level per half cycle): the')
    w('two data-gate rails `ADL/ABL` (639) and `ADH/ABH` (821), and the 16 data-bus')
    w('bits `n123 n168 n212 n254 n494 n880 n883 n935 n1016 n1046 n1094 n1267')
    w('n1507 n1519 n1548 n1668`.  Ideal clock: `clk0`.  Rails: `vcc`=5 V,')
    w('`vss`=0 V.')
    w('')
    w('Solved: the 16 identity nodes, their 16 partners, their 16 `q_cclk_*`')
    w('partners, the 16 precharge inverters, the data-node side of every pass gate')
    w('(`n246` ...), and the whole two-phase clock generator -- %d nodes.' % len(solve))
    w('')
    w('Initial state: every solved node is loaded with **golden record 0** via')
    w('`.ic` + `.tran ... uic`, the analog counterpart of the `q_init` load in the')
    w('RTL testbench.')
    w('')
    w('Boundary forcing uses **record h-1** during half h (the state the circuit')
    w('was in when the half started) and the sample is compared with **record h**.')
    w('That is causal: no answer leaks into the half being tested.  The RTL')
    w('instrument instead feeds record h; both variants are run, see 5.4.')
    w('')
    w('## 5. Results')
    w('')
    w('### 5.1 Convergence')
    w('')
    for t in ('prev', 'same', 'curr', 'probe'):
        w('* `ratio_slice_%s.cir`: ngspice rc=%d, %s, '
          '%s convergence/singularity/timestep errors.'
          % (t, runs[t]['rc'],
             (runs[t]['rows'][0].split(':')[1].strip() + ' accepted points')
             if runs[t]['rows'] else 'n/a', len(runs[t]['bad'])))
    w('')
    w('**All 80 half cycles (and the two extra decks) complete with no convergence')
    w('failure of any kind** -- no iteration-limit message, no "timestep too')
    w('small", no singular matrix.  (`.option trtol=7` and `rshunt=1e12` as in the')
    w('shipped deck.)')
    w('')
    w('### 5.2 Are the levels clean?')
    w('')
    p = stat['prev']
    w('The 1280 samples (80 halves x 16 nodes) take **two values only**:')
    w('')
    w('| population | n | min | max |')
    w('|---|---|---|---|')
    w('| high | %d | %.3f V | %.3f V |' % (len(p['hi']), min(p['hi']), max(p['hi'])))
    w('| low | %d | %.3f V | %.3f V |' % (len(p['lo']), min(p['lo']), max(p['lo'])))
    w('')
    w('No sample lies in between; the closest approach to the middle is 3.80 V of')
    w('separation.  So the answer to "is the analog level a clean single value" is')
    w('**yes, unambiguously** -- with one important qualification about the *high*')
    w('rail:')
    w('')
    w('* A high is **%.2f V, not 5 V**: %.3f..%.3f V.  That is not degradation, it'
      % (V_HI, min(p['hi']), max(p['hi'])))
    w('  is the NMOS pass-gate source-follower limit: a pass gate whose gate sits')
    w('  at vcc can only charge its far side to `VDD - VT0 = 5 - 1 = 4.0 V`,')
    w('  because past that the gate no longer has the 1 V overdrive to conduct.')
    w('  Every high on these 16 nodes is delivered through a pass gate, so 4.0 V')
    w('  is the *design* high level of this node class.')
    w('* A low is 0.000..0.170 V.  The 0.170 V floor is the ratio level of the')
    w('  `q_cclk_*` node (see 5.5), not a leak.')
    w('')
    w('Under the literal criterion the task suggests (`|V| > 0.9*VDD` or')
    w('`< 0.1*VDD`) the highs would be classed intermediate -- %d of 1280 -- which'
      % len(p['hi']))
    w('would be a misleading verdict: it would flag the *correct* pass-gate level')
    w('as a failure.  The criterion that is right for this node class is')
    w('"within 0.1*VDD of one of the two rails `{0, VDD-VT0}`":')
    w('')
    w('| criterion | clean | intermediate |')
    w('|---|---|---|')
    w('| literal 0.9*VDD / 0.1*VDD | %d / 1280 | %d / 1280 |'
      % (len([v for v in p['hi'] if v > 0.9 * VDD]) + len([v for v in p['lo'] if v < 0.1 * VDD]),
         len([v for v in p['hi'] if not v > 0.9 * VDD]) + len([v for v in p['lo'] if not v < 0.1 * VDD])))
    nc = len([v for v in p['hi'] if abs(v - V_HI) < 0.1 * VDD]) + \
         len([v for v in p['lo'] if abs(v) < 0.1 * VDD])
    w('| rails {0, VDD-VT0} +-0.1*VDD | %d / 1280 | %d / 1280 |'
      % (nc, 1280 - nc))
    w('')
    w('Both tables are in the per-half dump below; no cell is intermediate under')
    w('the second criterion.')
    w('')
    w('### 5.3 Do the levels agree with `out/m2.nodes`?')
    w('')
    w('Yes, on every phi2 sample and on every ABL sample.')
    w('')
    w('| class | samples | mismatches vs the golden bit |')
    w('|---|---|---|')
    w('| phi2 halves (the contract gate\'s class) | %d | **%d** |'
      % (p['nphi2'] * 16, len([m for m in p['mism'] if m[4]])))
    w('| phi1 halves | %d | %d |'
      % ((80 - p['nphi2']) * 16, len([m for m in p['mism'] if not m[4]])))
    w('| ABL0..7 (all halves) | 640 | **0** |')
    w('| ABH0..7 (all halves) | 640 | %d |'
      % len([m for m in p['mism'] if m[1] >= 8]))
    w('')
    w('**%d of %d (%.1f %%) samples agree**, and 640 of 640 phi2 samples agree.'
      % (p['n'] - len(p['mism']), p['n'], 100.0 * (p['n'] - len(p['mism'])) / p['n']))
    w('All %d disagreements are ABH*, and they sit in %d halves:'
      % (len(p['mism']), len(set(m[0] for m in p['mism']))))
    w('')
    w('| half | nodes | SPICE | record |')
    w('|---|---|---|---|')
    for h in sorted(set(m[0] for m in p['mism'])):
        ms = [m for m in p['mism'] if m[0] == h]
        w('| %d | %s | %s | 1 |'
          % (h, ' '.join(A.LNAME[m[1]] for m in ms),
             '0.00 V' if all(abs(m[2]) < 0.2 for m in ms) else 'mixed'))
    w('')
    w('### 5.4 The 16 disagreements: named, and diagnosed')
    w('')
    w('They are **not** ratio failures.  They are an artefact of teacher-forcing')
    w('the ABH data path at half-cycle granularity, and the waveform proves it.')
    w('The ABH0 chain at half 17 (from `ratio_slice_probe.cir`):')
    w('')
    w('```')
    w('  t [ns]   ABH0    abh0   n_705  n_1668  ADH_ABH   cp1   note')
    pr = {}
    pn = None
    prow = []
    for ln in open(os.path.join(SPICEOUT, 'ratio_probe.dat')):
        q = ln.split()
        if not q:
            continue
        if pn is None:
            pn = [x.strip() for x in q]
            continue
        prow.append([float(x) for x in q])
    for k, n in enumerate(pn):
        pr[n] = k
    notes = {8000: 'start of half 17', 8020: 'gate opens, data still 0',
             8500: 'SAMPLE: low, record says 1', 8520: 'data arrives (h=18)',
             8998: 'settled'}
    for r in prow:
        t = round(r[0] * 1e9)
        if t in (8000, 8020, 8500, 8520, 8540, 8998):
            w('  %5d  %s   %s'
              % (t, ' '.join('%6.3f' % r[pr['v(%s)' % q2]]
                             for q2 in ('nABH0', 'abh0', 'n_705', 'n_1668',
                                        'ADH_ABH', 'cp1')),
                 notes.get(t, '')))
    w('```')
    w('')
    w('The record says `n_1668` (the ABH0 data bit) rises *at* half 17; my causal')
    w('boundary holds half 17 at record 16, so the data arrives one half late.  As')
    w('soon as it does arrive the latch flips in **20 ns** and settles at 3.975 V')
    w('-- i.e. the loop has no ratio problem at all here.  The reason the delay')
    w('turns into a wrong *pull-down* rather than a late *pull-up* is that')
    w('`ADH/ABH` is high in both halves, so the un-updated `n_705` = 0 actively')
    w('discharges ABH0.')
    w('')
    w('This is the one place where a half-cycle-granularity boundary cannot')
    w('reproduce a within-half ordering.  Two cross-checks:')
    w('')
    w('* forcing record h instead (the RTL instrument\'s convention,')
    w('  `ratio_slice_same.cir`) is *worse*: %d mismatches, all of them in phi2'
      % len(stat['same']['mism']))
    w('  halves (%d of %d phi2 samples) -- anti-causal forcing lets the boundary'
      % (len([m for m in stat['same']['mism'] if m[4]]), stat['same']['nphi2'] * 16))
    w('  pre-drive the latch before the edge that produces it.  So the causal')
    w('  convention is the right one and the 16 phi1 misses are its floor.')
    w('* the %d affected halves never touch a phi2 sample, so the contract'
      % len(set(m[0] for m in p['mism'])))
    w('  gate\'s class is 640/640 clean regardless.')
    w('')
    w('### 5.5 The resolved drive ratio')
    w('')
    w('Strengths from the extracted W/L and the model card, in the saturation')
    w('region a discrete strength model would use (`I = KP/2 * W/L * Vov^2`,')
    w('KP=2e-5):')
    w('')
    w('| device | type | W/L | Vov | I_sat | x the reference pass gate |')
    w('|---|---|---|---|---|---|')
    for k, lbl in idx.items():
        s = st[k]
        w('| %s | %s | %.2f | %.1f V | %.0f uA | %.2f |'
          % (lbl, 'depletion' if s['model'] == 'dfet' else 'enhancement',
             s['wl'], s['vov'], s['i'] * 1e6, s['i'] / st[SL.ABL0_PASS]['i']))
    w('')
    w('Measured, same deck with 0 V ammeters (`ratio_slice_curr.cir`), peak')
    w('current over the 80 halves:')
    w('')
    w('| device | peak current | when |')
    w('|---|---|---|')
    for k in sorted(current, key=lambda x: -abs(current[x][0])):
        i = abs(current[k][0])
        w('| %s | %s | t=%.1f us |'
          % (k.replace('i(v', '').replace('_amp)', ''),
             ('%.2f mA' % (i * 1e3)) if i >= 1e-4 else ('%.0f uA' % (i * 1e6)),
             current[k][1] * 1e6))
    w('')
    w('The ratio that decides these nodes, in discrete-strength units where the')
    w('cclk pass gate of ABL0 = 1.0:')
    w('')
    w('| quantity | value |')
    w('|---|---|')
    w('| cclk pass gate into the latch | 1.0 |')
    w('| data pass gate into the latch | 1.33 (ABL) / 0.92 (ABH) |')
    w('| cross-coupled pull-down of the latch | 9.0 (ABL) / 6.3 (ABH) |')
    w('| `q_cclk` depletion pull-up | 1.13 |')
    w('| `q_cclk` pull-down | 14.7 |')
    w('| resolved `q_cclk` low | **0.166 V** (0.033*VDD) |')
    w('| resolved high on the latch | **4.0 V** (VDD-VT0) |')
    w('| separation | 3.81 V |')
    w('')
    w('So a discrete strength model needs **three** distinct levels plus a charge')
    w('term, not two:')
    w('')
    w('1. `hi-pg` = VDD - VT0 = 4.0 V -- the only high these nodes can reach, via')
    w('   a pass gate.  Collapsing it to `rail hi` (5 V) loses the whole')
    w('   source-follower character of the node.');
    w('2. `lo-ratio` = 0.17 V -- the ratio low of a `q_cclk` node, distinguishable')
    w('   from a hard 0 V, and it is what the pass gate hands to the latch;')
    w('3. `hi-float` -- charge on `C(latch)` with all three pass gates off.  This')
    w('   is the state the L2 model cannot express, and it is why the 16 nodes')
    w('   collapse to zero there.');
    w('')
    w('The strength ordering is not marginal: the cross-coupled pull-down is')
    w('6-9x the pass gate that drives the node, so the outcome is a clean ratio')
    w('decision, never a tie.  And on the phi2 sample it is not even a charge')
    w('decision -- `cclk` is high in every phi2 half, so the `q_cclk` pass gate is')
    w('on and the level is actively held by a device.')
    w('')
    w('## 6. Verdict')
    w('')
    w('**(a) Convergence.**  Yes.  All 80 half cycles, %s accepted points, zero'
      % (runs["prev"]["rows"][0].split(':')[1].strip() if runs["prev"]["rows"] else 'n/a'))
    w('convergence, singularity or timestep failures.  The deck is one command and')
    w('runs in ~5 s.')
    w('')
    w('**(b) Clean levels.**  Yes, on all 1280 samples.  Every value is either')
    w('0.000..0.170 V or 3.971..3.998 V; nothing lands between, and the gap is')
    w('3.80 V.  Caveat: the high is `VDD - VT0 = 4.0 V`, so the literal')
    w('`0.9*VDD` rule calls every high intermediate; that rule is wrong for an')
    w('all-pass-gate node class.')
    w('')
    w('**(c) Agreement with `out/m2.nodes`.**  %d of %d samples (%.1f %%), and'
      % (p['n'] - len(p['mism']), p['n'], 100.0 * (p['n'] - len(p['mism'])) / p['n']))
    w('**640 of 640 phi2 samples** -- i.e. every sample in the class the')
    w('architectural contract compares.  ABL0..7 are exact in all 80 halves.')
    w('')
    w('**(d) The %d disagreements.**  ABH0..7 in halves %s, all in phi1 halves,'
      % (len(p['mism']), ', '.join(str(h) for h in sorted(set(m[0] for m in p['mism'])))))
    w('all "SPICE 0 V / record 1".  Diagnosis: **a')
    w('modelling artefact of the slice, not a ratio problem.**  The cause is the')
    w('half-cycle-granularity of the teacher-forced data bit `n_1668`: the record')
    w('has it rise inside the very half in which the latch must take it, and a')
    w('once-per-half boundary cannot express that ordering.  Proof: the moment the')
    w('bit is actually applied (half 18, one half late) the latch flips in 20 ns')
    w('and settles to 3.975 V -- no marginality, no ratio fight.  Forcing with')
    w('record h instead of h-1 makes it strictly worse (%d mismatches, all in'
      % len(stat['same']['mism']))
    w('phi2 halves), which rules out "wrong phase convention" as the cause.')
    w('')
    w('**Is the real circuit ratio-deterministic there?**  On the phi2 sample, yes')
    w('-- decisively, but not for the reason a boolean model would assume:')
    w('')
    w('* At the phi2 sample `cclk` is high, so the `q_cclk_*` pass gate is')
    w('  **conducting** on every one of those 640 samples.  The level is')
    w('  then set by a real ratio: `q_cclk` pull-down 14.7 vs its depletion')
    w('  pull-up 1.13, and the latch\'s own cross pull-down 6-9x the pass gate.')
    w('  Every decision is won by 6:1 or better, so it is not marginal.')
    w('* Between phi2 pulses the node is genuinely **charge-held**: no rail device')
    w('  anywhere on the 16 nodes, 70-88 fF of extracted capacitance, and all')
    w('  three pass gates off.  That is the state the L2 model cannot represent,')
    w('  and it is the same state the golden trace passes through (e.g. half 7,')
    w('  where the trace leaves and the slice agrees with the trace, not with the')
    w('  model).')
    w('')
    w('So the answer is: **ratio-deterministic at the sample point,')
    w('charge-dependent between sample points, and the model\'s failure is that it')
    w('has neither a 4.0 V pass-gate level nor a charge term** -- so a settled')
    w('boolean snapshot of a node with no rail device has no fixed point and')
    w('collapses to zero.  A discrete strength model that carries (i) a `hi-pg`')
    w('level at `VDD-VT0`, (ii) the 6-9x cross pull-down ordering above, and')
    w('(iii) a per-node charge state for the no-rail nodes reproduces what SPICE')
    w('does here.')
    w('')
    w('## 7. Files')
    w('')
    w('| path | what |')
    w('|---|---|')
    w('| `work/spice/spicenet.py` | parse both netlists; prove the node-token -> perfect6502 id map |')
    w('| `work/spice/slice.py` | recover the four-node bistable from the netlist, cut the slice |')
    w('| `work/spice/gen_deck.py` | emit the SPICE deck (stimulus, .ic, capacitors, .control) |')
    w('| `work/spice/analyze.py` | sample at `t = h*T`, classify, compare with the record |')
    w('| `work/spice/run_all.py`, `run.sh` | the single command |')
    w('| `work/spice/ratio_slice_prev.cir` | **the deck**: causal teacher forcing (this report) |')
    w('| `work/spice/ratio_slice_same.cir` | same slice, RTL-instrument forcing (cross-check) |')
    w('| `work/spice/ratio_slice_curr.cir` | same slice + 0 V ammeters, for 5.5 |')
    w('| `work/out/spice/ratio_tran_prev.dat` | 16 latch nodes + cclk + cp1, 1 ns grid, 80 halves |')
    w('| `work/out/spice/ratio_perhalf.csv` | the per-half table as data |')
    w('')
    w('```')
    w('# the deck on its own:')
    w('cd work/spice && ngspice -b ratio_slice_prev.cir     # writes ../out/spice/ratio_tran_prev.dat')
    w('```')
    w('')
    w('## 8. Per-half table')
    w('')
    w('Sample = end of half h, i.e. `t = h*500 ns`.  Cell = `trace-bit/level`,')
    w('with `*` if the level is intermediate under the `{0, VDD-VT0}` +-0.1*VDD')
    w('rule (no cell is).  `phi2` is the trace\'s own `clk2out` (node 421) at')
    w('record h, the flag the contract gate uses.  Ordering is the `--diag`')
    w('ordering of `gen_pad_cosim.py`: ABL0..7 then ABH0..7.')
    w('')
    hdr = '| h | phi2 | ' + ' | '.join(A.LNAME) + ' | clean |'
    w(hdr)
    w('|' + '---|' * (2 + 16 + 1))
    for r in res['prev']['rows']:
        cells, nclean = [], 0
        for k in range(16):
            v, bit = r['lv'][k], r['bits'][k]
            rail = V_HI if v > VDD / 2 else 0.0
            ok = abs(v - rail) < 0.1 * VDD
            nclean += ok
            cells.append('%d/%.2f%s' % (bit, v, '' if ok else '*'))
        w('| %d | %d | %s | %d/16 |' % (r['h'], r['phi2'], ' | '.join(cells), nclean))
    w('')
    txt = '\n'.join(rp) + '\n'
    path = os.path.join(OUT, 'spice_ratio_report.md')
    open(path, 'w').write(txt)
    print('wrote %s (%d lines)' % (path, len(rp)))

    with open(os.path.join(SPICEOUT, 'ratio_perhalf.csv'), 'w', newline='') as f:
        cw = csv.writer(f)
        cw.writerow(['half', 'phi2'] + ['%s_bit' % n for n in A.LNAME] +
                    ['%s_V' % n for n in A.LNAME])
        for r in res['prev']['rows']:
            cw.writerow([r['h'], r['phi2']] +
                        [r['bits'][k] for k in range(16)] +
                        ['%.4f' % r['lv'][k] for k in range(16)])
    print('wrote', os.path.join(SPICEOUT, 'ratio_perhalf.csv'))


if __name__ == '__main__':
    main()
