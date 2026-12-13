within ;
package MOCPipe "Surge (water hammer) pipe by the Method of Characteristics, with column separation (DGCM)"
  import SI = Modelica.Units.SI;

  model Pipe "1D pipe: staggered-grid MOC + DGCM cavitation + friction, Modelica.Fluid ports"
    import SI = Modelica.Units.SI;
    outer Modelica.Fluid.System system "System-wide properties (p_ambient, g)";

    replaceable package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater
      constrainedby Modelica.Media.Interfaces.PartialMedium "Liquid in the pipe"
      annotation (choicesAllMatching=true);

    Modelica.Fluid.Interfaces.FluidPort_a port_a(redeclare package Medium = Medium)
      annotation (Placement(transformation(extent={{-110,-10},{-90,10}})));
    Modelica.Fluid.Interfaces.FluidPort_b port_b(redeclare package Medium = Medium)
      annotation (Placement(transformation(extent={{90,-10},{110,10}})));

    // ---- geometry and material ----
    parameter SI.Length length = 100 "Pipe length" annotation (Dialog(group="Geometry"));
    parameter SI.Diameter diameter = 0.1 "Inner diameter" annotation (Dialog(group="Geometry"));
    parameter SI.Length thickness = 0.005 "Wall thickness" annotation (Dialog(group="Geometry"));
    parameter SI.Position height_ab = 0 "Elevation of port_b above port_a" annotation (Dialog(group="Geometry"));
    parameter SI.ModulusOfElasticity E = 200e9 "Young's modulus of the wall" annotation (Dialog(group="Wave speed"));
    parameter SI.BulkModulus K = 2.2e9 "Bulk modulus of the liquid" annotation (Dialog(group="Wave speed"));
    parameter SI.Density rho = Medium.density(Medium.setState_pTX(Medium.p_default, Medium.T_default, Medium.X_default))
      "Liquid density" annotation (Dialog(group="Wave speed"));
    parameter SI.Velocity a = sqrt((K/rho)/(1 + K*diameter/(E*thickness)))
      "Wave speed (computed; may be overridden)" annotation (Dialog(group="Wave speed"));

    // ---- discretisation ----
    // Note: odd and even N differ for small N (see the class documentation); use N >= 40 where possible.
    parameter Integer N(min=2) = 40 "Number of reaches (time step = length/(N*a))"
      annotation (Dialog(group="Discretisation"), Evaluate=true);
    parameter Real psi = 1.0 "Time weighting of the cavity integration, 0.75..1"
      annotation (Dialog(group="Discretisation"));

    // ---- friction ----
    parameter Real f = 0.02 "Darcy friction factor (quasi-steady)" annotation (Dialog(group="Friction"));
    parameter Boolean unsteadyFriction = false "Brunone-Vitkovsky unsteady friction (explicit)"
      annotation (Dialog(group="Friction"));
    parameter Real k_Brunone = -1 "Brunone coefficient; <0: Vardy-Brown from m_flow_start"
      annotation (Dialog(group="Friction", enable=unsteadyFriction));
    parameter SI.KinematicViscosity nu = 1e-6 "Kinematic viscosity (Vardy-Brown only)"
      annotation (Dialog(group="Friction", enable=unsteadyFriction));

    // ---- cavitation ----
    parameter SI.AbsolutePressure p_vapour = 1000 "Vapour pressure, absolute (default 0.01 bar)"
      annotation (Dialog(group="Cavitation"));
    parameter Real alpha0 = 1e-6 "Free gas void fraction at atmospheric pressure, 1e-12..0.1"
      annotation (Dialog(group="Cavitation"));
    parameter Boolean cavity_a = false "Cavity (gas pocket) at port_a"
      annotation (Dialog(group="Cavitation"), Evaluate=true);
    parameter Boolean cavity_b = true "Cavity (gas pocket) at port_b"
      annotation (Dialog(group="Cavitation"), Evaluate=true);

    // ---- initialisation (steady flow) ----
    parameter SI.AbsolutePressure p_a_start = 3e5 "Initial absolute pressure at port_a"
      annotation (Dialog(tab="Initialisation"));
    parameter SI.MassFlowRate m_flow_start = 0 "Initial mass flow rate, port_a -> port_b"
      annotation (Dialog(tab="Initialisation"));
    final parameter SI.AbsolutePressure p_b_start = system.p_ambient + rho*system.g*(Hb_start - height_ab)
      "Initial absolute pressure at port_b (from steady friction and elevation)";

    // ---- derived ----
    final parameter SI.Area A = Modelica.Constants.pi*diameter^2/4;
    final parameter SI.Length dx = length/N;
    final parameter SI.Time dt = dx/a "MOC time step";

    // ---- results ----
    discrete SI.Position H[N+1](start=H_start, each fixed=true) "Piezometric gauge head at the nodes (z = 0 at port_a)";
    SI.Pressure p[N+1] "Absolute pressure at the nodes";
    SI.Position H_a(start=Ha_start) "Head at port_a";
    SI.Position H_b(start=Hb_start) "Head at port_b";
    SI.VolumeFlowRate Q_a "Flow into port_a";
    SI.VolumeFlowRate Q_b "Flow out of port_b";
    SI.Volume V_cav_a "Gas/vapour cavity volume at port_a";
    SI.Volume V_cav_b "Gas/vapour cavity volume at port_b";

  protected
    final parameter Real B = a/(system.g*A) "Characteristic impedance";
    final parameter Real R = f*dx/(2*system.g*diameter*A^2) "Friction resistance per reach";
    final parameter SI.VolumeFlowRate Q0 = m_flow_start/rho;
    final parameter SI.Position Ha_start = (p_a_start - system.p_ambient)/(rho*system.g);
    final parameter SI.Position Hb_start = Ha_start - N*R*Q0*abs(Q0);
    final parameter SI.Position H_start[N+1] = {Ha_start - (i-1)*R*Q0*abs(Q0) for i in 1:N+1};
    final parameter SI.Position z_node[N+1] = {height_ab*(i-1)/N for i in 1:N+1};
    final parameter SI.Position Hatm = system.p_ambient/(rho*system.g);
    final parameter SI.Position Hvap = p_vapour/(rho*system.g);
    // H + Hai = (absolute pressure - vapour pressure)/(rho*g) = gas partial pressure head
    final parameter SI.Position Hai[N+1] = {Hatm - Hvap - z_node[i] for i in 1:N+1};
    final parameter Real Cg = alpha0*A*dx*(Hatm - Hvap) "Vg*(H + Hai) = Cg at interior nodes";
    final parameter Real Ce = 0.5*Cg "Same for the half reach at a pipe end";
    final parameter SI.Position Hcap = 1e4 "Cap of the gas head at the pipe ends (keeps v > 0)";
    final parameter SI.Time dtn = 2*dt "Node time step on the staggered grid";
    final parameter Real kk = 2*dtn*psi/B;
    final parameter Real Re0 = abs(Q0)*diameter/(A*nu);
    final parameter Real Cstar = if Re0 < 2000 then 0.00476 else 7.41/Re0^(log10(14.3/Re0^0.05));
    final parameter Real kU = if not unsteadyFriction then 0 elseif k_Brunone >= 0 then k_Brunone else sqrt(Cstar)/2;

    Real v_a "Cavity volume / Ce at port_a = 1/(gas head)";
    Real v_b "Cavity volume / Ce at port_b = 1/(gas head)";
    SI.VolumeFlowRate Qpa "Flow from the port_a node into the pipe";
    SI.VolumeFlowRate Qpb "Flow from the pipe into the port_b node";

    discrete Real Qu[N+1](each start=Q0, each fixed=true);
    discrete Real Qd[N+1](each start=Q0, each fixed=true);
    discrete Real Vg[N+1](start={Cg/(H_start[i] + Hai[i]) for i in 1:N+1}, each fixed=true);
    discrete Real CpI[N+1](each start=0, each fixed=true), CmI[N+1](each start=0, each fixed=true);
    discrete Real bb[N+1](each start=0, each fixed=true), hq[N+1](each start=0, each fixed=true);
    discrete Real Qdp[N+1](each start=Q0, each fixed=true) "Qd before its last update";
    discrete Real Qup[N+1](each start=Q0, each fixed=true) "Qu before its last update";
    discrete Real Qi0[N+1](each start=Q0, each fixed=true), sg[N+1](each start=1, each fixed=true);
    discrete Real Cp(start=Hb_start + B*Q0, fixed=true);
    discrete Real Cm(start=Ha_start - B*Q0, fixed=true);
    discrete Integer cnt(start=-1, fixed=true);
    discrete Boolean upd[N+1](each start=false, each fixed=true);

  initial equation
    if cavity_a then
      v_a = 1/(Ha_start + Hai[1]);
    end if;
    if cavity_b then
      v_b = 1/(Hb_start + Hai[N+1]);
    end if;

  equation
    assert(psi >= 0.75 and psi <= 1, "psi must be in [0.75,1]: the staggered scheme diverges for psi < 0.7");
    assert(kU >= 0 and kU <= 0.3 and kU*N <= 8, "explicit Brunone term needs k <= 0.3 and k*N <= 8; reduce N or k");
    assert(alpha0 >= 1e-12 and alpha0 <= 0.1, "alpha0 must be in [1e-12, 0.1]");
    assert(min(H_start[i] + Hai[i] for i in 1:N+1) > 0,
      "initial pressure is below vapour pressure somewhere in the pipe (check p_a_start, m_flow_start, height_ab)");

    // ---- Modelica.Fluid ports ----
    port_a.p = system.p_ambient + rho*system.g*H_a;
    port_b.p = system.p_ambient + rho*system.g*(H_b - height_ab);
    Q_a = port_a.m_flow/rho;
    Q_b = -port_b.m_flow/rho;
    // isothermal pipe: stream properties are passed through without delay
    port_a.h_outflow = inStream(port_b.h_outflow);
    port_b.h_outflow = inStream(port_a.h_outflow);
    port_a.Xi_outflow = inStream(port_b.Xi_outflow);
    port_b.Xi_outflow = inStream(port_a.Xi_outflow);
    port_a.C_outflow = inStream(port_b.C_outflow);
    port_b.C_outflow = inStream(port_a.C_outflow);

    // ---- pipe ends: characteristic (held between ticks) + optional cavity ----
    Qpa = (H_a - Cm)/B;
    Qpb = (Cp - H_b)/B;
    if cavity_a then
      der(v_a) = (Qpa - Q_a)/Ce;
      H_a = 1/noEvent(max(v_a, 1/Hcap)) - Hai[1];
    else
      v_a = 0;
      Q_a = Qpa;
    end if;
    if cavity_b then
      der(v_b) = (Q_b - Qpb)/Ce;
      H_b = 1/noEvent(max(v_b, 1/Hcap)) - Hai[N+1];
    else
      v_b = 0;
      Q_b = Qpb;
    end if;
    V_cav_a = Ce*v_a;
    V_cav_b = Ce*v_b;
    for i in 1:N+1 loop
      p[i] = system.p_ambient + rho*system.g*(H[i] - z_node[i]);
    end for;

    // ---- interior nodes, updated on alternating ticks ----
    when sample(0, dt) then
      cnt = pre(cnt) + 1;
      for i in 1:N+1 loop
        upd[i] = mod((i - 1) + cnt, 2) == 0;
      end for;
      H[1]    = if upd[1] then pre(H_a) else pre(H[1]);
      Qd[1]   = if upd[1] then pre(Qpa) else pre(Qd[1]);
      Qu[1]   = if upd[1] then pre(Qpa) else pre(Qu[1]);
      Vg[1]   = 0;
      H[N+1]  = if upd[N+1] then pre(H_b) else pre(H[N+1]);
      Qu[N+1] = if upd[N+1] then pre(Qpb) else pre(Qu[N+1]);
      Qd[N+1] = if upd[N+1] then pre(Qpb) else pre(Qd[N+1]);
      Vg[N+1] = 0;
      CpI[1] = 0; CmI[1] = 0; bb[1] = 0; hq[1] = 0; Qi0[1] = 0; sg[1] = 1;
      CpI[N+1] = 0; CmI[N+1] = 0; bb[N+1] = 0; hq[N+1] = 0; Qi0[N+1] = 0; sg[N+1] = 1;
      for i in 2:N loop
        Qi0[i] = 0.5*(pre(Qu[i]) + pre(Qd[i]));
        sg[i] = if Qi0[i] >= 0 then 1 else -1;
        CpI[i] = pre(H[i-1]) + B*pre(Qd[i-1]) - R*pre(Qd[i-1])*abs(pre(Qd[i-1]))
                 - dx*kU/(system.g*A)*((pre(Qd[i-1]) - pre(Qdp[i-1]))/dtn + a*sg[i]*(Qi0[i] - pre(Qd[i-1]))/dx);
        CmI[i] = pre(H[i+1]) - B*pre(Qu[i+1]) + R*pre(Qu[i+1])*abs(pre(Qu[i+1]))
                 + dx*kU/(system.g*A)*((pre(Qu[i+1]) - pre(Qup[i+1]))/dtn + a*sg[i]*(pre(Qu[i+1]) - Qi0[i])/dx);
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
           - dx*kU/(system.g*A)*((Qd[N] - Qdp[N])/dtn + a*(if Qd[N] >= 0 then 1 else -1)*(pre(Qu[N+1]) - Qd[N])/dx) else pre(Cp);
      Cm = if upd[2] then H[2] - B*Qu[2] + R*Qu[2]*abs(Qu[2])
           + dx*kU/(system.g*A)*((Qu[2] - Qup[2])/dtn + a*(if Qu[2] >= 0 then 1 else -1)*(Qu[2] - pre(Qd[1]))/dx) else pre(Cm);
    end when;

    annotation (
      defaultComponentName="pipe",
      Icon(coordinateSystem(extent={{-100,-100},{100,100}}), graphics={
        Rectangle(extent={{-100,40},{100,-40}}, fillColor={0,127,255}, fillPattern=FillPattern.HorizontalCylinder),
        Text(extent={{-100,18},{100,-18}}, textString="MOC  N=%N", textColor={255,255,255}),
        Text(extent={{-150,90},{150,50}}, textString="%name", textColor={0,0,255}),
        Text(extent={{-150,-50},{150,-80}}, textString="L=%length")}),
      Documentation(info="<html>
<p>Weakly compressible 1D pipe solved by the Method of Characteristics on a staggered grid
(time step <code>dt = length/(N*a)</code>), with a discrete gas cavity model (DGCM) for column
separation, quasi-steady friction and optional Brunone-Vitkovsky unsteady friction.</p>
<p><b>Use notes</b></p>
<ul>
<li>Use an implicit variable-step solver (dassl, ida, cvode). Explicit fixed-step solvers diverge.</li>
<li>The start values <code>p_a_start</code> and <code>m_flow_start</code> must agree with the connected
components; <code>p_b_start</code> is computed for sizing the downstream component.</li>
<li><code>cavity_a/b</code>: a pipe end with a cavity has its pressure as a state. Do not enable it on an
end that is connected directly to a pressure boundary, and enable it on only one side of a pipe-pipe
junction.</li>
<li>Pipes connected in series should use (nearly) the same <code>dt</code>.</li>
<li>With cavitation the largest pressure spike depends on <code>alpha0</code>.</li>
<li>Odd and even <code>N</code> give different results for small <code>N</code> only. On a 1000 m test pipe the
peak head of N and N+1 differed by up to 20 % at N=20, by 0.1 % (alpha0=1e-6 and 1e-5) or 7 % (alpha0=1e-7)
at N=40, and by at most 2 % at N=160 and 320. The mean waveform difference halves when N is doubled.</li>
</ul>
</html>"));
  end Pipe;

  package Examples
    extends Modelica.Icons.ExamplesPackage;

    model ValveClosure "Reservoir - MOC pipe - closing valve - downstream tank"
      extends Modelica.Icons.Example;
      import SI = Modelica.Units.SI;
      replaceable package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
      inner Modelica.Fluid.System system annotation (Placement(transformation(extent={{-90,60},{-70,80}})));
      parameter SI.AbsolutePressure p_up = 11e5 "Reservoir pressure";
      parameter SI.AbsolutePressure p_down = 101325 "Pressure behind the valve";
      parameter SI.MassFlowRate m_flow0 = 200 "Initial flow";
      parameter SI.Time t_close = 1 "Start of closure";
      parameter SI.Time T_close = 0.02 "Closure duration (linear)";
      Modelica.Fluid.Sources.Boundary_pT reservoir(redeclare package Medium = Medium, p=p_up, nPorts=1)
        annotation (Placement(transformation(extent={{-90,-10},{-70,10}})));
      MOCPipe.Pipe pipe(redeclare package Medium = Medium, length=1000, diameter=0.5, thickness=0.01,
        N=40, p_a_start=p_up, m_flow_start=m_flow0)
        annotation (Placement(transformation(extent={{-40,-20},{0,20}})));
      Modelica.Fluid.Valves.ValveIncompressible valve(redeclare package Medium = Medium,
        m_flow_nominal=m_flow0, dp_nominal=pipe.p_b_start - p_down)
        annotation (Placement(transformation(extent={{20,-10},{40,10}})));
      Modelica.Fluid.Sources.Boundary_pT tank(redeclare package Medium = Medium, p=p_down, nPorts=1)
        annotation (Placement(transformation(extent={{90,-10},{70,10}})));
      Modelica.Blocks.Sources.RealExpression opening(y=max(0, min(1, 1 - (time - t_close)/T_close))) "linear closure"
        annotation (Placement(transformation(extent={{0,40},{20,60}})));
    equation
      connect(reservoir.ports[1], pipe.port_a) annotation (Line(points={{-70,0},{-40,0}}, color={0,127,255}));
      connect(pipe.port_b, valve.port_a) annotation (Line(points={{0,0},{20,0}}, color={0,127,255}));
      connect(valve.port_b, tank.ports[1]) annotation (Line(points={{40,0},{70,0}}, color={0,127,255}));
      connect(opening.y, valve.opening) annotation (Line(points={{21,50},{30,50},{30,8}}, color={0,0,127}));
      annotation (experiment(StartTime=0, StopTime=10, Interval=0.005, Tolerance=1e-6));
    end ValveClosure;

    model FlowSourceClosure "Small-diameter test rig; the flow at the outlet is ramped to zero"
      extends Modelica.Icons.Example;
      import SI = Modelica.Units.SI;
      replaceable package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
      inner Modelica.Fluid.System system(g=9.81) annotation (Placement(transformation(extent={{-90,60},{-70,80}})));
      parameter SI.Density rho = 1000;
      parameter SI.Height H_res = 22 "Reservoir head (gauge)";
      parameter SI.MassFlowRate m_flow0 = rho*0.3*Modelica.Constants.pi*0.022^2/4;
      parameter SI.Time T_close = 0.009;
      Modelica.Fluid.Sources.Boundary_pT reservoir(redeclare package Medium = Medium,
        p=system.p_ambient + rho*system.g*H_res, nPorts=1)
        annotation (Placement(transformation(extent={{-90,-10},{-70,10}})));
      MOCPipe.Pipe pipe(redeclare package Medium = Medium, length=37.2, diameter=0.022, height_ab=2.03,
        a=1319, rho=rho, f=0.0245, N=32, alpha0=1e-6, p_a_start=system.p_ambient + rho*system.g*H_res,
        m_flow_start=m_flow0)
        annotation (Placement(transformation(extent={{-40,-20},{0,20}})));
      Modelica.Fluid.Sources.MassFlowSource_T outlet(redeclare package Medium = Medium,
        use_m_flow_in=true, nPorts=1)
        annotation (Placement(transformation(extent={{60,-10},{40,10}})));
      Modelica.Blocks.Sources.Ramp flowRamp(height=m_flow0, offset=-m_flow0, duration=T_close, startTime=1)
        annotation (Placement(transformation(extent={{90,20},{70,40}})));
    equation
      connect(reservoir.ports[1], pipe.port_a) annotation (Line(points={{-70,0},{-40,0}}, color={0,127,255}));
      connect(pipe.port_b, outlet.ports[1]) annotation (Line(points={{0,0},{40,0}}, color={0,127,255}));
      connect(flowRamp.y, outlet.m_flow_in) annotation (Line(points={{69,30},{64,30},{64,8},{60,8}}, color={0,0,127}));
      annotation (experiment(StartTime=0, StopTime=3, Interval=0.001, Tolerance=1e-6));
    end FlowSourceClosure;

    model TwoPipesInSeries "Reservoir - two MOC pipes - closing valve - tank (equal time steps)"
      extends Modelica.Icons.Example;
      import SI = Modelica.Units.SI;
      replaceable package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
      inner Modelica.Fluid.System system annotation (Placement(transformation(extent={{-90,60},{-70,80}})));
      parameter SI.AbsolutePressure p_up = 11e5;
      parameter SI.AbsolutePressure p_down = 101325;
      parameter SI.MassFlowRate m_flow0 = 200;
      Modelica.Fluid.Sources.Boundary_pT reservoir(redeclare package Medium = Medium, p=p_up, nPorts=1)
        annotation (Placement(transformation(extent={{-90,-10},{-70,10}})));
      MOCPipe.Pipe pipe1(redeclare package Medium = Medium, length=500, diameter=0.5, thickness=0.01,
        N=20, cavity_b=true, p_a_start=p_up, m_flow_start=m_flow0)
        annotation (Placement(transformation(extent={{-55,-20},{-25,20}})));
      MOCPipe.Pipe pipe2(redeclare package Medium = Medium, length=500, diameter=0.5, thickness=0.01,
        N=20, cavity_a=false, p_a_start=pipe1.p_b_start, m_flow_start=m_flow0)
        annotation (Placement(transformation(extent={{-10,-20},{20,20}})));
      Modelica.Fluid.Valves.ValveIncompressible valve(redeclare package Medium = Medium,
        m_flow_nominal=m_flow0, dp_nominal=pipe2.p_b_start - p_down)
        annotation (Placement(transformation(extent={{35,-10},{55,10}})));
      Modelica.Fluid.Sources.Boundary_pT tank(redeclare package Medium = Medium, p=p_down, nPorts=1)
        annotation (Placement(transformation(extent={{90,-10},{70,10}})));
      Modelica.Blocks.Sources.RealExpression opening(y=max(0, min(1, 1 - (time - 1)/0.02))) "linear closure"
        annotation (Placement(transformation(extent={{10,40},{30,60}})));
    equation
      connect(reservoir.ports[1], pipe1.port_a) annotation (Line(points={{-70,0},{-55,0}}, color={0,127,255}));
      connect(pipe1.port_b, pipe2.port_a) annotation (Line(points={{-25,0},{-10,0}}, color={0,127,255}));
      connect(pipe2.port_b, valve.port_a) annotation (Line(points={{20,0},{35,0}}, color={0,127,255}));
      connect(valve.port_b, tank.ports[1]) annotation (Line(points={{55,0},{70,0}}, color={0,127,255}));
      connect(opening.y, valve.opening) annotation (Line(points={{31,50},{45,50},{45,8}}, color={0,0,127}));
      annotation (experiment(StartTime=0, StopTime=10, Interval=0.005, Tolerance=1e-6));
    end TwoPipesInSeries;
  end Examples;

  annotation (uses(Modelica(version="4.1.0")));
end MOCPipe;
