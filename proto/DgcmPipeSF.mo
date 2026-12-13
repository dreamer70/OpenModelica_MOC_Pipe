model DgcmPipeSF "Staggered-grid hybrid MOC pipe + friction + DGCM + explicit Brunone UF; hardened (parameter asserts, volume-state valve end). H gauge head."
  constant Real g = 9.81;
  parameter Integer N = 10 "number of reaches";
  parameter Real L = 1000, D = 0.5, K = 2.2e9, rho = 1000, E = 200e9, e = 0.01;
  parameter Real f = 0.02 "Darcy friction factor (quasi-steady)";
  parameter Real a = sqrt((K/rho)/(1 + K*D/(E*e)));
  parameter Real A = Modelica.Constants.pi*D^2/4;
  parameter Real B = a/(g*A);
  parameter Real tau = L/a;
  parameter Real dt = tau/N;
  parameter Real R = f*(L/N)/(2*g*D*A^2);
  parameter Real H0 = 100, Q0 = 0.2, Tv = 0.02, t0 = 1, Hd = 0;
  parameter Real Hv0 = H0 - N*R*Q0*abs(Q0);
  parameter Real patm = 101325, z = 0;
  parameter Real Ha = patm/(rho*g) - z "atmospheric head: absolute head = H + Ha";
  parameter Real alpha0 = 1e-7 "free gas void fraction at atmospheric pressure";
  parameter Real psi = 0.5;
  parameter Boolean orifice = false;
  parameter Real dz = 0 "valve-end elevation above upstream end (m)";
  parameter Real pw = 1 "valve closure shape x=(1-s)^pw";
  parameter Real Hai[N+1] = {Ha - dz*(i-1)/N for i in 1:N+1} "absolute-head offset per node";
  parameter Real Cv = Q0/sqrt(max(Hv0 - Hd, 1e-9)) "guarded so that the validity assert reports first";
  parameter Real Cg = alpha0*A*(L/N)*Ha "gas constant per interior node: Vg*(H+Ha)=Cg";
  parameter Real dtn = 2*dt "node time step on the staggered grid";
  parameter Real nu = 1e-6 "kinematic viscosity";
  parameter Real kOverride = -1 "Brunone k; <0: Vardy-Brown from Re0 (turbulent formula)";
  parameter Real Re0 = 4*abs(Q0)/(Modelica.Constants.pi*D*nu);
  parameter Real Cstar = if Re0 < 2000 then 0.00476 else 7.41/Re0^(log10(14.3/Re0^0.05));
  parameter Real kU = if kOverride >= 0 then kOverride else sqrt(Cstar)/2;
  parameter Real dx = L/N;
  parameter Real kk = 2*dtn*psi/B;
  Real x;
  discrete Real H[N+1](start={H0 - (i-1)*R*Q0*abs(Q0) for i in 1:N+1}, each fixed=true);
  discrete Real Qu[N+1](each start=Q0, each fixed=true);
  discrete Real Qd[N+1](each start=Q0, each fixed=true);
  discrete Real Vg[N+1](start={Cg/(H0 - (i-1)*R*Q0*abs(Q0) + Hai[i]) for i in 1:N+1}, each fixed=true);
  discrete Real CpI[N+1](each start=0, each fixed=true), CmI[N+1](each start=0, each fixed=true);
  discrete Real bb[N+1](each start=0, each fixed=true), hq[N+1](each start=0, each fixed=true);
  discrete Real Qdp[N+1](each start=Q0, each fixed=true) "Qd before its last update";
  discrete Real Qup[N+1](each start=Q0, each fixed=true) "Qu before its last update";
  discrete Real Qi0[N+1](each start=Q0, each fixed=true), sg[N+1](each start=1, each fixed=true);
  discrete Real Cp(start=H0 - N*R*Q0*abs(Q0) + B*Q0, fixed=true);
  discrete Real Cm(start=H0 - B*Q0, fixed=true);
  discrete Integer cnt(start=-1, fixed=true);
  discrete Boolean upd[N+1](each start=false, each fixed=true);
  // continuous valve end with gas pocket (half reach). State v = Vge/Ce = 1/(Hb+Hai):
  //   dVge/dt = Qb - Qp  =>  dv/dt = (Qb - Qp)/Ce   (linear in the flows, no vanishing gain at vacuum)
  // Hb is algebraic; the absolute head is capped at Hcap to keep v>0 (penalty: large Hb gives large negative Qp).
  parameter Real Ce = 0.5*Cg;
  parameter Real Hcap = 1e4 "cap of absolute head at the valve end (m)";
  Real v(start=1/(Hv0 + Hai[N+1]), fixed=true);
  Real Hb;
  Real Qa, Qb, Qp;
