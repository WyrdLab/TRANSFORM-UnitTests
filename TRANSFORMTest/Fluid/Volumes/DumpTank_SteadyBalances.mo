within TRANSFORMTest.Fluid.Volumes;
model DumpTank_SteadyBalances "Tanks with a steady energy balance while the mass changes, and one with a steady mass balance"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  package Salt = TRANSFORM.Media.Fluids.FLiNaK.LinearFLiNaK_pT;
  parameter SI.Power Q=5e4;
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.DumpTank filling(
    redeclare package Medium = Medium,
    A=3,
    level_start=2,
    T_start=290,
    Q_gen=Q,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    massDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "More flows in than out, heated" annotation (Placement(transformation(extent={{-80,10},{-60,30}})));
  TRANSFORM.Fluid.Volumes.DumpTank filling_salt(
    redeclare package Medium = Salt,
    A=3,
    level_start=2,
    T_start=850,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    massDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "The same without heat, for a medium with another zero of enthalpy" annotation (Placement(transformation(extent={{-30,10},{-10,30}})));
  TRANSFORM.Fluid.Volumes.DumpTank draining(
    redeclare package Medium = Medium,
    A=3,
    level_start=2,
    T_start=290,
    Q_gen=2e3,
    use_HeatPort=true,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    massDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "Flow out only, cooled through the heat port" annotation (Placement(transformation(extent={{20,10},{40,30}})));
  TRANSFORM.Fluid.Volumes.DumpTank steadyMass(
    redeclare package Medium = Medium,
    A=3,
    level_start=2,
    T_start=290,
    Q_gen=Q,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=Modelica.Fluid.Types.Dynamics.SteadyState) annotation (Placement(transformation(extent={{70,10},{90,30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(
    redeclare package Medium = Medium,
    m_flow=2,
    T=300,
    nPorts=1) annotation (Placement(transformation(extent={{-100,50},{-80,70}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_salt(
    redeclare package Medium = Salt,
    m_flow=2,
    T=900,
    nPorts=1) annotation (Placement(transformation(extent={{-50,50},{-30,70}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_steadyMass(
    redeclare package Medium = Medium,
    m_flow=2,
    T=300,
    nPorts=1) annotation (Placement(transformation(extent={{40,50},{60,70}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T drain(
    redeclare package Medium = Medium,
    m_flow=-1.25,
    T=300,
    nPorts=1) annotation (Placement(transformation(extent={{-100,-30},{-80,-10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T drain_salt(
    redeclare package Medium = Salt,
    m_flow=-1.25,
    T=900,
    nPorts=1) annotation (Placement(transformation(extent={{-50,-30},{-30,-10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T drain_draining(
    redeclare package Medium = Medium,
    m_flow=-1.25,
    T=300,
    nPorts=1) annotation (Placement(transformation(extent={{0,-30},{20,-10}})));
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Convection convection(alpha=20, surfaceArea=10) annotation (Placement(transformation(extent={{54,14},{66,26}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature surroundings(T=320) annotation (Placement(transformation(extent={{54,-16},{66,-4}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance(redeclare package Medium = Medium, R=1000) annotation (Placement(transformation(extent={{70,-40},{90,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph sink(
    redeclare package Medium = Medium,
    p=1.2e5,
    h=1e5,
    nPorts=1) "Sets the level through the pressure at the bottom" annotation (Placement(transformation(extent={{70,-80},{90,-60}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={filling.T,filling.m/1e3,filling_salt.T,draining.T,draining.m/1e3,steadyMass.h/1e3,steadyMass.m/1e3})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source.ports[1], filling.port_a) annotation (Line(points={{-80,60},{-70,60},{-70,28.4}}, color={0,127,255}));
  connect(source_salt.ports[1], filling_salt.port_a) annotation (Line(points={{-30,60},{-20,60},{-20,28.4}}, color={0,127,255}));
  connect(source_steadyMass.ports[1], steadyMass.port_a) annotation (Line(points={{60,60},{80,60},{80,28.4}}, color={0,127,255}));
  connect(drain.ports[1], filling.port_b) annotation (Line(points={{-80,-20},{-70,-20},{-70,11.6}}, color={0,127,255}));
  connect(drain_salt.ports[1], filling_salt.port_b) annotation (Line(points={{-30,-20},{-20,-20},{-20,11.6}}, color={0,127,255}));
  connect(drain_draining.ports[1], draining.port_b) annotation (Line(points={{20,-20},{30,-20},{30,11.6}}, color={0,127,255}));
  connect(draining.heatPort, convection.port_a) annotation (Line(points={{38.4,20},{55.8,20}}, color={191,0,0}));
  connect(convection.port_b, surroundings.port) annotation (Line(points={{64.2,20},{70,20},{70,-10},{66,-10}}, color={191,0,0}));
  connect(steadyMass.port_b, resistance.port_a) annotation (Line(points={{80,11.6},{80,0},{64,0},{64,-30},{73,-30}}, color={0,127,255}));
  connect(resistance.port_b, sink.ports[1]) annotation (Line(points={{87,-30},{96,-30},{96,-70},{90,-70}}, color={0,127,255}));
  annotation (experiment(StopTime=2000, Interval=10, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>energyDynamics</code> and <code>massDynamics</code> of <code>TRANSFORM.Fluid.Volumes.DumpTank</code> when they differ.</p>
<p>x[1], x[2]: temperature and mass (t) with a steady energy balance: 2 kg/s of water at 300 K flows in, 1.25 kg/s out, 50 kW of heat.
x[3]: temperature of a molten salt with the same flows, 900 K at the inlet and no heat. x[4], x[5]: temperature and mass of a tank that only
drains, with 2 kW of heat and 200 W/K to surroundings at 320 K. x[6], x[7]: enthalpy (kJ/kg) and mass with a steady mass balance; the pressure
at the outlet fixes the head of the liquid, and with it the mass.</p>
<p>Status: validated (reference: what leaves takes the enthalpy of the tank with it, so <code>m_flow_in*(h_in - h) + Q = 0</code> whatever the
zero of enthalpy is; <code>m*dh/dt = m_flow*(h_in - h) + Q</code>; by hand).</p>
</html>"));
end DumpTank_SteadyBalances;
