within TRANSFORMTest.Fluid.Volumes;
model Separators_TwoInflows "Liquid taken out by three separators with inflow on both sides"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  parameter SI.Pressure p_start=8e5;
  parameter Medium.SaturationProperties sat=Medium.setSat_p(p_start);
  parameter Real x=0.7 "Steam quality";
  parameter SI.SpecificEnthalpy h_start=(1 - x)*Medium.bubbleEnthalpy(sat) + x*Medium.dewEnthalpy(sat);
  SI.MassFlowRate m_flow_b=1.5 - 3*time "Flow into the second side: first in, then out";
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.Separator separator(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=2000),
    p_start=p_start,
    use_T_start=false,
    h_start=h_start,
    nPorts_a=2,
    nPorts_b=1,
    eta_sep=0.9,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.Volumes.Separator_2phaseOnly separator_2phaseOnly(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=2000),
    p_start=p_start,
    use_T_start=false,
    h_start=h_start,
    nPorts_a=2,
    nPorts_b=1,
    eta_sep=0.9,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.Volumes.MoistureSeparator moistureSeparator(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=2000),
    p_start=p_start,
    use_T_start=false,
    h_start=h_start,
    eta_sep=0.9,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation (Placement(transformation(extent={{40,-10},{60,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h source_a[5](
    redeclare each package Medium = Medium,
    m_flow={2,-0.5,2,-0.5,2},
    each h=h_start,
    each nPorts=1) "First side: one port in, one out" annotation (Placement(transformation(extent={{-100,40},{-80,60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h source_b[3](
    redeclare each package Medium = Medium,
    each use_m_flow_in=true,
    each h=h_start,
    each nPorts=1) "Second side" annotation (Placement(transformation(extent={{100,40},{80,60}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph drain(
    redeclare package Medium = Medium,
    p=1e5,
    h=Medium.bubbleEnthalpy(sat),
    nPorts=3) annotation (Placement(transformation(extent={{-100,-60},{-80,-40}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={separator.port_Liquid.m_flow,separator_2phaseOnly.port_Liquid.m_flow,moistureSeparator.port_Liquid.m_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  source_b.m_flow_in = fill(m_flow_b, 3);
  connect(source_a[1].ports[1], separator.port_a[1]) annotation (Line(points={{-80,50},{-70,50},{-70,0},{-56,0}}, color={0,127,255}));
  connect(source_a[2].ports[1], separator.port_a[2]) annotation (Line(points={{-80,50},{-70,50},{-70,0},{-56,0}}, color={0,127,255}));
  connect(source_a[3].ports[1], separator_2phaseOnly.port_a[1]) annotation (Line(points={{-80,50},{-20,50},{-20,0},{-6,0}}, color={0,127,255}));
  connect(source_a[4].ports[1], separator_2phaseOnly.port_a[2]) annotation (Line(points={{-80,50},{-20,50},{-20,0},{-6,0}}, color={0,127,255}));
  connect(source_a[5].ports[1], moistureSeparator.port_a) annotation (Line(points={{-80,50},{30,50},{30,0},{44,0}}, color={0,127,255}));
  connect(source_b[1].ports[1], separator.port_b[1]) annotation (Line(points={{80,50},{70,50},{70,30},{-30,30},{-30,0},{-44,0}}, color={0,127,255}));
  connect(source_b[2].ports[1], separator_2phaseOnly.port_b[1]) annotation (Line(points={{80,50},{70,50},{70,30},{20,30},{20,0},{6,0}}, color={0,127,255}));
  connect(source_b[3].ports[1], moistureSeparator.port_b) annotation (Line(points={{80,50},{70,50},{70,0},{56,0}}, color={0,127,255}));
  connect(separator.port_Liquid, drain.ports[1]) annotation (Line(points={{-54,-4},{-54,-50},{-80,-50}}, color={0,127,255}));
  connect(separator_2phaseOnly.port_Liquid, drain.ports[2]) annotation (Line(points={{-4,-4},{-4,-50},{-80,-50}}, color={0,127,255}));
  connect(moistureSeparator.port_Liquid, drain.ports[3]) annotation (Line(points={{46,-4},{46,-50},{-80,-50}}, color={0,127,255}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Separator</code>, <code>Separator_2phaseOnly</code> and <code>MoistureSeparator</code> with more than one inflow. Steam of
quality 0.7 enters at 2 kg/s on the first side; on the second side the flow goes from 1.5 kg/s in to 1.5 kg/s out. The first two also have an outlet on the
first side. The volumes are so large that their state stays.</p>
<p>x[1] to x[3]: flow at <code>port_Liquid</code> of the three models.</p>
<p>Status: validated (reference: 0.9 of the liquid in all that flows in, by hand).</p>
</html>"));
end Separators_TwoInflows;
