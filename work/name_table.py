"""M1b: freeze the node-name table for all 1725 nodes.

Naming scheme (stable, machine-generated, human-usable):
  * 707 nodes already carry a visual6502 semantic name  -> keep it
  * charge-storage node with exactly one gating transistor -> q_<enable>_<id>
  * node that is a clean series-parallel static gate         -> z_<id>
  * everything else                                          -> n<id>

Output: gen/name_table.csv  (id, name, source, role, note)
"""
import csv
import os
import sys
import collections
import numpy as np
import nl
from sp_extract import Net, lits, size
from state_table import env_names

NODES = 1725


def main(prefix, outdir):
    p = nl.load_perfect6502()
    names = nl.load_v6502_names()
    nm = env_names(p, names)
    net = Net(p)
    vcc, vss = p['vcc'], p['vss']

    fl = np.loadtxt(prefix + '.float', dtype=np.int64)
    charge = set(int(i) for i in np.nonzero(fl[:, 2])[0])

    # clean static gates (verified in sp_extract)
    gate_ok = set()
    for t in range(NODES):
        if not p['pullup'][t]:
            continue
        internal = [m for gid, m in net.touch[t] if m not in (vcc, vss)]
        if not all(len(net.touch[m]) <= 2 for m in internal):
            continue
        e = net.sp(t, vss, {t})
        if e is None:
            continue
        if len(lits(e)) > 12 or size(e) > 24:
            continue
        gate_ok.add(t)

    tgates = collections.defaultdict(list)
    for gid, a, b in p['transistors']:
        if a in charge and b not in (vcc, vss):
            tgates[a].append(gid)
        if b in charge and a not in (vcc, vss):
            tgates[b].append(gid)

    rows = []
    for i in range(p['nodes']):
        if i in names:
            rows.append((i, nm[i], 'visual6502', 'named', ''))
            continue
        if i in charge and len(tgates.get(i, [])) == 1:
            en = nm[tgates[i][0]]
            rows.append((i, 'q_%s_%d' % (en.replace('#', 'n'), i), 'derived', 'latch', 'enable=%s' % en))
        elif i in gate_ok:
            rows.append((i, 'z_%d' % i, 'derived', 'gate', 'static series-parallel gate'))
        else:
            rows.append((i, 'n%d' % i, 'derived', 'unknown', ''))

    seen = collections.Counter(r[1] for r in rows)
    rows = [(i, (n if seen[n] == 1 else '%s_%d' % (n, i)), s, r, note)
            for (i, n, s, r, note) in rows]

    os.makedirs(outdir, exist_ok=True)
    with open(os.path.join(outdir, 'name_table.csv'), 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['id', 'name', 'source', 'role', 'note'])
        w.writerows(rows)

    print('names: %d total' % len(rows))
    print('source:', dict(collections.Counter(r[2] for r in rows)))
    print('role  :', dict(collections.Counter(r[3] for r in rows)))
    print('duplicate names:', [k for k, v in collections.Counter(r[1] for r in rows).items() if v > 1][:10])
    print('\nexamples:')
    for r in rows:
        if r[2] == 'derived' and r[3] in ('latch', 'gate'):
            print('  %4d  %-24s %-7s %s' % (r[0], r[1], r[3], r[4]))
            if r[3] == 'gate':
                break


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'out/a20k',
         sys.argv[2] if len(sys.argv) > 2 else 'gen')
