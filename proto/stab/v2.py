import sys; sys.path.insert(0,'.')
from stab import *
A=np.pi*0.022**2/4
cases=[("psi=0.5",32,dict(PIPE_A,psi=0.5)),("psi=0.75 (allowed)",32,dict(PIPE_A,psi=0.75)),("k*N=9.6",32,dict(PIPE_A,kOverride=0.3)),("k*N=8 (allowed)",32,dict(PIPE_A,kOverride=0.25)),
 ("alpha0=0",32,dict(PIPE_A,alpha0=0)),("f=5 (loss>H0)",32,dict(PIPE_A,f=5)),("dz=40 (>H0+Ha)",32,dict(PIPE_A,dz=40)),("N=1",1,dict(PIPE_A))]
rs=pmap([((N,p),dict(stop=2)) for _,N,p in cases])
for (t,_,_),r in zip(cases,rs):
    msg=r['msg']
    m=re.search(r"violated[^|]*\|[^|]*\|[^|]*\|\s*([^|]+)",msg)
    print(f"{t:22s}", "OK Hmax %.1f"%r['S']['Hb'].max() if r['ok'] else "REJECT: "+msg[-130:])
# k*N=8 long runs on several N (stability at the assert limit)
for N in (8,32,128,256):
    r=run(N,dict(PIPE_A,kOverride=8/N-1e-9),stop=6)
    print("limit kN=8 N=%d"%N, ("Hmax %.1f late %.1f t_end %.1f"%(r['S']['Hb'].max(),r['S']['Hb'][r['S']['time']>5].max() if r['S']['time'][-1]>5 else -1,r['S']['time'][-1])) if r['ok'] else r['msg'][:100])
