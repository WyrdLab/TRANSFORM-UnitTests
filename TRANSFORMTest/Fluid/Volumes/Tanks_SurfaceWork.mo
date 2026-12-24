within TRANSFORMTest.Fluid.Volumes;
model Tanks_SurfaceWork "Three tanks at constant surface pressure, filled and emptied while heated"
  extends TRANSFORM.Icons.Example;
  package Water = Modelica.Media.Water.StandardWater;
  package Air = Modelica.Media.Air.SimpleAir "Ideal gas";
  package Simple = Modelica.Media.Water.ConstantPropertyLiquidWater "Incompressible, singleState = true";
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.ExpansionTank_1Port tank_water(
    redeclare package Medium = Water,
    A=2,
    V0=0.1,
    level_start=1.5,
    p_start=100e5,
    T_start=400,
    Q_gen=4e5,
    massDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation (Placement(transformation(extent={{-70,10},{-50,30}})));
  TRANSFORM.Fluid.Volumes.ExpansionTank tank_air(
    redeclare package Medium = Air,
    A=2,
    level_start=1.5,
    p_start=5e5,
    T_start=300,
    Q_gen=4e3,
    massDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation (Placement(transformation(extent={{-10,10},{10,30}})));
  TRANSFORM.Fluid.Volumes.DumpTank tank_simple(
    redeclare package Medium = Simple,
    A=2,
    V0=0.1,
    level_start=1.5,
    p_start=100e5,
    T_start=300,
    Q_gen=4e5,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation (Placement(transformation(extent={{50,10},{70,30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h source_water(
    redeclare package Medium = Water,
    use_m_flow_in=true,
    h=5.4e5,
    nPorts=1) annotation (Placement(transformation(extent={{-70,-50},{-50,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h source_air(
    redeclare package Medium = Air,
    use_m_flow_in=true,
    h=Air.specificEnthalpy_pTX(5e5, 310, Air.X_default),
    nPorts=1) annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h source_simple(
    redeclare package Medium = Simple,
    use_m_flow_in=true,
    h=Simple.specificEnthalpy_pTX(100e5, 310, Simple.X_default),
    nPorts=1) annotation (Placement(transformation(extent={{50,-50},{70,-30}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={tank_water.state_liquid.T - 400,tank_air.state_liquid.T - 300,tank_simple.T - 300,tank_water.level,tank_air.level,tank_simple.level})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  source_water.m_flow_in = if time < 50 then 30 else -30;
  source_air.m_flow_in = if time < 50 then 0.3 else -0.3;
  source_simple.m_flow_in = if time < 50 then 30 else -30;
  connect(source_water.ports[1], tank_water.port) annotation (Line(points={{-50,-40},{-50,0},{-60,0},{-60,11.6}}, color={0,127,255}));
  connect(source_air.ports[1], tank_air.port_a) annotation (Line(points={{10,-40},{10,0},{-7,0},{-7,14}}, color={0,127,255}));
  connect(source_simple.ports[1], tank_simple.port_b) annotation (Line(points={{70,-40},{70,0},{60,0},{60,11.6}}, color={0,127,255}));
  annotation (experiment(StopTime=100, Interval=0.5, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the energy balance of <code>ExpansionTank_1Port</code> (water at 100 bar), <code>ExpansionTank</code> (an ideal gas at
5 bar) and <code>DumpTank</code> (a liquid of constant density with <code>singleState = true</code>): each is filled for 50 s and emptied for 50 s, with
constant heating.</p>
<p>x[1] to x[3]: temperature rise since the start. x[4] to x[6]: level.</p>
<p>Status: validated (reference: at constant pressure the enthalpy changes only with the heat and with the enthalpy of the inflow,
<code>m*dh/dt = Q + m_flow_in*(h_in - h)</code>, solved outside Modelica with water properties of another code).</p>
</html>"));
end Tanks_SurfaceWork;
