import sys; sys.path.insert(0,'.')
from stab import *
def row(tag,r):
    if not r['ok']: return f"{tag:34s} FAIL {r['msg'][:120]}"
    S=r['S'];t=S['time'];Hb=S['Hb']
    fin=bool(np.all(np.isfinite(Hb)))
    n=len(t);late=Hb[t>t[-1]*0.8]
    return f"{tag:34s} Hmax {Hb.max():9.2f} Hmin {Hb.min():8.2f} late[{late.min():8.2f},{late.max():8.2f}] fin={fin} steps {r['steps']:8d} etf {r['etf']:6d} {r['wall']:.1f}s"
def sweep(title,N,base,key,vals,stop,extra=None):
    print("##",title)
    jobs=[((N,dict(base,**{key:v})),dict(stop=stop)) for v in vals]
    for v,r in zip(vals,pmap(jobs)): print(row(f"{key}={v}",r))
A=np.pi*0.022**2/4
a0=dict(PIPE_A,kOverride=0)
which=sys.argv[1]
if which=="A":
    sweep("A psi",32,a0,"psi",[0.5,0.6,0.7,0.75,0.8,0.9,1.0],4)
    sweep("A alpha0",32,a0,"alpha0",[1e-12,1e-10,1e-9,1e-8,1e-7,1e-6,1e-5,1e-4,1e-3,1e-2,1e-1],4)
    sweep("A alpha0=0",32,a0,"alpha0",[0],4)
    sweep("A f",32,a0,"f",[0,0.01,0.0245,0.1,0.3,1.0,5.0],4)
    sweep("A Tv",32,a0,"Tv",[1e-6,1e-4,0.001,0.003,0.009,0.05,0.5,5.0],4)
if which=="B":
    sweep("A V0 (Q0)",32,a0,"Q0",[x*A for x in (0.01,0.1,0.3,0.6,1.0,2.0,4.0)],4)
    sweep("A dz",32,a0,"dz",[-30,-10,-2.03,0,2.03,10,20,22,30],4)
    sweep("A H0",32,a0,"H0",[5,10,12,22,50,200,1000],4)
    sweep("A kOverride",32,PIPE_A,"kOverride",[0,0.0196,0.05,0.1,0.2,0.5,1.0,2.0],4)
