import sys; sys.path.insert(0,'.')
from stab import *
A=np.pi*0.022**2/4
a0=dict(PIPE_A,kOverride=0)
def row(tag,r):
    if not r['ok']: return f"{tag:36s} FAIL {r['msg'][:130]}"
    S=r['S'];t=S['time'];Hb=S['Hb'];Qa=S['Qa']
    return f"{tag:36s} Hmax {Hb.max():9.2f} Hmin {Hb.min():8.2f} final Hb {Hb[-1]:8.3f} Qa {Qa[-1]:+.2e} steps {r['steps']:8d} {r['wall']:.1f}s"
def go(title,cases,stop,**kw):
    print("##",title)
    jobs=[((N,p),dict(stop=stop,**kw)) for _,N,p in cases]
    for (tag,_,_),r in zip(cases,pmap(jobs)): print(row(tag,r))
w=sys.argv[1]
if w=="steady":
    # no valve closure: t0 huge -> steady state must be held exactly
    go("steady hold (valve never closes), 60 s",[(f"f={f} N={N} dz={dz}",N,dict(a0,t0=1e9,f=f,dz=dz,Q0=Q)) for f,N,dz,Q in
        [(0.0245,32,2.03,A*0.3),(0.0245,33,0,A*0.3),(0.5,8,0,A*0.3),(0.0245,32,2.03,A*1.0),(0.0245,7,-5,A*0.3),(0.0245,32,0,A*0.01)]],60)
    go("steady hold with UF k=VB",[(f"N={N}",N,dict(a0,t0=1e9,kOverride=-1)) for N in (8,9,32)],60)
    go("static (Q0=0, valve closed from start)",[(f"N={N}",N,dict(a0,t0=0,Q0=1e-30,Tv=1e-9)) for N in (4,5,32)],30)
if w=="reverse":
    go("reverse flow (Q0<0): water driven from valve end into reservoir",[(f"Q0=-{c}V N=32",32,dict(a0,Q0=-A*c)) for c in (0.05,0.3,1.0)],6)
    go("valve closed at once from start",[(f"t0=0 Tv={Tv}",32,dict(a0,t0=0,Tv=Tv)) for Tv in (0.009,1e-6)],4)
if w=="settle":
    go("settle to rest: high friction, long run (final Hb should -> H0=22, Qa->0)",[(f"f={f}, k={k}, a0={al}",32,dict(PIPE_A,f=f,kOverride=k,alpha0=al)) for f,k,al in [(0.5,0,1e-6),(2.0,0,1e-6),(0.0245,0,1e-4),(0.0245,-1,1e-4),(0.0245,0,1e-2)]],120)
if w=="small":
    go("tiny alpha0 stickiness",[(f"alpha0={al}",32,dict(a0,alpha0=al)) for al in (1e-9,1e-10,1e-11,1e-12,1e-13,1e-15)],10)
if w=="orifice":
    go("orifice mode",[(f"orifice N={N} Tv={Tv}",N,dict(a0,orifice="true",Tv=Tv)) for N in (8,32) for Tv in (0.009,0.5)],6)
