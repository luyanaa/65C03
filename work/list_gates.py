"""List clean multi-input static gates with their extracted expression (for the report)."""
import nl
from sp_extract import Net, lits
from show_gate import show

p = nl.load_perfect6502()
names = nl.load_v6502_names()
net = Net(p)
byname = {}
for i, v in names.items():
    for x in v:
        byname.setdefault(x.lstrip('#~'), i)

rows = []
for w, t in sorted(byname.items()):
    if not p['pullup'][t]:
        continue
    internal = [m for g, m in net.touch[t] if m not in (net.vcc, net.vss)]
    if not all(len(net.touch[m]) <= 2 for m in internal):
        continue
    e = net.sp(t, net.vss, {t})
    if e is None:
        continue
    s = lits(e)
    if not (2 <= len(s) <= 4):
        continue
    rows.append((w, t, show(e, names), len(s)))

print('clean gates with 2..4 inputs: %d' % len(rows))
for w, t, s, k in rows[:40]:
    print('%-16s node %4d : %s' % (w, t, s))
