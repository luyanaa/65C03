import csv, numpy as np, networkx as nx
from collections import defaultdict
import nl
NODES=1725
raw=np.fromfile('out/opvec.nodes',dtype=np.uint8)
X=np.unpackbits(raw.reshape(-1,216),axis=1,bitorder='little')[:,:NODES].astype(bool)
n=X.shape[0]-1; VSS,VCC=558,657
p=nl.load_perfect6502(); names=nl.load_v6502_names(); nm=lambda i: names.get(i,['n_%d'%i])[0]
rows=list(csv.DictReader(open('gen/state_table.csv')))
state={int(r['id']) for r in rows}|{297,330,854}
paths=defaultdict(list)
for r in csv.DictReader(open('gen/state_main_paths_settled.csv')):
    g=tuple(int(x) for x in r['gates'].split()) if r['gates'] else ()
    paths[int(r['dst'])].append((g,int(r['sink'])))
keep=set(paths)
def ev(t, own_prev):
    en=np.zeros(n,bool); dn=np.zeros(n,bool); up=np.zeros(n,bool)
    cs=[]
    for gates,_ in paths[t]:
        c=np.ones(n,bool)
        for g in gates:
            c &= (X[:-1,g] if (own_prev and g in state) else X[1:,g])
        cs.append(c); en|=c
    for (gates,sink),c in zip(paths[t],cs):
        if sink==VSS: dn|=c
        elif sink==VCC: up|=c
        else:
            v=(X[:-1,sink] if (own_prev and sink in state) else X[1:,sink])
            dn|=(c&~v); up|=(c&v)
    return np.where(en,(~dn)&up,X[:-1,t])
own_ok=[]; own_bad=[]
for t in sorted(keep):
    b=int(np.sum(ev(t,True)!=X[1:,t]))
    (own_ok if b==0 else own_bad).append(t)
print('settled-exact set: %d ; of these exact under own-rule: %d ; lost: %d'
      %(len(keep),len(own_ok),len(own_bad)))
G=nx.DiGraph(); G.add_nodes_from(keep)
for t in keep:
    for gates,sink in paths[t]:
        for g in gates:
            if g in keep and g!=t: G.add_edge(t,g)
        if sink in keep and sink!=t: G.add_edge(t,sink)
sccs=[c for c in nx.strongly_connected_components(G) if len(c)>1]
inscc=set().union(*sccs) if sccs else set()
print('SCCs>1: %d covering %d nodes'%(len(sccs),len(inscc)))
print('lost nodes outside any SCC: %d'%len([t for t in own_bad if t not in inscc]))
print('lost outside SCC:',[nm(t) for t in sorted(own_bad) if t not in inscc][:20])
print('scc sizes',sorted([len(c) for c in sccs],reverse=True))
# the 'lost' set size vs scc members
print('lost in SCCs:',len([t for t in own_bad if t in inscc]))
