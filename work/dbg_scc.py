import csv, re
import numpy as np, networkx as nx
import nl
p=nl.load_perfect6502(); VSS,VCC=p['vss'],p['vcc']
names=nl.load_v6502_names(); nm=lambda i: names.get(i,['n_%d'%i])[0]
rows=list(csv.DictReader(open('gen/state_table.csv')))
state={int(r['id']) for r in rows}|{297,330,854}
comp={int(x) for x in re.findall(r'assign co\[\d+\] = n\[(\d+)\];', open('gen/nl_cloud.v').read())}
# paths from the dumped CSV
from collections import defaultdict
paths=defaultdict(list)
for r in csv.DictReader(open('gen/state_main_paths.csv')):
    g=tuple(int(x) for x in r['gates'].split()) if r['gates'] else ()
    paths[int(r['dst'])].append((g,int(r['sink'])))
keep=set(paths)
G=nx.DiGraph()
G.add_nodes_from(keep)
for t,ps in paths.items():
    for gates,sink in ps:
        for g in gates:
            if g in keep and g!=t: G.add_edge(t,g)
        if sink in keep and sink!=t: G.add_edge(t,sink)
sccs=[c for c in nx.strongly_connected_components(G) if len(c)>1]
print('kept',len(keep),'edges',G.number_of_edges(),'nontrivial SCCs',len(sccs))
for c in sorted(sccs,key=len,reverse=True)[:10]:
    print('  size',len(c),[nm(x) for x in sorted(c)][:12])
print('self loops',len([1 for u,v in G.edges if u==v]))
