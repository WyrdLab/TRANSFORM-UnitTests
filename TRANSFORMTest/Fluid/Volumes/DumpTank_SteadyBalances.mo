within TRANSFORMTest.Fluid.Volumes;
model DumpTank_SteadyBalances "A tank with a steady energy balance and one with a steady mass balance"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  parameter SI.MassFlowRate m_flow=2 "Flow into each tank";
  parameter SI.SpecificEnthalpy h_in=1e5;
  parameter SI.Power Q=5e4;
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.DumpTank steadyEnergy(
    redeclare package Medium = Medium,
    A=3,
    level_start=2,
    T_start=290,
    Q_gen=Q,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    massDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.Volumes.DumpTank steadyMass(
    redeclare package Medium = Medium,
    A=3,
    level_start=2,
    T_start=290,
    Q_gen=Q,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=Modelica.Fluid.Types.Dynamics.SteadyState) annotation (Placement(transformation(extent={{40,-10},{60,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h source[2](
    redeclare each package Medium = Medium,
    each m_flow=m_flow,
    each h=h_in,
    each nPorts=1) annotation (Placement(transformation(extent={{-10,40},{10,60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h drain(
    redeclare package Medium = Medium,
    m_flow=-1.25,
    h=h_in,
    nPorts=1) "Less than what enters" annotation (Placement(transformation(extent={{-90,-60},{-70,-40}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance(redeclare package Medium = Medium, R=1000) annotation (Placement(transformation(extent={{40,-60},{60,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph sink(
    redeclare package Medium = Medium,
    p=1.2e5,
    h=h_in,
    nPorts=1) "Sets the level through the pressure at the bottom" annotation (Placement(transformation(extent={{100,-60},{80,-40}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={steadyEnergy.h/1e3,steadyEnergy.m/1e3,steadyMass.h/1e3,steadyMass.m/1e3})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source[1].ports[1], steadyEnergy.port_a) annotation (Line(points={{10,50},{20,50},{20,30},{-50,30},{-50,8.4}}, color={0,127,255}));
  connect(source[2].ports[1], steadyMass.port_a) annotation (Line(points={{10,50},{50,50},{50,8.4}}, color={0,127,255}));
  connect(drain.ports[1], steadyEnergy.port_b) annotation (Line(points={{-70,-50},{-50,-50},{-50,-8.4}}, color={0,127,255}));
  connect(steadyMass.port_b, resistance.port_a) annotation (Line(points={{50,-8.4},{50,-30},{30,-30},{30,-50},{43,-50}}, color={0,127,255}));
  connect(resistance.port_b, sink.ports[1]) annotation (Line(points={{57,-50},{80,-50}}, color={0,127,255}));
  annotation (experiment(StopTime=2000, Interval=10, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>energyDynamics</code> and <code>massDynamics</code> of <code>TRANSFORM.Fluid.Volumes.DumpTank</code> when they differ. Water
enters both tanks at 2 kg/s and is heated with 50 kW.</p>
<p>x[1], x[2]: enthalpy (kJ/kg) and mass (t) with a steady energy balance; 1.25 kg/s leaves, so the tank fills. x[3], x[4]: the same with a steady mass
balance; the pressure at the outlet fixes the head of the liquid, and with it the mass.</p>
<p>Status: validated (reference: <code>h = (m_flow_in*h_in + Q)/m_flow_out</code> and <code>m*dh/dt = m_flow*(h_in - h) + Q</code>, by hand).</p>
</html>"));
end DumpTank_SteadyBalances;
