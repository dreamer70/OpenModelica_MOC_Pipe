model MocGrid "Classic discrete MOC (Cr=1) with explicit state arrays, N reaches; reservoir upstream, stateful valve downstream"
  constant Real g = 9.81;
  parameter Integer N = 10 "number of reaches";
  parameter Real L = 1000, D = 0.5, K = 2.2e9, rho = 1000, E = 200e9, e = 0.01;
  parameter Real a = sqrt((K/rho)/(1 + K*D/(E*e)));
  parameter Real A = Modelica.Constants.pi*D^2/4;
  parameter Real B = a/(g*A);
  parameter Real tau = L/a;
  parameter Real dt = tau/N;
  parameter Real H0 = 100, Q0 = 0.1, Tv = 0.02, t0 = 1;
  Real x(start=1, fixed=true) "valve opening (continuous state)";
  discrete Real H[N+1](each start=H0, each fixed=true);
  discrete Real Q[N+1](each start=Q0, each fixed=true);
  Real Hv "head at valve end (held between ticks)";
equation
  der(x) = if time < t0 then 0 else -x/Tv;
  when sample(0, dt) then
    H[1] = H0;
    Q[1] = (H0 - (pre(H[2]) - B*pre(Q[2]))) / B;
    for i in 2:N loop
      Q[i] = ((pre(H[i-1]) + B*pre(Q[i-1])) - (pre(H[i+1]) - B*pre(Q[i+1]))) / (2*B);
      H[i] = ((pre(H[i-1]) + B*pre(Q[i-1])) + (pre(H[i+1]) - B*pre(Q[i+1]))) / 2;
    end for;
    Q[N+1] = Q0*x;
    H[N+1] = (pre(H[N]) + B*pre(Q[N])) - B*Q[N+1];
  end when;
  Hv = H[N+1];
annotation(experiment(StartTime=0, StopTime=10, Interval=0.005, Tolerance=1e-6));
end MocGrid;
