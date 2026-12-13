import sys; sys.path.insert(0,'.')
from stab import *
def row(tag,r,H0):
    if not r['ok']: return f"{tag:30s} FAIL {r['msg'][:120]}"
    S=r['S'];t=S['time'];Hb=S['Hb']
    late=Hb[t>t[-1]*0.9]
    return f"{tag:30s} Hmax {Hb.max():8.1f} Hmin {Hb.min():7.1f} last10%[{late.min():7.1f},{late.max():7.1f}] final {Hb[-1]:7.2f} (H0={H0}) steps {r['steps']:8d} {r['wall']:.1f}s"
B=dict(PIPE_B,kOverride=0)
which=sys.argv[1]
if which=="N":
  for a0 in (1e-7,1e-5):
    print("## pipe B, alpha0",a0,"stop 40s")
    Ns=(2,3,4,5,7,10,11,16,20,21,40,41,80)
    jobs=[((N,dict(B,alpha0=a0)),dict(stop=40)) for N in Ns]
    for N,r in zip(Ns,pmap(jobs)): print(row(f"N={N}",r,100))
if which=="P":
    print("## pipe B psi")
    jobs=[((20,dict(B,psi=p)),dict(stop=20)) for p in (0.5,0.6,0.7,0.8,1.0)]
    for p,r in zip((0.5,0.6,0.7,0.8,1.0),pmap(jobs)): print(row(f"psi={p}",r,100))
    print("## pipe B Q0")
    qs=(0.02,0.05,0.1,0.2,0.4,0.6)
    jobs=[((20,dict(B,Q0=q)),dict(stop=20)) for q in qs]
    for q,r in zip(qs,pmap(jobs)): print(row(f"Q0={q}",r,100))
    print("## pipe B f")
    fs=(0,0.005,0.02,0.05,0.1)
    jobs=[((20,dict(B,f=f)),dict(stop=20)) for f in fs]
    for q,r in zip(fs,pmap(jobs)): print(row(f"f={q}",r,100))
