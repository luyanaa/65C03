"""M4b: emit the verified latch table as a synthesizable state module.

Only the 192 bits with (a) a constant single-gate enable and (b) a single data node
are emitted: these are pass-transistor latches,  q <= d when en is high.
"""
import csv
import sys
import collections

rows = list(csv.DictReader(open('gen/latch_table.csv')))
sel = [r for r in rows if r['class'] == 'clock' and r['data']]
by_en = collections.defaultdict(list)
for r in sel:
    by_en[r['enable']].append(r)

with open('gen/nl_state.v', 'w') as f:
    f.write('// generated state block: %d pass-transistor latches with a verified\n' % len(sel))
    f.write('// constant clock enable.  Semantics: q <= d while en is high.\n')
    f.write('module nl_state(\n')
    for en in sorted(by_en):
        f.write('  input %s,\n' % en.replace('-', '_'))
    f.write('  input [%d:0] d,\n  output reg [%d:0] q\n);\n\n' % (len(sel) - 1, len(sel) - 1))
    i = 0
    for en in sorted(by_en):
        sig = en.replace('-', '_')
        for r in by_en[en]:
            f.write('  // %-18s <= %-18s (node %s)\n' % (r['name'], r['data'], r['id']))
            f.write('  always @*\n    if (%s) q[%d] = d[%d];\n\n' % (sig, i, i))
            i += 1
    f.write('endmodule\n')

print('wrote gen/nl_state.v: %d latches in %d clock groups' % (len(sel), len(by_en)))
print('clock groups:', sorted((k, len(v)) for k, v in by_en.items()))
