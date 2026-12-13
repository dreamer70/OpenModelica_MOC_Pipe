import sys; sys.path.insert(0,'.')
from stab import *
tt=np.linspace(0,10,20001)
def wave(r):
    t,i=np.unique(r['S']['time'],return_index=True); return np.interp(tt,t,r['S']['Hb'][i])
for a0 in (1e-7,1e-6,1e-5):
    print("## alpha0",a0,flush=True)
    for N in (20,40,80,160,320):
        rs=pmap([((n,dict(PIPE_B,kOverride=0,alpha0=a0)),dict(stop=10,alarm=600)) for n in (N,N+1)],2)
        if not all(r['ok'] for r in rs): print(N,[r['msg'][:80] for r in rs],flush=True); continue
        w=[wave(r) for r in rs]
        h=[r['S']['Hb'].max() for r in rs]
        d=np.abs(w[0]-w[1])
        m1=tt<4.4
        print(f"N={N:4d}/{N+1:4d} Hmax {h[0]:7.1f}/{h[1]:7.1f} diff {100*abs(h[0]-h[1])/max(h):5.1f}%  mean|dH| first-cavity {d[m1].mean():5.2f}  all {d.mean():6.2f} m",flush=True)
