#!/usr/bin/env python3
"""gen_l1_group.py -- scope the L1 (precharged bus) group from the netlist.

The L1 residual of SPEC.md 7.1 is sub-phase charge on the *precharged* buses.
This script does not guess which nodes those are: it reads the transistor
netlist (src/perfect6502/netlist_6502.h) and asks

  1. which nodes are precharged, i.e. have a device to the rail VCC whose gate is
     a clock-chain node (gen/loop_rule.csv, rule=togg: 654 dpc7_SS / 710 cp1 /
     943 cclk) and no static pull-up of their own (netlist_6502_node_is_pullup)?
     The same criterion with the device pointing at VSS is *not* a precharge: it
     is a clamp to ground on a control line, and it is listed separately.
  2. by which gate, at which level, and which device fights it (the keeper, e.g.
     the `0ADH*` / `0/ADL*` clamp)?
  3. which pass gates connect it, and which of them deliver 1 (`up`) or 0 (`dn`)?
     The `up`/`dn` terms are taken from the extracted model
     (gen/nl6502_synth_ff.v), one term per pass gate, and each term is attributed
     to the gate that actually touches the node (from the netlist, not from the
     order of the text).
  4. which latches it feeds (every latch whose next-state expression reads it).

Output: gen/l1_group.csv  -- the group list, consumed by gen_seq.py when L1_BUS=1
        out/l1_group.txt  -- the summary quoted in out/l1_bus_report.md

Nothing here is hand-typed: change the netlist or the extracted equations and the
list changes with it.

usage: python3 gen_l1_group.py [--quiet]
"""
import csv
import re
import sys
from collections import defaultdict

import nl

FLAT = 'gen/nl6502_flat.v'
FF = 'gen/nl6502_synth_ff.v'
OUT_CSV = 'gen/l1_group.csv'
OUT_TXT = 'out/l1_group.txt'
NODES = 1725


# ------------------------------------------------------------------ netlist
def netlist():
    p = nl.load_perfect6502()
    names = {}
    for line in open('gen/name_table.csv'):
        f = line.strip().split(',')
        if len(f) >= 2 and f[0].isdigit():
            names[int(f[0])] = f[1]
    touch = defaultdict(list)                    # node -> [(gate, other)]
    for g, a, b in p['transistors']:
        touch[a].append((g, b))
        touch[b].append((g, a))
    return p, names, touch


def clock_chain():
    """the netlist's clock-chain nodes: gen/loop_rule.csv marks the 3 toggling ones"""
    return {int(r['node']) for r in csv.DictReader(open('gen/loop_rule.csv'))
            if r['rule'] == 'togg'}


# ------------------------------------------------------------------ model
def model_tables():
    flat = open(FLAT).read()
    ff = open(FF).read()
    q_node = {int(k): int(n) for n, k in
              re.findall(r'assign nd\[(\d+)\] = q\[(\d+)\];\s*// latch', flat)}
    return dict(
        q_node=q_node,
        node_q={n: k for k, n in q_node.items()},
        gin_node={int(i): int(n) for i, n in
                  re.findall(r'assign g_in\[(\d+)\] = nd\[(\d+)\];', flat)},
        owner={int(a): b for a, b in re.findall(
            r'assign nd\[(\d+)\] = .*?;\s*// (latch|buf|cloud|pad|residual)', flat)},
        en={int(k): v.strip() for k, v in re.findall(r'wire en(\d+) = (.*?);', ff)},
        dn={int(k): v.strip() for k, v in re.findall(r'wire dn(\d+) = (.*?);', ff)},
        up={int(k): v.strip() for k, v in re.findall(r'wire up(\d+) = (.*?);', ff)},
        d={int(k): v.strip() for k, v in re.findall(r'assign d\[(\d+)\] = (.*?);', ff)})


def terms(expr):
    """top-level OR terms of a netlist expression"""
    out, depth, cur = [], 0, ''
    for ch in expr:
        if ch == '(':
            depth += 1
        elif ch == ')':
            depth -= 1
        if ch == '|' and depth == 0:
            out.append(cur.strip())
            cur = ''
        else:
            cur += ch
    if cur.strip():
        out.append(cur.strip())
    return out


