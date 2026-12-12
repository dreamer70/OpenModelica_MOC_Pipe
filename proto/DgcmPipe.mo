model DgcmPipe "Hybrid MOC pipe + quasi-steady friction + DGCM (discrete gas cavity, isothermal, no vapor clamp). H is gauge head."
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
  parameter Real Cv = Q0/sqrt(Hv0 - Hd);
  parameter Real Cg = alpha0*A*(L/N)*Ha "gas constant per interior node: Vg*(H+Ha)=Cg";
  parameter Real kk = 2*dt*psi/B;
  Real x(start=1, fixed=true);
  discrete Real H[N+1](start={H0 - (i-1)*R*Q0*abs(Q0) for i in 1:N+1}, each fixed=true);
  discrete Real Qu[N+1](each start=Q0, each fixed=true);
  discrete Real Qd[N+1](each start=Q0, each fixed=true);
  discrete Real Vg[N+1](start={Cg/(H0 - (i-1)*R*Q0*abs(Q0) + Ha) for i in 1:N+1}, each fixed=true);
  discrete Real CpI[N+1](each start=0, each fixed=true), CmI[N+1](each start=0, each fixed=true);
  discrete Real bb[N+1](each start=0, each fixed=true), hq[N+1](each start=0, each fixed=true);
  discrete Real Cp(start=H0 - N*R*Q0*abs(Q0) + B*Q0, fixed=true);
  discrete Real Cm(start=H0 - B*Q0, fixed=true);
  // continuous valve end with gas pocket (half reach); head Hb is the state:
  // Vge*(Hb+Ha)=Ce  =>  dHb/dt = -(Hb+Ha)^2/Ce * (Qb - Qp)
  parameter Real Ce = 0.5*Cg;
  Real Hb(start=Hv0, fixed=true);
  Real Qa, Qb, Qp;
equation
  der(x) = if time < t0 then 0 else -x/Tv;
  Qa = (H0 - Cm)/B;
  Qb = if orifice then Cv*x*sqrt(max(Hb - Hd, 0)) else Q0*x;
  Qp = (Cp - Hb)/B;
  der(Hb) = -(Hb + Ha)^2/Ce*(Qb - Qp);
  when sample(0, dt) then
    H[1] = H0;  Qd[1] = pre(Qa);  Qu[1] = pre(Qa);  Vg[1] = 0;
    H[N+1] = pre(Hb);  Qu[N+1] = pre(Qp);  Qd[N+1] = pre(Qp);  Vg[N+1] = 0;
    CpI[1] = 0; CmI[1] = 0; bb[1] = 0; hq[1] = 0;
    CpI[N+1] = 0; CmI[N+1] = 0; bb[N+1] = 0; hq[N+1] = 0;
    for i in 2:N loop
      CpI[i] = pre(H[i-1]) + B*pre(Qd[i-1]) - R*pre(Qd[i-1])*abs(pre(Qd[i-1]));
      CmI[i] = pre(H[i+1]) - B*pre(Qu[i+1]) + R*pre(Qu[i+1])*abs(pre(Qu[i+1]));
      // k*h^2 + b*h - Cg = 0, h = H + Ha (absolute head), positive root
      bb[i] = pre(Vg[i]) + dt*(1 - psi)*(pre(Qd[i]) - pre(Qu[i])) - dt*psi*(CpI[i] + CmI[i])/B - kk*Ha;
      hq[i] = if bb[i] < 0 then (-bb[i] + sqrt(bb[i]^2 + 4*kk*Cg))/(2*kk)
              else 2*Cg/(bb[i] + sqrt(bb[i]^2 + 4*kk*Cg));
      H[i]  = hq[i] - Ha;
      Qu[i] = (CpI[i] - H[i])/B;
      Qd[i] = (H[i] - CmI[i])/B;
      Vg[i] = Cg/hq[i];
    end for;
    Cp = H[N] + B*Qd[N] - R*Qd[N]*abs(Qd[N]);
    Cm = H[2] - B*Qu[2] + R*Qu[2]*abs(Qu[2]);
  end when;
annotation(experiment(StartTime=0, StopTime=10, Interval=0.005, Tolerance=1e-6));
end DgcmPipe;
