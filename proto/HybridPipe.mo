model HybridPipe "Hybrid MOC: interior nodes discrete (sample/pre, Cr=1), end nodes continuous Thevenin: Hb = Cp_held - B*Qb"
  constant Real g = 9.81;
  parameter Integer N = 10 "number of reaches";
  parameter Real L = 1000, D = 0.5, K = 2.2e9, rho = 1000, E = 200e9, e = 0.01;
  parameter Real a = sqrt((K/rho)/(1 + K*D/(E*e)));
  parameter Real A = Modelica.Constants.pi*D^2/4;
  parameter Real B = a/(g*A);
  parameter Real tau = L/a;
  parameter Real dt = tau/N;
  parameter Real H0 = 100, Q0 = 0.1, Tv = 0.02, t0 = 1, Hd = 0;
  parameter Boolean orifice = false "false: prescribed flow Q0*x; true: Q = Cv*x*sqrt(Hb-Hd)";
  parameter Real Cv = Q0/sqrt(H0 - Hd);
  Real x(start=1, fixed=true) "valve opening";
  discrete Real H[N+1](each start=H0, each fixed=true);
  discrete Real Q[N+1](each start=Q0, each fixed=true);
  discrete Real Cp(start=H0 + B*Q0, fixed=true) "held C+ for downstream end";
  discrete Real Cm(start=H0 - B*Q0, fixed=true) "held C- for upstream end";
  Real Qa, Hb(start=H0), Qb(start=Q0);
equation
  der(x) = if time < t0 then 0 else -x/Tv;
  // continuous end nodes (these are the acausal-connectable boundary equations)
  Qa = (H0 - Cm)/B;
  Hb = Cp - B*Qb;
  Qb = if orifice then Cv*x*sqrt(max(Hb - Hd, 0)) else Q0*x;
  // discrete interior update on the Cr=1 grid
  when sample(0, dt) then
    H[1] = H0;
    Q[1] = pre(Qa);
    H[N+1] = pre(Hb);
    Q[N+1] = pre(Qb);
    for i in 2:N loop
      Q[i] = ((pre(H[i-1]) + B*pre(Q[i-1])) - (pre(H[i+1]) - B*pre(Q[i+1]))) / (2*B);
      H[i] = ((pre(H[i-1]) + B*pre(Q[i-1])) + (pre(H[i+1]) - B*pre(Q[i+1]))) / 2;
    end for;
    Cp = H[N] + B*Q[N];
    Cm = H[2] - B*Q[2];
  end when;
annotation(experiment(StartTime=0, StopTime=10, Interval=0.005, Tolerance=1e-6));
end HybridPipe;
