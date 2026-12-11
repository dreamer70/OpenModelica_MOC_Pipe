model DelayTest "Lossless two-end delay (TLM/MOC) pipe: reservoir upstream, flow-prescribed valve downstream"
  constant Real g = 9.81;
  parameter Real L = 1000, D = 0.5, K = 2.2e9, rho = 1000, E = 200e9, e = 0.01;
  parameter Real a = sqrt((K/rho)/(1 + K*D/(E*e)));
  parameter Real A = Modelica.Constants.pi*D^2/4;
  parameter Real B = a/(g*A);
  parameter Real tau = L/a;
  parameter Real H0 = 100, Q0 = 0.1, tc = 0.05, t0 = 1;
  Real H1, H2, Q1, Q2;
equation
  // upstream reservoir
  H1 = H0;
  // C- arriving at end 1
  H1 = delay(H2 - B*Q2, tau) + B*Q1;
  // C+ arriving at end 2
  H2 = delay(H1 + B*Q1, tau) - B*Q2;
  // valve: linear closure
  Q2 = Q0*(1 - min(max((time - t0)/tc, 0), 1));
initial equation
  Q1 = Q0;
  H2 = H0;
annotation(experiment(StartTime=0, StopTime=10, Interval=0.005, Tolerance=1e-6));
end DelayTest;
