model DelayRef "Reference: delay() two-end pipe, same valve options (use with fine Interval)"
  constant Real g = 9.81;
  parameter Real L = 1000, D = 0.5, K = 2.2e9, rho = 1000, E = 200e9, e = 0.01;
  parameter Real a = sqrt((K/rho)/(1 + K*D/(E*e)));
  parameter Real A = Modelica.Constants.pi*D^2/4;
  parameter Real B = a/(g*A);
  parameter Real tau = L/a;
  parameter Real H0 = 100, Q0 = 0.1, Tv = 0.02, t0 = 1, Hd = 0;
  parameter Boolean orifice = false;
  parameter Real Cv = Q0/sqrt(H0 - Hd);
  Real H1, H2(start=H0), Q1, Q2(start=Q0);
  Real x(start=1, fixed=true);
equation
  H1 = H0;
  H1 = delay(H2 - B*Q2, tau) + B*Q1;
  H2 = delay(H1 + B*Q1, tau) - B*Q2;
  der(x) = if time < t0 then 0 else -x/Tv;
  Q2 = if orifice then Cv*x*sqrt(max(H2 - Hd, 0)) else Q0*x;
annotation(experiment(StartTime=0, StopTime=10, Interval=0.005, Tolerance=1e-6));
end DelayRef;
