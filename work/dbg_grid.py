import csv, re
import numpy as np
import nl
NODES=1725
raw=np.fromfile('out/opvec.nodes',dtype=np.uint8)
X=np.unpackbits(raw.reshape(-1,216),axis=1,bitorder='little')[:,:NODES].astype(bool)
n=X.shape[0]-1
p=nl.load_perfect6502(); VSS,VCC=p['vss'],p['vcc']
rows=list(csv.DictReader(open('gen/state_table.csv')))
state={int(r['id']) for r in rows}|{297,330,854}
from collections import defaultdict
paths=defaultdict(list)
for r in csv.DictReader(open('gen/state_main_paths.csv')):
    g=tuple(int(x) for x in r['gates'].split()) if r['gates'] else ()
    paths[int(r['dst'])].append((g,int(r['sink'])))
def ev(ps,t,gate_own_prev,sink_own_prev,gate_other_prev=False):
    en=np.zeros(n,bool); down=np.zeros(n,bool); up=np.zeros(n,bool)
    cs=[]
    for gates,_ in ps:
        c=np.ones(n,bool)
        for g in gates:
            prev = (gate_own_prev and g in state) or (gate_other_prev and g not in state)
            c &= X[:-1,g] if prev else X[1:,g]
        cs.append(c); en|=c
    for (gates,sink),c in zip(ps,cs):
        if sink==VSS: down|=c
        elif sink==VCC: up|=c
        else:
            prev = sink_own_prev and sink in state
            v = X[:-1,sink] if prev else X[1:,sink]
            down|=(c&~v); up|=(c&v)
    return np.where(en,(~down)&up,X[:-1,t])
grid=[(0,0,0),(1,0,0),(1,1,0),(0,1,0),(1,0,1),(1,1,1),(0,1,1)]
for go,so,oo in grid:
    ex=0; tot=0
    for t in sorted(paths):
        b=int(np.sum(ev(paths[t],t,bool(go),bool(so),bool(oo))!=X[1:,t]))
        ex += (b==0); tot += b
    print('gate_own_prev=%d sink_own_prev=%d gate_other_prev=%d -> exact %3d/%d errors %d'%(go,so,oo,ex,len(paths),tot))
