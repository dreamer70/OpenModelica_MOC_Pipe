model DvcmPipeSX "Staggered-grid hybrid MOC pipe + friction + DVCM (nodes update on alternating ticks, cavity volume integrated over 2*dt). H gauge head."
  constant Real g = 9.81;
  parameter Integer N = 10 "number of reaches";
  parameter Real L = 1000, D = 0.5, K = 2.2e9, rho = 1000, E = 200e9, e = 0.01;
  parameter Real f = 0.02 "Darcy friction factor (quasi-steady)";
  parameter Real a = sqrt((K/rho)/(1 + K*D/(E*e)));
  parameter Real A = Modelica.Constants.pi*D^2/4;
  parameter Real B = a/(g*A);
  parameter Real tau = L/a;
  parameter Real dt = tau/N;
  parameter Real R = f*(L/N)/(2*g*D*A^2) "friction coefficient per reach";
  parameter Real H0 = 100 "reservoir head", Q0 = 0.2 "initial steady flow", Tv = 0.02, t0 = 1, Hd = 0;
  parameter Real Hv0 = H0 - N*R*Q0*abs(Q0) "steady head at valve end";
  parameter Real patm = 101325, pv = 2339, z = 0 "elevation (horizontal pipe)";
  parameter Real Hvap = (pv - patm)/(rho*g) + z "vapor-pressure head (gauge)";
  parameter Real psi = 0.5 "DVCM weighting factor (0.5..1)";
  parameter Boolean orifice = false;
  parameter Real dz = 0 "valve-end elevation above upstream end (m)";
  parameter Real pw = 1 "valve closure shape";
  parameter Real Hvi[N+1] = {Hvap + dz*(i-1)/N for i in 1:N+1} "vapor head per node (piezometric)";
  parameter Real Cv = Q0/sqrt(Hv0 - Hd);
  Real x "valve opening";
  // grid state at ticks: node 1 = reservoir end, node N+1 = valve end
  discrete Real H[N+1](start={H0 - (i-1)*R*Q0*abs(Q0) for i in 1:N+1}, each fixed=true);
  discrete Real Qu[N+1](each start=Q0, each fixed=true) "flow arriving at node from upstream side";
  discrete Real Qd[N+1](each start=Q0, each fixed=true) "flow leaving node to downstream side";
  discrete Real V[N+1](each start=0, each fixed=true) "interior cavity volumes";
  discrete Real CpI[N+1](each start=0, each fixed=true), CmI[N+1](each start=0, each fixed=true);
  discrete Real Hnc[N+1](each start=0, each fixed=true), Quc[N+1](each start=0, each fixed=true), Qdc[N+1](each start=0, each fixed=true), Vc[N+1](each start=0, each fixed=true);
  discrete Boolean act[N+1](each start=false, each fixed=true);
  discrete Integer cnt(start=-1, fixed=true) "tick counter";
  discrete Boolean upd[N+1](each start=false, each fixed=true) "node updates on this tick (staggered grid parity)";
  discrete Real Cp(start=H0 - N*R*Q0*abs(Q0) + B*Q0, fixed=true) "held C+ for valve end";
  discrete Real Cm(start=H0 - B*Q0, fixed=true) "held C- for reservoir end";
  // continuous end nodes
  Real Qa, Qunc, Hunc, Hb(start=Hv0), Qb(start=Q0), Qp(start=Q0) "pipe-side flow at valve end";
  Real Vb(start=0, fixed=true) "cavity volume at valve end";
  Boolean cav(start=false, fixed=true);
  Real Vtot "total cavity volume";
