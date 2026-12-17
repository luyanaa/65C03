import sys
import nl

p = nl.load_perfect6502()
names = nl.load_v6502_names()


def nm(i):
    v = names.get(i)
    return v[0] if v else 'n_%d' % i


for t in [int(x) for x in sys.argv[1:]]:
    deg = sum(1 for g, a, b in p['transistors'] if a == t or b == t)
    print('== %d %s pullup=%d deg=%d' % (t, nm(t), p['pullup'][t], deg))
    for g, a, b in p['transistors']:
        if a == t or b == t:
            o = b if a == t else a
            print('   gate %-16s(%4d) other %-16s(%4d) pu=%d' % (nm(g), g, nm(o), o, p['pullup'][o]))