def term_nodes(term, M):
    """node ids a model term reads (gin[] and q[] are nodes; d[] is a next state)"""
    ids = set()
    for i in re.findall(r'gin\[(\d+)\]', term):
        ids.add(M['gin_node'][int(i)])
    for k in re.findall(r'\bq\[(\d+)\]', term):
        ids.add(M['q_node'][int(k)])
    nxt = {'d[%s]' % k for k in re.findall(r'\bd\[(\d+)\]', term)}
    return ids, nxt


def attributed(expr, gates, M):
    """[(gate or None, reads)] for every top-level term of a model expression"""
    out = []
    for t in terms(expr):
        ids, _ = term_nodes(t, M)
        hit = sorted(ids & gates)
        out.append((hit, ids))
    return out


# ------------------------------------------------------------------ main
def main():
    quiet = '--quiet' in sys.argv
    p, names, touch = netlist()
    VCC, VSS = p['vcc'], p['vss']
    pu = p['pullup']
    clk = clock_chain()
    M = model_tables()
    slot = {int(r['q_index']): int(r['slot'])
            for r in csv.DictReader(open('gen/latch_slot.csv'))}
    nm = lambda n: names.get(n, 'n_%d' % n)

    # ---- 1. clock-chain rail devices, split into precharge (-> VCC) and clamp
    pre, clamp = [], []
    for n in range(NODES):
        dev = [(g, o) for g, o in touch[n] if o in (VCC, VSS) and g in clk]
        if not dev:
            continue
        if any(o == VCC for g, o in dev) and not pu[n]:
            pre.append(n)
        else:
            clamp.append(n)
    pre.sort()
    clamp.sort()
    if not quiet:
        print('clock-chain nodes (gen/loop_rule.csv rule=togg): %s'
              % ', '.join('%s(%d)' % (nm(g), g) for g in sorted(clk)))
        print('rail devices gated by a clock-chain node: %d nodes'
              % (len(pre) + len(clamp)))
        print('  precharge (-> VCC, no static pull-up, dynamic): %d' % len(pre))
        print('  clamp     (-> VSS: control line held low in the phase): %d  e.g. %s'
              % (len(clamp), ', '.join(nm(n) for n in clamp[:6])))
        print('precharged nodes: %s' % ' '.join('%s=%d' % (nm(n), n) for n in pre))

    # ---- 2/3/4. per node: precharge device, keeper, pass gates, up/dn, consumers
    rows = []
    for n in pre:
        pre_dev = [(g, o) for g, o in touch[n] if o in (VCC, VSS) and g in clk and o == VCC]
        gpre = pre_dev[0][0]
        keeper = [(g, o) for g, o in touch[n] if o in (VCC, VSS) and g not in clk]
        gates = {g for g, o in touch[n] if o not in (VCC, VSS)}
        k = M['node_q'].get(n, -1)

        up_g = dn_g = en_g = []
        n_up = n_dn = 0
        pre_in_up = pre_in_en = 0
        if k >= 0:
            up_t = attributed(M['up'][k], gates, M)
            dn_t = attributed(M['dn'][k], gates, M)
            en_t = attributed(M['en'][k], gates, M)
            n_up, n_dn = len(up_t), len(dn_t)
            up_g = sorted({g for hit, _ in up_t for g in hit})
            dn_g = sorted({g for hit, _ in dn_t for g in hit})
            en_g = sorted({g for hit, _ in en_t for g in hit})
            # the precharge device appears as a *bare* term: pull-up with no gate
            pre_in_up = int(any(not hit and ids == {gpre} for hit, ids in up_t))
            pre_in_en = int(any(not hit and ids == {gpre} for hit, ids in en_t))

        feeds = []
        for kk in sorted(M['q_node']):
            ids, _ = term_nodes(' '.join([M['en'].get(kk, ''), M['dn'].get(kk, ''),
                                          M['up'].get(kk, ''), M['d'].get(kk, '')]), M)
            if n in ids and kk != k:          # a latch's own hold term is not a consumer
                feeds.append(kk)

        name = nm(n)
        rows.append(dict(
            node=n, name=name,
            bus=re.sub(r'\d+$', '', name) if re.search(r'\d+$', name) else '-',
            model_owner=M['owner'].get(n, '-'),
            is_state=int(k >= 0),
            q_index=k,
            slot=slot.get(k, -1) if k >= 0 else -1,
            precharge_gate=nm(gpre), precharge_gate_node=gpre,
            precharge_level=1,
            keeper_gate=' '.join(nm(g) for g, o in keeper),
            n_devices=len(touch[n]), n_pass_gates=len(gates),
            pass_gates=' '.join(nm(g) for g in sorted(gates)),
            n_en_terms=len(terms(M['en'][k])) if k >= 0 else 0,
            en_gates=' '.join(nm(g) for g in en_g),
            n_up_terms=n_up,
            up_gates=' '.join(nm(g) for g in up_g),
            n_dn_terms=n_dn,
            dn_gates=' '.join(nm(g) for g in dn_g),
            precharge_in_up=pre_in_up,
            precharge_in_en=pre_in_en,
            feeds_latches=' '.join(str(x) for x in feeds), n_feeds=len(feeds)))

    with open(OUT_CSV, 'w', newline='') as f:
        wr = csv.DictWriter(f, fieldnames=list(rows[0]))
        wr.writeheader()
        wr.writerows(rows)

    # ---- summary
    lat = [r for r in rows if r['q_index'] >= 0]
    L = []
    L.append('gen_l1_group.py -- L1 precharged-bus group (generated, not hand-typed)')
    L.append('')
    L.append('criterion: a node with a device to VCC gated by a clock-chain node '
             '(gen/loop_rule.csv rule=togg: %s) and no static pull-up.'
             % ', '.join('%s(%d)' % (nm(g), g) for g in sorted(clk)))
    L.append('clock-gated rail devices overall: %d precharge (-> VCC) + %d clamp (-> VSS)'
             % (len(pre), len(clamp)))
    L.append('')
    L.append('group: %d precharged nodes; %d are model state (latches), %d not state'
             % (len(rows), len(lat), len(rows) - len(lat)))
    L.append('  buses: %s' % {b: sum(1 for r in rows if r['bus'] == b)
                              for b in sorted({r['bus'] for r in rows})})
    L.append('  not state: %s' % ', '.join('%s(%s)' % (r['name'], r['model_owner'])
                                           for r in rows if r['q_index'] < 0))
    L.append('  precharge device: %s' % sorted({(r['precharge_gate'], r['precharge_level'])
                                               for r in rows}))
    L.append('  keepers (anti-precharge clamp, same node): %s'
             % sorted({r['keeper_gate'] for r in rows}))
    L.append('  slots of the %d latches: %s' % (len(lat), sorted({r['slot'] for r in lat})))
    L.append('  q indices: %s' % ' '.join(str(r['q_index']) for r in
                                          sorted(lat, key=lambda r: r['q_index'])))
    L.append('')
    L.append('extracted equations (gen/nl6502_synth_ff.v), per node:')
    L.append('  up terms with the precharge gate as a bare term: %d of %d'
             % (sum(r['precharge_in_up'] for r in rows), len(rows)))
    L.append('  precharge gate also in the enable:                 %d of %d'
             % (sum(r['precharge_in_en'] for r in rows), len(rows)))
    L.append('  (up,dn) term counts: %s'
             % sorted({(r['n_up_terms'], r['n_dn_terms']) for r in rows}))
    L.append('  gates per node (pass gates): %s'
             % sorted({r['n_pass_gates'] for r in rows}))
    L.append('')
    L.append('consumers (latches whose next-state expression reads the node):')
    for r in rows:
        L.append('  %-6s node %4d  feeds %2d latches  %s'
                 % (r['name'], r['node'], r['n_feeds'], r['feeds_latches']))
    txt = '\n'.join(L)
    open(OUT_TXT, 'w').write(txt + '\n')
    if not quiet:
        print()
        print(txt)
    print()
    print('wrote %s (%d rows) and %s' % (OUT_CSV, len(rows), OUT_TXT))


if __name__ == '__main__':
    main()
