"""Print the extracted series-parallel gate expression for named nodes."""
import sys
import nl
from sp_extract import Net, lits, size


def show(expr, names, depth=0):
    if expr[0] == 'lit':
        n = expr[1]
        return names.get(n, ['n_%d' % n])[0].lstrip('#~')
    op = ' & ' if expr[0] == 'and' else ' | '
    parts = []
    for side in expr[1:]:
        s = show(side, names, depth + 1)
        if side[0] != 'lit' and side[0] != expr[0]:
            s = '(' + s + ')'
        parts.append(s)
    return op.join(parts)


def main(prefix, wanted):
    p = nl.load_perfect6502()
    names = nl.load_v6502_names()
    byname = {}
    for i, v in names.items():
        for x in v:
            byname.setdefault(x.lstrip('#~'), i)
    net = Net(p)
    for w in wanted:
        if w not in byname:
            print('%-16s (no such node name)' % w); continue
        t = byname[w]
        e = net.sp(t, net.vss, {t})
        if e is None:
            print('%-16s node %4d: not a series-parallel network' % (w, t)); continue
        print('%-16s node %4d: %s = !(%s)   [%d literals]'
              % (w, t, w, show(e, names), len(lits(e))))


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2:])
