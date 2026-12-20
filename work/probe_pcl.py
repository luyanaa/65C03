#!/usr/bin/env python3
"""Scope the pcl/pch + keeper group: what the slice would have to grow, and why.

The two items MEMORY.md still lists as "L1-adjacent and not modelled":
  * `pcl`/`pch` -- the program counter's low/high halves, charged through a pass
    gate **two hops** from the address chain, so a per-bit cell cannot see them;
  * the keeper/precharge **ratio** -- the 196 remaining L2 group errors (SPEC 7.5).

The walk is over *all* 3918 extracted devices (SL.build's 'D'), not over the
175 devices slice 1 cut out: a hop count measured inside the cut would just
describe the cut.  Slice 1's own device list is used only for the last line.

This prints, from the netlist and never from a name list:
  * the pcl/pch nodes and the devices that charge them,
  * how many hops they are from the 16 latches,
  * every device whose gate is a latch node and whose source is a rail (the
    keeper-shaped devices), with W/L, so the ratio question becomes a number.

    python3 work/probe_pcl.py
"""
import collections
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), 'spice'))
import slice as SL
import spicenet as S


def main():
    b = SL.build(verbose=False)
    id2name, C = b['id2name'], b['C']
    devs = b['dev']          # devices inside slice 1 (the cut)
    net = b['D']             # every extracted device (the graph to walk)
    inc = collections.defaultdict(list)
    for x in net:
        for t in (x['d'], x['s']):
            inc[t].append(x)
    latch = set(SL.L_ID) | set(SL.H_ID)

    named = {nd for nd, nm in id2name.items()
             if nm.lower().startswith(('pcl', 'pch'))}
    print('pcl/pch nodes in the name table: %d' % len(named))
    print('  in the slice already: %d' % len(named & b['solve']))
    for nd in sorted(named):
        print('  %-8s id=%-4d C=%7.1f fF  solved=%s' %
              (id2name[nd], nd, C[nd], nd in b['solve']))
        for x in inc[nd]:
            o = x['d'] if x['s'] == nd else x['s']
            print('      %-6s %-4s gate=%-10s(%4d) other=%-10s(%4d) W/L=%7.2f'
                  % (x['name'], x['model'], id2name[x['g']], x['g'],
                     id2name[o], o, x['w'] / x['l']))

    # BFS hops from the 16 latches over channel connectivity
    seen = {S.VSS, S.VDD}
    front = list(latch)
    dist = {nd: 0 for nd in front}
    for hop in range(1, 5):
        nxt = []
        for n in front:
            for x in inc[n]:
                for o in (x['d'], x['s']):
                    if o in seen or o in dist:
                        continue
                    dist[o] = hop
                    nxt.append(o)
        front = nxt
        if not front:
            break
    print('\nchannel hops from the 16 latches:')
    for hop in range(0, 5):
        print('  hop %d: %d nodes%s' % (hop, sum(1 for v in dist.values() if v == hop),
                                       '' if hop == 0 else ' (new)'))
    for nd in sorted(named):
        print('  %-8s is %s hops away' % (id2name[nd], dist.get(nd, '>4')))

    # keeper-shaped devices: gate on a latch node, one terminal a rail
    print('\nkeeper-shaped devices (gate = latch, one terminal a rail):')
    for nd in sorted(latch):
        for x in inc[nd]:
            o = x['d'] if x['s'] == nd else x['s']
            if o not in (S.VSS, S.VDD):
                continue
            print('  %-6s %-4s gate=%-6s other=%-3s W/L=%7.2f  (on %s)'
                  % (x['name'], x['model'], id2name[nd], id2name[o],
                     x['w'] / x['l'], id2name[nd]))
    print('\nslice today: %d solved nodes, %d devices' % (len(b['solve']), len(devs)))


if __name__ == '__main__':
    main()
