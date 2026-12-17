#!/usr/bin/env python3
"""Parse gen/nl_state_main.v (or nl_state2.v / nl_state.v2) and evaluate it as a
fixed-point network over one sample, then compare with the dump.

This checks the *emitted Verilog text* (not the python fit): if the two agree,
the module is a faithful transcription of the model.

    python3 eval_state_v.py gen/nl_state_main.v out/opvec.nodes [n_samples]
"""
import re
import sys
from collections import defaultdict

import numpy as np

NODES = 1725


def load_dump(path):
    raw = np.fromfile(path, dtype=np.uint8)
    return np.unpackbits(raw.reshape(-1, 216), axis=1, bitorder='little')[:, :NODES].astype(bool)


def parse(path):
    src = open(path).read()
    ind = defaultdict(dict)                     # direction -> index -> node
    for r in __import__('csv').DictReader(open(path.replace('.v', '').replace('gen/nl_', 'gen/map_') + '.csv')):
        ind[r['dir']][int(r['index'])] = int(r['node'])
    exprs = {}
    for m in re.finditer(r'wire (en|dn|up)(\d+) = (.*?);', src, re.S):
        kind, i, body = m.group(1), int(m.group(2)), m.group(3)
        exprs.setdefault(i, {})[kind] = body
    tail = dict(re.findall(r'assign nx\[(\d+)\] = (.*?);', src))
    return exprs, tail, ind


def to_py(text):
    text = re.sub(r"1'b0", 'False', text)
    text = re.sub(r"1'b1", 'True', text)
    text = text.replace('& ~', '& (not ')
    # handle ~X and (X & ~Y) forms by wrapping
    out = []
    i = 0
    while i < len(text):
        if text[i] == '~':
            j = i + 1
            if text[j] == '(':
                d = 0
                while True:
                    if text[j] == '(':
                        d += 1
                    elif text[j] == ')':
                        d -= 1
                        if d == 0:
                            break
                    j += 1
                j += 1
            else:
                while j < len(text) and (text[j].isalnum() or text[j] in '_[]'):
                    j += 1
            out.append('(not ' + to_py(text[i + 1:j]) + ')')
            i = j
        else:
            out.append(text[i])
            i += 1
    text = ''.join(out)
    return text.replace('&', ' and ').replace('|', ' or ')


def main():
    vfile = sys.argv[1] if len(sys.argv) > 1 else 'gen/nl_state_main.v'
    dump = sys.argv[2] if len(sys.argv) > 2 else 'out/opvec.nodes'
    ns = int(sys.argv[3]) if len(sys.argv) > 3 else 200
    exprs, tail, ind = parse(vfile)
    X = load_dump(dump)
    n = min(ns, X.shape[0] - 1)
    print('%s: %d latch outputs, evaluating %d samples' % (vfile, len(tail), n))

    errs = defaultdict(int)
    firstbad = {}
    noconv = 0
    worst = 0
    for k in range(n):
        gin = {i: bool(X[k + 1, nd]) for i, nd in ind['in'].items()}
        q = {i: bool(X[k, nd]) for i, nd in ind['out'].items()}
        val = dict(q)
        for it in range(200):
            changed = False
            for i in sorted(tail):
                e = exprs.get(i)
                if e is None:
                    continue
                env = dict(gin)
                env.update({'nx': None})
                # names: gin[a] / nx[b] / q[c]
                def sub(txt, i=i):
                    def rep(m):
                        base, idx = m.group(1), int(m.group(2))
                        if base == 'gin':
                            return str(gin[idx])
                        if base == 'q':
                            return str(q[idx])
                        return str(val[idx])
                    return re.sub(r'(gin|nx|q)\[(\d+)\]', rep, txt)
                en = eval(to_py(sub(e['en'])))
                if not en:
                    nv = q[i]
                else:
                    dn = eval(to_py(sub(e['dn'])))
                    up = eval(to_py(sub(e['up'])))
                    nv = (not dn) and up
                if val[i] != nv:
                    val[i] = nv
                    changed = True
            if not changed:
                break
        else:
            noconv += 1
        worst = max(worst, it)
        for i, nd in ind['out'].items():
            if val[i] != bool(X[k + 1, nd]):
                errs[nd] += 1
                firstbad.setdefault(nd, k + 1)
    bad = sorted(errs)
    print('samples=%d latches=%d nodes_bad=%d errors=%d  nonconverged_samples=%d max_iterations=%d'
          % (n, len(ind['out']), len(bad), sum(errs.values()), noconv, worst))
    for nd in bad[:10]:
        print('   node %-5d errs=%-4d first_sample=%d' % (nd, errs[nd], firstbad[nd]))


if __name__ == '__main__':
    main()
