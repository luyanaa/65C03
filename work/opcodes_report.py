#!/usr/bin/env python3
"""Final 256-opcode behavior table.

Sources
  * gen/measure_256.txt : the netlist's own bus-level measurement
                          (perfect6502/measure.c run over all 256 opcodes)
  * gen/opcode_compare.txt : probe.c vs ref6502.py, 8 configurations/opcode
  * ref6502.py          : the reference model, calibrated on the netlist

Emits gen/opcode_gold.csv and a markdown block on stdout.
"""
import csv
import subprocess
import sys

from sweep_gold import T
from compare_opcodes import load, CFG
from ref6502 import JAM, LEN

# opcodes whose *value* semantics differ from the published NMOS documentation
DEV = {
    0x0B: ('ANC', 'A 不变（ALU 的 B 侧取 A，立即数不参与），C=N',
           'A = A & imm, C = N'),
    0x2B: ('ANC', '同 $0B', 'A = A & imm, C = N'),
    0x4B: ('ALR', 'A = A>>1（立即数不参与移位），C = (A&imm)&1',
           'A = (A&imm)>>1, C = 移出位'),
    0x6B: ('ARR', 'A = ROR(A)（立即数不参与），V=bit6^bit5, C=bit6',
           'A = (A&imm) 带 C 循环右移'),
    0x8B: ('ANE', 'A = A & X & imm（magic 常数 = 0x00）',
           'A = (A|const) & X & imm，const 逐片不同（0x00/0xEE/0xFF）'),
    0xAB: ('LXA', 'A = X = A & imm（常数 0x00）',
           'A = X = (A|const) & imm'),
    0x93: ('SHA', '地址不变，写入 A&X&(hi+1)', '地址高字节也被 AND 破坏'),
    0x9F: ('SHA', '地址不变，写入 A&X&(hi+1)', '地址高字节也被 AND 破坏'),
    0x9C: ('SHY', '地址不变，写入 Y&(hi+1)', '地址高字节也被 AND 破坏'),
    0x9E: ('SHX', '地址不变，写入 X&(hi+1)', '地址高字节也被 AND 破坏'),
    0x9B: ('TAS', 'S = A&X；地址不变，写入 S&(hi+1)', '地址高字节也被 AND 破坏'),
    0xBB: ('LAS', 'A = (M&S) | 0x11，X/S 不变', 'A = X = S = M & S'),
}


def parse_measure(path='gen/measure_256.txt'):
    out = {}
    for line in open(path, errors='replace'):
        s = line.rstrip('\n')
        if not s.startswith('$'):
            continue
        op = int(s[1:3], 16)
        if 'CRASH' in s:
            out[op] = dict(jam=1)
            continue
        body = s[4:]
        left, right = body.split('=>')
        lf = left.split()
        rf = right.split()
        out[op] = dict(jam=0,
                       bytes=lf[lf.index('bytes:') + 1],
                       cycles=lf[lf.index('cycles:') + 1],
                       ins=lf[-1], outs=rf[0], rw=rf[1],
                       mode=rf[2] if len(rf) > 2 else '__')
    return out


def main():
    m = parse_measure()
    nl = {c: load('gen/probe_%s.csv' % c) for c, _, _ in CFG}
    rows = []
    for op in range(256):
        mn, mode, blen, cyc, kind = T[op]
        g = m[op]
        dev = DEV.get(op)
        rows.append(dict(
            op='%02X' % op, mnem=mn, mode=mode,
            bytes=LEN[op], cycles=g.get('cycles', '0'),
            rw=g.get('rw', '__'), nl_mode=g.get('mode', '__'),
            in_regs=g.get('ins', '_____').replace('_', ''),
            out_regs=g.get('outs', '_____').replace('_', ''),
            jam=g.get('jam', 0),
            doc_match='deviation' if dev else 'match',
            netlist_rule=dev[1] if dev else '',
            doc_rule=dev[2] if dev else '',
            p24_s0='%s/%s/%s/%s/%s/%s' % tuple(
                nl['0x24_s0'][op][k] for k in ('pc', 'a', 'x', 'y', 's', 'p')),
        ))
    with open('gen/opcode_gold.csv', 'w', newline='') as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
        w.writeheader()
        w.writerows(rows)

    dev = [r for r in rows if r['doc_match'] == 'deviation']
    jam = [r for r in rows if r['jam']]
    print('opcodes           %d' % len(rows))
    print('JAM (CPU 锁死)    %d : %s' % (len(jam), ' '.join(r['op'] for r in jam)))
    print('偏离公开文档      %d : %s' % (len(dev), ' '.join(r['op'] for r in dev)))
    print()
    print('| op | 助记符 | netlist 实测行为 | 公开文档行为 |')
    print('|---|---|---|---|')
    for r in dev:
        print('| $%s | %s | %s | %s |' % (r['op'], r['mnem'], r['netlist_rule'],
                                          r['doc_rule']))


if __name__ == '__main__':
    main()
