import sys; sys.path.insert(0,'.')
from stab import *
def summ(tag,r,extra=""):
    if not r['ok']: print(f"{tag:30s} FAIL {r['msg'][:140]}"); return
    S=r['S'];Hb=S['Hb']
    fin=bool(np.all(np.isfinite(Hb)))
    print(f"{tag:30s} Hmax {Hb.max():9.2f} Hmin {Hb.min():8.2f} fin={fin} steps {r['steps']:8d} wall {r['wall']:.1f} {extra}")
A=np.pi*0.022**2/4
V0=0.05
base=dict(PIPE_A,Q0=V0*A,f=0.0,dz=0,kOverride=0)
print("Joukowsky ref:",22+1319*V0/9.81)
jobs=[((N,base),dict(stop=3.0)) for N in (2,3,4,5,7,8,9,16,31,32,33,64,128)]
for j,r in zip(jobs,pmap(jobs)): summ(f"nocav f=0 N={j[0][0]}",r)
