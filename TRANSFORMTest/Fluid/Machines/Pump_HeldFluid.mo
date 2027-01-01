within TRANSFORMTest.Fluid.Machines;
model Pump_HeldFluid "Pumps that hold moist air: balances of mass, energy, moisture and a trace substance, and start values"
  extends TRANSFORM.Icons.Example;
  // What a pump holds must be what it held at the start plus what flowed in less what flowed out. The flows are
  // taken at the ports and integrated here, apart from the balances of the pump.
  package Medium = Modelica.Media.Air.MoistAir (extraPropertiesNames={"tracer"}, C_nominal={1e-3});
  constant SI.Temperature T_start=350 "Start temperature of the air held";
  constant Real X_start=0.02 "Start moisture of the air held";
  constant Real C_start=2e-3 "Start concentration of the air held";
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  Modelica.Blocks.Sources.Ramp r(
    height=1,
    duration=4,
    offset=0,
    startTime=4) "0 to 1: change of what enters"
    annotation (Placement(transformation(extent={{-100,40},{-80,60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source[2](
    redeclare each package Medium = Medium,
    each use_m_flow_in=true,
    each use_T_in=true,
    each use_X_in=true,
    each use_C_in=true,
    each nPorts=1) annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.Machines.Pump pump[2](
    redeclare each package Medium = Medium,
    each V=0.1,
    energyDynamics={Modelica.Fluid.Types.Dynamics.FixedInitial,Modelica.Fluid.Types.Dynamics.DynamicFreeInitial},
    each p_a_start=1e5,
    each p_b_start=1.01e5,
    each T_start=T_start,
    each X_start={X_start,1 - X_start},
    each C_start={C_start},
    each m_flow_start=0.1,
    each N_nominal=1500,
    each dp_nominal=1000,
    each m_flow_nominal=0.1,
    each d_nominal=1) "Start values held fixed, and as guesses"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet[2](
    redeclare each package Medium = Medium,
    each p=1.01e5,
    each T=300,
    each nPorts=1) annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  Real m_in[2](each unit="kg", each start=0, each fixed=true) "Mass that flowed in, net";
  SI.Energy U_in[2](each start=0, each fixed=true) "Energy that flowed in, net, with the shaft";
  Real mX_in[2](each unit="kg", each start=0, each fixed=true) "Moisture that flowed in, net";
  Real mC_in[2](each start=0, each fixed=true) "Trace substance that flowed in, net";
  parameter SI.Mass m_0[2](each fixed=false) "Held at the start";
  parameter SI.Energy U_0[2](each fixed=false) "Held at the start";
  parameter SI.Mass mX_0[2](each fixed=false) "Held at the start";
  parameter Real mC_0[2](each fixed=false) "Held at the start";
  Real e_m=max(abs(pump.V .* pump.medium.d - m_0 - m_in))/0.1 "Error of the mass, over 0.1 kg";
  Real e_U=max(abs(pump.V .* pump.medium.d .* pump.medium.u - U_0 - U_in))/3000
    "Error of the energy, over what 0.1 kg takes up in 40 K";
  Real e_X=max({abs(pump[i].V*pump[i].medium.d*pump[i].medium.Xi[1] - mX_0[i] - mX_in[i]) for i in 1:2})/2e-3
    "Error of the moisture, over 2 g";
  Real e_C=max({abs(pump[i].V*pump[i].medium.d*pump[i].C[1] - mC_0[i] - mC_in[i]) for i in 1:2})/2e-4
    "Error of the trace substance, over what is held at the start";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={e_m,e_U,e_X,e_C,pump[1].medium.T,pump[2].medium.T,
        pump[1].medium.Xi[1],pump[1].C[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
initial equation
  for i in 1:2 loop
    m_0[i] = pump[i].V*pump[i].medium.d;
    U_0[i] = m_0[i]*pump[i].medium.u;
    mX_0[i] = m_0[i]*pump[i].medium.Xi[1];
    mC_0[i] = m_0[i]*pump[i].C[1];
  end for;
equation
  for i in 1:2 loop
    source[i].m_flow_in = 0.1*(1 + r.y);
    source[i].T_in = 300 + 40*r.y;
    source[i].X_in = {0.005 + 0.01*r.y,0.995 - 0.01*r.y};
    source[i].C_in = {1e-3*(1 + 3*r.y)};
    der(m_in[i]) = pump[i].port_a.m_flow + pump[i].port_b.m_flow;
    der(U_in[i]) = pump[i].port_a.m_flow*actualStream(pump[i].port_a.h_outflow) + pump[i].port_b.m_flow*actualStream(
      pump[i].port_b.h_outflow) + pump[i].W;
    der(mX_in[i]) = pump[i].port_a.m_flow*actualStream(pump[i].port_a.Xi_outflow[1]) + pump[i].port_b.m_flow*
      actualStream(pump[i].port_b.Xi_outflow[1]);
    der(mC_in[i]) = pump[i].port_a.m_flow*actualStream(pump[i].port_a.C_outflow[1]) + pump[i].port_b.m_flow*
      actualStream(pump[i].port_b.C_outflow[1]);
    connect(source[i].ports[1], pump[i].port_a) annotation (Line(points={{-40,0},{-10,0}}, color={0,127,255}));
    connect(pump[i].port_b, outlet[i].ports[1]) annotation (Line(points={{10,0},{40,0}}, color={0,127,255}));
  end for;
  annotation (experiment(StopTime=12, Interval=0.05, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test of two <code>Pump</code> that hold 0.1 m3 of moist air with a trace substance, one with its start values
held fixed, one with them as guesses. Flow, temperature, moisture and concentration of the air that enters rise between 4
and 8 s.</p>
<p>x[1] to x[4]: mass, energy, moisture and trace substance held, less what was held at the start and what flowed in since,
over a typical amount. x[5], x[6]: temperature in the two pumps, K. x[7], x[8]: moisture and concentration in the first.</p>
<p>Status: validated (reference: conservation of mass, energy, moisture and trace substance; the start values given).</p>
</html>"));
end Pump_HeldFluid;
