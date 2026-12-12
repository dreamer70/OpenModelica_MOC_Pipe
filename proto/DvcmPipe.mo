model DvcmPipe "Hybrid MOC pipe + DVCM (discrete vapor cavity model). H is gauge head (atmosphere = 0)."
  constant Real g = 9.81;
  parameter Integer N = 10 "number of reaches";
  parameter Real L = 1000, D = 0.5, K = 2.2e9, rho = 1000, E = 200e9, e = 0.01;
  parameter Real a = sqrt((K/rho)/(1 + K*D/(E*e)));
  parameter Real A = Modelica.Constants.pi*D^2/4;
  parameter Real B = a/(g*A);
  parameter Real tau = L/a;
  parameter Real dt = tau/N;
  parameter Real H0 = 100, Q0 = 0.2, Tv = 0.02, t0 = 1, Hd = 0;
  parameter Real patm = 101325, pv = 2339, z = 0 "elevation (horizontal pipe)";
  parameter Real Hvap = (pv - patm)/(rho*g) + z "vapor-pressure head (gauge)";
  parameter Real psi = 0.5 "DVCM weighting factor (0.5..1)";
  parameter Boolean orifice = false;
  parameter Real Cv = Q0/sqrt(H0 - Hd);
  Real x(start=1, fixed=true) "valve opening";
  // grid state at ticks: node 1 = reservoir end, node N+1 = valve end
  discrete Real H[N+1](each start=H0, each fixed=true);
  discrete Real Qu[N+1](each start=Q0, each fixed=true) "flow arriving at node from upstream side";
  discrete Real Qd[N+1](each start=Q0, each fixed=true) "flow leaving node to downstream side";
  discrete Real V[N+1](each start=0, each fixed=true) "interior cavity volumes";
  discrete Real Hnc[N+1], Quc[N+1], Qdc[N+1], Vc[N+1];
  discrete Boolean act[N+1];
  discrete Real Cp(start=H0 + B*Q0, fixed=true) "held C+ for valve end";
  discrete Real Cm(start=H0 - B*Q0, fixed=true) "held C- for reservoir end";
  // continuous end nodes
  Real Qa, Qunc, Hunc, Hb(start=H0), Qb(start=Q0), Qp(start=Q0) "pipe-side flow at valve end";
  Real Vb(start=0, fixed=true) "cavity volume at valve end";
  Boolean cav(start=false, fixed=true);
  Real Vtot "total cavity volume";
equation
  der(x) = if time < t0 then 0 else -x/Tv;
  Qa = (H0 - Cm)/B;
  // no-cavity valve solution in closed form (no algebraic loop through 'cav'):
  // orifice: Q = Cv*x*sqrt(Cp - B*Q - Hd) -> quadratic in Q
  Qunc = if orifice then 2*max(Cp - Hd, 0)/(B + sqrt(B^2 + 4*max(Cp - Hd, 0)/max((Cv*x)^2, 1e-12)))
         else Q0*x;
  Hunc = Cp - B*Qunc;
  Qb = if cav then (if orifice then Cv*x*sqrt(max(Hvap - Hd, 0)) else Q0*x) else Qunc;
  Hb = if cav then Hvap else Hunc;
  Qp = (Cp - Hb)/B;
  der(Vb) = if cav then Qb - Qp else 0;
  when Hunc < Hvap and not pre(cav) then
    cav = true;
  elsewhen Vb < 0 and pre(cav) then
    cav = false;
    reinit(Vb, 0);
  end when;
  when sample(0, dt) then
    H[1] = H0;  Qd[1] = pre(Qa);  Qu[1] = pre(Qa);  V[1] = 0;
    H[N+1] = pre(Hb);  Qu[N+1] = pre(Qp);  Qd[N+1] = pre(Qp);  V[N+1] = 0;
    Hnc[1] = 0; Quc[1] = 0; Qdc[1] = 0; Vc[1] = 0; act[1] = false;
    Hnc[N+1] = 0; Quc[N+1] = 0; Qdc[N+1] = 0; Vc[N+1] = 0; act[N+1] = false;
    for i in 2:N loop
      // no-cavity solution
      Hnc[i] = ((pre(H[i-1]) + B*pre(Qd[i-1])) + (pre(H[i+1]) - B*pre(Qu[i+1]))) / 2;
      // cavity solution (H = Hvap)
      Quc[i] = ((pre(H[i-1]) + B*pre(Qd[i-1])) - Hvap) / B;
      Qdc[i] = (Hvap - (pre(H[i+1]) - B*pre(Qu[i+1]))) / B;
      Vc[i]  = pre(V[i]) + dt*(psi*(Qdc[i] - Quc[i]) + (1 - psi)*(pre(Qd[i]) - pre(Qu[i])));
      act[i] = (Hnc[i] < Hvap) or (pre(V[i]) > 0);
      H[i]  = if act[i] and Vc[i] > 0 then Hvap else Hnc[i];
      Qu[i] = if act[i] and Vc[i] > 0 then Quc[i]
              else ((pre(H[i-1]) + B*pre(Qd[i-1])) - (pre(H[i+1]) - B*pre(Qu[i+1]))) / (2*B);
      Qd[i] = if act[i] and Vc[i] > 0 then Qdc[i] else Qu[i];
      V[i]  = if act[i] and Vc[i] > 0 then Vc[i] else 0;
    end for;
    Cp = H[N] + B*Qd[N];
    Cm = H[2] - B*Qu[2];
  end when;
  Vtot = Vb + sum(V);
annotation(experiment(StartTime=0, StopTime=10, Interval=0.005, Tolerance=1e-6));
end DvcmPipe;