equation
  // validity checks (stability limits found in docs/PLAN.md)
  assert(N >= 2, "N must be >= 2");
  assert(psi >= 0.75 and psi <= 1, "psi must be in [0.75,1]: the staggered scheme diverges for psi < 0.7");
  assert(kU >= 0 and kU <= 0.3 and kU*N <= 8, "explicit Brunone term needs k <= 0.3 and k*N <= 8; reduce N or k");
  assert(alpha0 >= 1e-12 and alpha0 <= 0.1, "alpha0 must be in [1e-12, 0.1] (pure vapour-cavity limit not supported)");
  assert(Hv0 - Hd > 0 and Hv0 + Hai[N+1] > 0 and Ha - abs(dz) + H0 > 0, "steady friction loss exceeds H0, or dz makes the absolute head negative");
  x = if time < t0 then 1 else max(0, 1-(time-t0)/Tv)^pw;
  Qa = (H0 - Cm)/B;
  Qb = if orifice then Cv*x*sqrt(max(Hb - Hd, 0)) else Q0*x;
  Qp = (Cp - Hb)/B;
  Hb = 1/noEvent(max(v, 1/Hcap)) - Hai[N+1];
  der(v) = (Qb - Qp)/Ce;
  when sample(0, dt) then
    cnt = pre(cnt) + 1;
    for i in 1:N+1 loop
      upd[i] = mod((i - 1) + cnt, 2) == 0;
    end for;
    H[1]   = if upd[1] then H0 else pre(H[1]);
    Qd[1]  = if upd[1] then pre(Qa) else pre(Qd[1]);
    Qu[1]  = if upd[1] then pre(Qa) else pre(Qu[1]);
    Vg[1]  = 0;
    H[N+1] = if upd[N+1] then pre(Hb) else pre(H[N+1]);
    Qu[N+1] = if upd[N+1] then pre(Qp) else pre(Qu[N+1]);
    Qd[N+1] = if upd[N+1] then pre(Qp) else pre(Qd[N+1]);
    Vg[N+1] = 0;
    CpI[1] = 0; CmI[1] = 0; bb[1] = 0; hq[1] = 0; Qi0[1] = 0; sg[1] = 1;
    CpI[N+1] = 0; CmI[N+1] = 0; bb[N+1] = 0; hq[N+1] = 0; Qi0[N+1] = 0; sg[N+1] = 1;
    for i in 2:N loop
      Qi0[i] = 0.5*(pre(Qu[i]) + pre(Qd[i]));
      sg[i] = if Qi0[i] >= 0 then 1 else -1;
      CpI[i] = pre(H[i-1]) + B*pre(Qd[i-1]) - R*pre(Qd[i-1])*abs(pre(Qd[i-1]))
               - dx*kU/(g*A)*((pre(Qd[i-1]) - pre(Qdp[i-1]))/dtn + a*sg[i]*(Qi0[i] - pre(Qd[i-1]))/dx);
      CmI[i] = pre(H[i+1]) - B*pre(Qu[i+1]) + R*pre(Qu[i+1])*abs(pre(Qu[i+1]))
               + dx*kU/(g*A)*((pre(Qu[i+1]) - pre(Qup[i+1]))/dtn + a*sg[i]*(pre(Qu[i+1]) - Qi0[i])/dx);
      bb[i] = pre(Vg[i]) + dtn*(1 - psi)*(pre(Qd[i]) - pre(Qu[i])) - dtn*psi*(CpI[i] + CmI[i])/B - kk*Hai[i];
      hq[i] = if bb[i] < 0 then (-bb[i] + sqrt(bb[i]^2 + 4*kk*Cg))/(2*kk)
              else 2*Cg/(bb[i] + sqrt(bb[i]^2 + 4*kk*Cg));
      H[i]  = if upd[i] then hq[i] - Hai[i] else pre(H[i]);
      Qu[i] = if upd[i] then (CpI[i] - (hq[i] - Hai[i]))/B else pre(Qu[i]);
      Qd[i] = if upd[i] then ((hq[i] - Hai[i]) - CmI[i])/B else pre(Qd[i]);
      Vg[i] = if upd[i] then Cg/hq[i] else pre(Vg[i]);
    end for;
    for i in 1:N+1 loop
      Qdp[i] = if upd[i] then pre(Qd[i]) else pre(Qdp[i]);
      Qup[i] = if upd[i] then pre(Qu[i]) else pre(Qup[i]);
    end for;
    Cp = if upd[N] then H[N] + B*Qd[N] - R*Qd[N]*abs(Qd[N])
         - dx*kU/(g*A)*((Qd[N] - Qdp[N])/dtn + a*(if Qd[N] >= 0 then 1 else -1)*(pre(Qu[N+1]) - Qd[N])/dx) else pre(Cp);
    Cm = if upd[2] then H[2] - B*Qu[2] + R*Qu[2]*abs(Qu[2])
         + dx*kU/(g*A)*((Qu[2] - Qup[2])/dtn + a*(if Qu[2] >= 0 then 1 else -1)*(Qu[2] - pre(Qd[1]))/dx) else pre(Cm);
  end when;
annotation(experiment(StartTime=0, StopTime=10, Interval=0.005, Tolerance=1e-6));
end DgcmPipeSF;
