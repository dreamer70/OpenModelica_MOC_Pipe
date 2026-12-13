import sys; sys.path.insert(0,'.')
from stab import *
A=np.pi*0.022**2/4
a0=dict(PIPE_A,kOverride=0)
def row(tag,r):
    if not r['ok']: return f"{tag:34s} FAIL {r['msg'][:130]}"
    S=r['S'];t=S['time'];Hb=S['Hb']
    return f"{tag:34s} Hmax {Hb.max():9.2f} Hmin {Hb.min():8.2f} npts {len(t):6d} steps {r['steps']:8d} etf {r['etf']:6d} ctf {r['ctf']} {r['wall']:.1f}s"
def go(title,cases,stop,**kw):
    print("##",title)
    jobs=[((N,p),dict(stop=stop,**kw)) for _,N,p in cases]
    for (tag,_,_),r in zip(cases,pmap(jobs)): print(row(tag,r))
if sys.argv[1]=="scale":
    sc=[("a=100 (air-ish)",dict(a=100)),("a=300",dict(a=300)),("a=1319",dict()),("a=5000",dict(a=5000)),
        ("L=1 m",dict(L=1.0)),("L=5000",dict(L=5000.0)),("D=0.002",dict(D=0.002,Q0=A*0.3*(0.002/0.022)**2)),("D=2 (Q0 scaled)",dict(D=2.0,Q0=0.3*np.pi))]
    go("scale: A-pipe variants N=16",[(t,16,dict(a0,**p)) for t,p in sc],6)
if sys.argv[1]=="solver":
    cs=[]
    for flg in (["-s=dassl"],["-s=dassl","-tol=1e-3"],["-s=dassl","-tol=1e-4"],["-s=dassl","-tol=1e-8"],["-s=ida"],["-s=cvode"],["-s=gbode"],["-s=gbode","-gbm=sdirk2"],["-s=dassl","-noEquidistantTimeGrid"],["-s=dassl","-emit_protected"]):
        cs.append(flg)
    print("## solver/tolerance on Bergant case (VB k, alpha0=1e-6, N=32, 1.8 s)")
    jobs=[((32,dict(PIPE_A)),dict(stop=1.8,flags=f)) for f in cs]
    for f,r in zip(cs,pmap(jobs)): print(row(" ".join(f),r))
