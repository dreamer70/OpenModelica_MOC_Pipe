import subprocess, os, re, time, uuid, numpy as np, scipy.io as sio
from concurrent.futures import ThreadPoolExecutor
OMBIN = r"C:\Program Files\OpenModelica1.27.1-64bit\bin"
env = dict(os.environ); env["PATH"] = OMBIN + os.pathsep + env["PATH"]
HERE = os.path.dirname(os.path.abspath(__file__))
PIPE_A = dict(L=37.2, D=0.022, a=1319, H0=22, Q0=0.3*np.pi*0.022**2/4, Tv=0.009, f=0.0245, psi=1.0, dz=2.03, alpha0=1e-6)
PIPE_B = dict(L=1000, D=0.5, H0=100, Q0=0.2, Tv=0.02, f=0.02, psi=1.0, dz=0, alpha0=1e-6)

import hashlib, threading
_bl = threading.Lock()
def build(N, par, mods=None, stop=10, tol=1e-6):
    allp = dict(par); allp["N"] = N; allp["__stop"] = stop; allp["__tol"] = tol
    if mods: allp.update(mods)
    key = "f" + hashlib.md5(repr(sorted(allp.items())).encode()).hexdigest()[:10]
    exe = os.path.join(HERE, key + ".exe")
    with _bl:
      return _build_locked(key, exe, allp, stop, tol)

def _build_locked(key, exe, allp, stop, tol):
    if os.path.exists(exe): return key
    mod = ",".join(f"{k}={v}" for k, v in allp.items() if not k.startswith("__"))
    mos = os.path.join(HERE, key + ".mos")
    open(mos, "w").write(f'loadModel(Modelica);\nloadFile("../DgcmPipeSF.mo");\nloadString("model {key} = DgcmPipeSF({mod});");\nbuildModel({key}, stopTime={stop}, tolerance={tol}, numberOfIntervals=2000, fileNamePrefix="{key}");\ngetErrorString();\n')
    pr = subprocess.run([os.path.join(OMBIN, "omc.exe"), mos], cwd=HERE, env=env, capture_output=True, text=True)
    for f in os.listdir(HERE):
        if f.startswith(key) and f.endswith((".c", ".o", ".h", ".libs", ".makefile", ".bat", ".log", ".json")):
            try: os.remove(os.path.join(HERE, f))
            except OSError: pass
    if not os.path.exists(exe): raise RuntimeError("build failed: " + pr.stdout[-400:])
    return key

def run(N, par, stop=3.0, step=None, flags=(), alarm=40, mods=None, tol=1e-6):
    try: key = build(N, par, mods, stop, tol)
    except RuntimeError as e: return dict(N=N, par=par, ok=False, msg=str(e)[:200], steps=-1, etf=-1, wall=0, tev=-1, sev=-1, ctf=-1)
    if step is None: step = stop/3000
    ov = f"stopTime={stop}"
    out = f"r_{uuid.uuid4().hex[:8]}.mat"
    cmd = [os.path.join(HERE, key + ".exe"), f"-override={ov}", f"-r={out}", "-variableFilter=Hb|Qa|Qb|Qp|H\\[.*\\]|Qu\\[.*\\]|Qd\\[.*\\]|Vg\\[.*\\]",
           "-lv=LOG_STATS", f"-alarm={alarm}"] + list(flags)
    t0 = time.time()
    for _try in (0, 1):
      try:
        pr = subprocess.run(cmd, cwd=HERE, env=env, capture_output=True, text=True, encoding='utf-8', errors='replace', timeout=alarm+20)
        break
      except subprocess.TimeoutExpired:
        if _try == 0: continue
        return dict(N=N, par=par, ok=False, msg="HANG/TIMEOUT", steps=-1, etf=-1, wall=alarm+20, tev=-1, sev=-1, ctf=-1, key=key)
    wall = time.time() - t0
    txt = (pr.stdout or '') + (pr.stderr or '')
    r = dict(N=N, par=par, wall=wall, rc=pr.returncode, key=key)
    r["ok"] = ("finished successfully" in txt) and os.path.exists(os.path.join(HERE, out))
    m = re.search(r"(\d+) steps taken", txt); r["steps"] = int(m.group(1)) if m else -1
    m = re.search(r"(\d+) time events", txt); r["tev"] = int(m.group(1)) if m else -1
    m = re.search(r"(\d+) state events", txt); r["sev"] = int(m.group(1)) if m else -1
    m = re.search(r"(\d+) error test failures", txt); r["etf"] = int(m.group(1)) if m else -1
    m = re.search(r"(\d+) convergence test failures", txt); r["ctf"] = int(m.group(1)) if m else -1
    r["msg"] = "" if r["ok"] else " | ".join(l.strip() for l in txt.splitlines() if re.search(r"error|abort|fail|assert|singular|NaN|nan|inf", l, re.I))[:300]
    if r["ok"]:
        d = sio.loadmat(os.path.join(HERE, out))
        nm = d["name"]; ncol = nm.shape[1] if nm.ndim == 2 else len(nm[0])
        rows = [str(x).ljust(info_n) for x in nm] if False else [str(x) for x in nm]
        W = max(len(x) for x in rows); rows = [x.ljust(W) for x in rows]
        names = ["".join(rw[c] for rw in rows).replace("\x00", "").strip() for c in range(W)]
        info = d["dataInfo"]; ts = d["data_2"]
        S = {}
        for c, n in enumerate(names):
            if info[0, c] == 2:
                S[n] = ts[abs(int(info[1, c])) - 1] * (-1 if info[1, c] < 0 else 1)
            elif info[0, c] == 0 and n == "time":
                S[n] = ts[0]
        r["S"] = S
        try: os.remove(os.path.join(HERE, out))
        except OSError: pass
    return r

def pmap(jobs, nthreads=6):
    with ThreadPoolExecutor(nthreads) as ex:
        return list(ex.map(lambda j: run(*j[0], **j[1]), jobs))
