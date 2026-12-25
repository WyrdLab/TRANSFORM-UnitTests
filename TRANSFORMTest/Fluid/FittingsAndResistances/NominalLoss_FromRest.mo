within TRANSFORMTest.Fluid.FittingsAndResistances;
model NominalLoss_FromRest "Pressure drop that belongs to a flow that starts from zero"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  parameter SI.Time t_ref=1 "Unit of time";
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{60,80},{80,100}})));
  Modelica.Blocks.Sources.RealExpression m_flow(y=0.5*time/t_ref) "Mass flow rate" annotation (Placement(transformation(extent={{-80,-2},{-60,18}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(redeclare package Medium = Medium, use_m_flow_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-40,-10},{-20,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.NominalLoss loss(redeclare package Medium = Medium, dp_nominal=1e4, m_flow_nominal=1)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(redeclare package Medium = Medium, p=1e5, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{40,-10},{20,10}})));
  Real dp_rate(unit="Pa/s")=der(loss.dp) "Rate of the pressure drop";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={loss.dp,dp_rate})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(m_flow.y, source.m_flow_in) annotation (Line(points={{-59,8},{-40,8}}, color={0,0,127}));
  connect(source.ports[1], loss.port_a) annotation (Line(points={{-20,0},{-7,0}}, color={0,127,255}));
  connect(loss.port_b, sink.ports[1]) annotation (Line(points={{7,0},{20,0}}, color={0,127,255}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>NominalLoss</code> with <code>from_dp = true</code> when the flow is given and starts from zero, where the smoothed root
<code>Math.regRoot_cinterp</code> must have its slope. The tool solves for the pressure drop and differentiates it.</p>
<p>x[1]: pressure drop. x[2]: its rate of change.</p>
<p>Status: validated (reference: square law through the nominal point, and below 1 % of the nominal pressure drop the cubic that joins it with the
same value and slope; solved outside Modelica).</p>
</html>"));
end NominalLoss_FromRest;
