#!/usr/bin/env python3
"""Find combinational feedback (SCCs) in the flat 6502 RTL.

Graph nodes  : netlist nodes 1..1724 (nd[] index space)
Edges         : dependency -> dependent (from each netlist equation)
Sources (no incoming edges): latch outputs (driven by q), pads, residual inputs
Output        : gen/scc_nodes.txt (one SCC per line), plus a printed summary
"""
import re
import sys

sys.setrecursionlimit(100000)


def read(p):
    return open(p).read()


def parse_cloud(path):
    """nl_cloud.v : assign n[N] = expr;   // name      (expr uses n[..], st[..])"""
    deps = {}
    pat = re.compile(r'assign\s+n\[(\d+)\]\s*=\s*(.*?);\s*(?://.*)?$')
    for line in open(path):
        m = pat.search(line)
        if not m:
            continue
        lhs, rhs = int(m.group(1)), m.group(2)
        d = set(int(x) for x in re.findall(r'n\[(\d+)\]', rhs))
        deps[lhs] = d
    return deps


def parse_flat(path):
    txt = read(path)
    lat = set(int(x) for x in re.findall(r'assign nd\[(\d+)\]\s*=\s*q\[\d+\];', txt))
    loop = set(int(x) for x in re.findall(r'assign nd\[(\d+)\]\s*=\s*loop_q\[\d+\];', txt))
    resid = set(int(x) for x in re.findall(r'assign nd\[(\d+)\]\s*=\s*resid_in\[\d+\];', txt))
    pad = set(int(x) for x in re.findall(r'assign nd\[(\d+)\]\s*=\s*[^;]*pad', txt))
    b_in = {int(k): int(v) for k, v in re.findall(r'assign b_in\[(\d+)\]\s*=\s*nd\[(\d+)\];', txt)}
    b_out = {int(k): int(v) for k, v in re.findall(r'assign nd\[(\d+)\]\s*=\s*b_out\[(\d+)\];', txt)}
    c_out = {int(v): int(k) for k, v in re.findall(r'assign nd\[(\d+)\]\s*=\s*c_out\[(\d+)\];', txt)}
    return lat, loop, resid, pad, b_in, b_out, c_out


def main():
    cloud = parse_cloud('gen/nl_cloud.v')
    lat, loop, resid, pad, b_in, b_out, c_out = parse_flat('gen/nl6502_flat.v')
    print('cloud equations          : %d' % len(cloud))
    print('latch-driven nodes       : %d' % len(lat))
    print('loop_q register nodes    : %d' % len(loop))
    print('residual inputs          : %d' % len(resid))

    # buf block: y[k] = f(in[..]) ; port index -> netlist node
    bufdeps = {}
    pat = re.compile(r'assign\s+y\[(\d+)\]\s*=\s*(.*?);\s*(?://.*)?$')
    for line in open('gen/nl_buf.v'):
        m = pat.search(line)
        if not m:
            continue
        k = int(m.group(1))
        ins = set(int(x) for x in re.findall(r'in\[(\d+)\]', m.group(2)))
        node = b_out.get(k)
        if node is None:
            continue
        bufdeps[node] = {b_in[i] for i in ins if i in b_in}

    funcs = {}
    for k, v in cloud.items():
        funcs.setdefault(k, set()).update(v)
    for k, v in bufdeps.items():
        funcs.setdefault(k, set()).update(v)
    print('combinational equations  : %d' % len(funcs))

    sources = lat | loop | resid
    edges = {}
    for node, deps in funcs.items():
        for d in deps:
            if d in funcs and d not in sources:
                edges.setdefault(d, set()).add(node)

    order = sorted(set(list(edges) + [v for s in edges.values() for v in s]))
    index, low, onst, stk = {}, {}, {}, []
    sccs = []
    counter = [0]
    for root in order:
        if root in index:
            continue
        work = [(root, iter(sorted(edges.get(root, ()))))]
        index[root] = low[root] = counter[0]
        counter[0] += 1
        stk.append(root)
        onst[root] = True
        while work:
            node, it = work[-1]
            pushed = False
            for w in it:
                if w not in index:
                    index[w] = low[w] = counter[0]
                    counter[0] += 1
                    stk.append(w)
                    onst[w] = True
                    work.append((w, iter(sorted(edges.get(w, ())))))
                    pushed = True
                    break
                if onst.get(w):
                    low[node] = min(low[node], index[w])
            if pushed:
                continue
            work.pop()
            if work:
                low[work[-1][0]] = min(low[work[-1][0]], low[node])
            if low[node] == index[node]:
                comp = []
                while True:
                    w = stk.pop()
                    onst[w] = False
                    comp.append(w)
                    if w == node:
                        break
                sccs.append(sorted(comp))

    big = [c for c in sccs if len(c) > 1]
    big.sort(key=len, reverse=True)
    print('SCCs (all)               : %d' % len(sccs))
    print('SCCs (nontrivial size>1) : %d, nodes involved %d'
          % (len(big), sum(len(c) for c in big)))
    for c in big[:15]:
        print('   size %4d   first: %s' % (len(c), c[:8]))
    open('gen/scc_nodes.txt', 'w').write('\n'.join(' '.join(map(str, c)) for c in big) + '\n')
    print('wrote gen/scc_nodes.txt')


if __name__ == '__main__':
    main()
