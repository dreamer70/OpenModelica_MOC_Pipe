import sys; sys.path.insert(0,'.')
from stab import *
A=np.pi*0.022**2/4
def row(tag,r):
    if not r['ok']: return f"{tag:34s} FAIL {r['msg'][:110]}"
    S=r['S'];h=S['Hb'];Qa=S['Qa']
    return f"{tag:34s} Hmax {h.max():9.2f} Hmin {h.min():7.2f} final {h[-1]:8.2f} Qa {Qa[-1]:+.2e} steps {r['steps']:7d} {r['wall']:.1f}s"
def go(title,cases,stop):
    print("##",title)
    rs=pmap([((N,p),dict(stop=stop)) for _,N,p in cases])
    for (t,_,_),r in zip(cases,rs): print(row(t,r))
k0=dict(PIPE_A,kOverride=0)
go("regression (SE: 93.75 / 102.10 / 408.46 / 254.39)",[("Bergant VB a0=1e-6",32,dict(PIPE_A)),("Bergant k=0 a0=1e-7",32,dict(k0,alpha0=1e-7))],1.8)
go("regression pipe B",[("B a0=1e-7",20,dict(PIPE_B,kOverride=0,alpha0=1e-7)),("B a0=1e-5",20,dict(PIPE_B,kOverride=0,alpha0=1e-5))],20)
go("tiny alpha0 (SE stuck for <=1e-11)",[(f"a0={a}",32,dict(k0,alpha0=a)) for a in (1e-7,1e-9,1e-10,1e-11,1e-12)],10)
go("Joukowsky f=0 (ref 28.72)",[(f"N={N}",N,dict(k0,Q0=0.05*A,f=0,dz=0)) for N in (2,5,32,33)],3)
go("steady hold",[("t0=1e9 N=32",32,dict(k0,t0=1e9)),("t0=1e9 VB N=9",9,dict(PIPE_A,t0=1e9))],30)
