within TRANSFORMTest.Fluid.Volumes;
model Separators_Efficiency "Share of the liquid that three separators take out of wet steam"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  model Size = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=2);
  parameter SI.Pressure p_out=10e5 "Pressure behind the separators";
  parameter SI.MassFlowRate m_flow=100 "Wet steam";
  parameter Real eta_sep=0.95;
  Real x=0.7 + 0.2*min(1, time/50) "Quality of the steam at 10 bar";
  final parameter SI.SpecificEnthalpy h_l=Medium.bubbleEnthalpy(Medium.setSat_p(p_out));
  final parameter SI.SpecificEnthalpy h_v=Medium.dewEnthalpy(Medium.setSat_p(p_out));
  SI.SpecificEnthalpy h=h_l + x*(h_v - h_l);
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.Separator separator(
    redeclare package Medium = Medium,
    redeclare model Geometry = Size,
    p_start=p_out,
    use_T_start=false,
    h_start=h_v,
    eta_sep=eta_sep,
    nPorts_a=1,
    nPorts_b=1) annotation (Placement(transformation(extent={{-50,-10},{-30,10}})));
  TRANSFORM.Fluid.Volumes.Separator_2phaseOnly separator_2phaseOnly(
    redeclare package Medium = Medium,
    redeclare model Geometry = Size,
    p_start=p_out,
    use_T_start=false,
    h_start=h_v,
    eta_sep=eta_sep,
    nPorts_a=1,
    nPorts_b=1) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.Volumes.MoistureSeparator moistureSeparator(
    redeclare package Medium = Medium,
    redeclare model Geometry = Size,
    p_start=p_out,
    use_T_start=false,
    h_start=h_v,
    eta_sep=eta_sep) annotation (Placement(transformation(extent={{30,-10},{50,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h source[3](
    redeclare each package Medium = Medium,
    each m_flow=m_flow,
    each use_h_in=true,
    each nPorts=1) annotation (Placement(transformation(extent={{-100,40},{-80,60}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance[3](redeclare each package Medium = Medium, each R=10)
    annotation (Placement(transformation(extent={{60,40},{80,60}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph sink(
    redeclare package Medium = Medium,
    p=p_out,
    h=h_v,
    nPorts=3) annotation (Placement(transformation(extent={{100,0},{80,20}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph drain(
    redeclare package Medium = Medium,
    p=1e5,
    h=1e5,
    nPorts=3) annotation (Placement(transformation(extent={{-100,-60},{-80,-40}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=3,
    x=-{separator.port_Liquid.m_flow,separator_2phaseOnly.port_Liquid.m_flow,moistureSeparator.port_Liquid.m_flow},
    x_reference=fill(eta_sep*(1 - x)*m_flow, 3)) annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  source.h_in = fill(h, 3);
  connect(source[1].ports[1], separator.port_a[1]) annotation (Line(points={{-80,50},{-60,50},{-60,0},{-46,0}}, color={0,127,255}));
  connect(source[2].ports[1], separator_2phaseOnly.port_a[1]) annotation (Line(points={{-80,50},{-20,50},{-20,0},{-6,0}}, color={0,127,255}));
  connect(source[3].ports[1], moistureSeparator.port_a) annotation (Line(points={{-80,50},{20,50},{20,0},{34,0}}, color={0,127,255}));
  connect(separator.port_b[1], resistance[1].port_a) annotation (Line(points={{-34,0},{-26,0},{-26,30},{56,30},{56,50},{63,50}}, color={0,127,255}));
  connect(separator_2phaseOnly.port_b[1], resistance[2].port_a) annotation (Line(points={{6,0},{14,0},{14,30},{56,30},{56,50},{63,50}}, color={0,127,255}));
  connect(moistureSeparator.port_b, resistance[3].port_a) annotation (Line(points={{46,0},{56,0},{56,50},{63,50}}, color={0,127,255}));
  connect(resistance.port_b, sink.ports) annotation (Line(points={{77,50},{84,50},{84,30},{70,30},{70,10},{80,10}}, color={0,127,255}));
  connect(separator.port_Liquid, drain.ports[1]) annotation (Line(points={{-44,-4},{-44,-50},{-80,-50}}, color={0,127,255}));
  connect(separator_2phaseOnly.port_Liquid, drain.ports[2]) annotation (Line(points={{-4,-4},{-4,-50},{-80,-50}}, color={0,127,255}));
  connect(moistureSeparator.port_Liquid, drain.ports[3]) annotation (Line(points={{36,-4},{36,-50},{-80,-50}}, color={0,127,255}));
  annotation (experiment(StopTime=100, Interval=0.5, Tolerance=1e-07, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>eta_sep</code> of <code>Separator</code>, <code>Separator_2phaseOnly</code> and <code>MoistureSeparator</code>. Each takes in
100 kg/s of wet steam whose quality rises from 0.7 to 0.9.</p>
<p>x[1] to x[3]: liquid out of <code>port_Liquid</code> of the three models.</p>
<p>Status: validated for the end of the run (reference: the fraction 0.95 of the liquid that flows in, 9.5 kg/s, by hand).</p>
</html>"));
end Separators_Efficiency;
