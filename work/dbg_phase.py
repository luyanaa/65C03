import csv, numpy as np, networkx as nx
from collections import defaultdict
NODES=1725; VSS,VCC=558,657
raw=np.fromfile('out/opvec.nodes',dtype=np.uint8)
X=np.unpackbits(raw.reshape(-1,216),axis=1,bitorder='little')[:,:NODES].astype(bool)
n=X.shape[0]-1
rows=list(csv.DictReader(open('gen/state_table.csv')))
state={int(r['id']) for r in rows}|{297,330,854}
phase={int(r['id']):r['phase'] for r in rows}
for k in (297,330,854): phase[k]='static'
paths=defaultdict(list)
for r in csv.DictReader(open('gen/state_main_paths_settled.csv')):
    g=tuple(int(x) for x in r['gates'].split()) if r['gates'] else ()
    paths[int(r['dst'])].append((g,int(r['sink'])))
keep=set(paths)
def same_phase(a,b):
    return a in phase and b in phase and phase[a]==phase[b]
def ev(t, mode):
    # mode 'phase': read k-1 iff ref is a state bit of the same phase as t
    en=np.zeros(n,bool); dn=np.zeros(n,bool); up=np.zeros(n,bool); cs=[]
    def prev(g):
        if mode=='phase': return same_phase(g,t)
        if mode=='phase_all': return g in state
        return False
    for gates,_ in paths[t]:
        c=np.ones(n,bool)
        for g in gates: c &= X[:-1,g] if prev(g) else X[1:,g]
        cs.append(c); en|=c
    for (gates,sink),c in zip(paths[t],cs):
        if sink==VSS: dn|=c
        elif sink==VCC: up|=c
        else:
            v=X[:-1,sink] if prev(sink) else X[1:,sink]
            dn|=(c&~v); up|=(c&v)
    return np.where(en,(~dn)&up,X[:-1,t])
for mode in ('phase',):
    ok=[];bad=[]
    for t in sorted(keep):
        b=int(np.sum(ev(t,mode)!=X[1:,t]))
        (ok if b==0 else bad).append(t)
    print('mode %-9s exact %d/%d  lost %d'%(mode,len(ok),len(keep),len(bad)))
    G=nx.DiGraph(); G.add_nodes_from(keep)
    for t in keep:
        for gates,sink in paths[t]:
            for g in gates:
                if g in keep and g!=t and same_phase(g,t): G.add_edge(t,g)
            if sink in keep and sink!=t and same_phase(sink,t): G.add_edge(t,sink)
    sccs=[c for c in nx.strongly_connected_components(G) if len(c)>1]
    inscc=set().union(*sccs) if sccs else set()
    print('   SCCs>1 %d covering %d nodes; sizes %s'%(len(sccs),len(inscc),sorted([len(c) for c in sccs],reverse=True)[:8]))
    print('   lost in SCC %d, lost outside SCC %d'%(len([t for t in bad if t in inscc]),len([t for t in bad if t not in inscc])))