equation
  x = if time < t0 then 1 else max(0, 1-(time-t0)/Tv)^pw;
  Qa = (H0 - Cm)/B;
  // no-cavity valve solution in closed form (no algebraic loop through 'cav'):
  Qunc = if orifice then 2*max(Cp - Hd, 0)/(B + sqrt(B^2 + 4*max(Cp - Hd, 0)/max((Cv*x)^2, 1e-12)))
         else Q0*x;
  Hunc = Cp - B*Qunc;
  Qb = if cav then (if orifice then Cv*x*sqrt(max(Hvi[N+1] - Hd, 0)) else Q0*x) else Qunc;
  Hb = if cav then Hvi[N+1] else Hunc;
  Qp = (Cp - Hb)/B;
  der(Vb) = if cav then Qb - Qp else 0;
  when Hunc < Hvi[N+1] and not pre(cav) then
    cav = true;
  elsewhen Vb < 0 and pre(cav) then
    cav = false;
    reinit(Vb, 0);
  end when;
  when sample(0, dt) then
    cnt = pre(cnt) + 1;
    for i in 1:N+1 loop
      upd[i] = mod((i - 1) + cnt, 2) == 0;
    end for;
    // reservoir end (node 1) and valve end (node N+1): sample the continuous ends when they "exist"
    H[1]   = if upd[1] then H0 else pre(H[1]);
    Qd[1]  = if upd[1] then pre(Qa) else pre(Qd[1]);
    Qu[1]  = if upd[1] then pre(Qa) else pre(Qu[1]);
    V[1]   = 0;
    H[N+1] = if upd[N+1] then pre(Hb) else pre(H[N+1]);
    Qu[N+1] = if upd[N+1] then pre(Qp) else pre(Qu[N+1]);
    Qd[N+1] = if upd[N+1] then pre(Qp) else pre(Qd[N+1]);
    V[N+1] = 0;
    CpI[1] = 0; CmI[1] = 0; Hnc[1] = 0; Quc[1] = 0; Qdc[1] = 0; Vc[1] = 0; act[1] = false;
    CpI[N+1] = 0; CmI[N+1] = 0; Hnc[N+1] = 0; Quc[N+1] = 0; Qdc[N+1] = 0; Vc[N+1] = 0; act[N+1] = false;
    for i in 2:N loop
      CpI[i] = pre(H[i-1]) + B*pre(Qd[i-1]) - R*pre(Qd[i-1])*abs(pre(Qd[i-1]));
      CmI[i] = pre(H[i+1]) - B*pre(Qu[i+1]) + R*pre(Qu[i+1])*abs(pre(Qu[i+1]));
      Hnc[i] = (CpI[i] + CmI[i])/2;
      Quc[i] = (CpI[i] - Hvi[i])/B;
      Qdc[i] = (Hvi[i] - CmI[i])/B;
      // cavity volume integrated over 2*dt (same-sublattice previous value), Wylie/Bergant eq. (14)
      Vc[i]  = pre(V[i]) + 2*dt*(psi*(Qdc[i] - Quc[i]) + (1 - psi)*(pre(Qd[i]) - pre(Qu[i])));
      act[i] = (Hnc[i] < Hvi[i]) or (pre(V[i]) > 0);
      H[i]  = if not upd[i] then pre(H[i]) else (if act[i] and Vc[i] > 0 then Hvi[i] else Hnc[i]);
      Qu[i] = if not upd[i] then pre(Qu[i]) else (if act[i] and Vc[i] > 0 then Quc[i] else (CpI[i] - CmI[i])/(2*B));
      Qd[i] = if not upd[i] then pre(Qd[i]) else (if act[i] and Vc[i] > 0 then Qdc[i] else (CpI[i] - CmI[i])/(2*B));
      V[i]  = if not upd[i] then pre(V[i]) else (if act[i] and Vc[i] > 0 then Vc[i] else 0);
    end for;
    // end characteristics are refreshed when the adjacent interior node was updated
    Cp = if upd[N] then H[N] + B*Qd[N] - R*Qd[N]*abs(Qd[N]) else pre(Cp);
    Cm = if upd[2] then H[2] - B*Qu[2] + R*Qu[2]*abs(Qu[2]) else pre(Cm);
  end when;
  Vtot = Vb + sum(V);
annotation(experiment(StartTime=0, StopTime=10, Interval=0.005, Tolerance=1e-6));
end DvcmPipeSX;
