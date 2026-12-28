within TRANSFORMTest.HeatAndMassTransfer.Resistances;
model ConvectionMedia_R134a "Convection to R134a that passes its boiling point: the medium gives no state within 1 K of it"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.R134a.R134a_ph;
  model Correlation = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Nus_SinglePhase_2Region;
  function T_call = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.propertyTemperature;
  parameter SI.Pressure p=8e5;
  SI.TemperatureDifference dT=-3 + 6*time "Fluid above saturation";
  SI.Temperature T_ramp=T_call(p + 1e5*time, 304 + 2*time, true) "Within 1 K of saturation for the first 0.2 s";
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.ConvectionMedia convection(
    redeclare package Medium = Medium, redeclare model HeatTransferCoeff = Correlation, surfaceAreas={0.01}) "At the pressure of its default, 1 bar"
    annotation (Placement(transformation(extent={{-10,40},{10,60}})));
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.ConvectionMedia_singleNode node(
    redeclare package Medium = Medium, redeclare model HeatTransferCoeff = Correlation, p=p, v=1, dimension=0.01, surfaceArea=0.01)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.ConvectionMediaSimple simple(
    redeclare package Medium = Medium, p=p, surfaceArea=0.01, alpha=1000) annotation (Placement(transformation(extent={{-10,-60},{10,-40}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature hot[3](each T=340) annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature fluid[3](each use_port=true) annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  Modelica.Blocks.Sources.RealExpression T_fluid[3](y={Medium.saturationTemperature(1e5) + dT,Medium.saturationTemperature(p) + dT,Medium.saturationTemperature(p) + dT})
    annotation (Placement(transformation(extent={{100,-10},{80,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={Medium.density(convection.states[1]),Medium.density(node.state),simple.Q_flow,der(T_ramp)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(T_fluid.y, fluid.T_ext) annotation (Line(points={{79,0},{54,0}}, color={0,0,127}));
  connect(hot[1].port, convection.port_a[1]) annotation (Line(points={{-40,0},{-20,0},{-20,50},{-7,50}}, color={191,0,0}));
  connect(hot[2].port, node.port_a) annotation (Line(points={{-40,0},{-7,0}}, color={191,0,0}));
  connect(hot[3].port, simple.port_a) annotation (Line(points={{-40,0},{-20,0},{-20,-50},{-7,-50}}, color={191,0,0}));
  connect(convection.port_b[1], fluid[1].port) annotation (Line(points={{7,50},{20,50},{20,0},{40,0}}, color={191,0,0}));
  connect(node.port_b, fluid[2].port) annotation (Line(points={{7,0},{40,0}}, color={191,0,0}));
  connect(simple.port_b, fluid[3].port) annotation (Line(points={{7,-50},{20,-50},{20,0},{40,0}}, color={191,0,0}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the convection models of <code>TRANSFORM.HeatAndMassTransfer.Resistances.Heat</code> with a fluid state from pressure and temperature: R134a warms up from 3 K below saturation to 3 K above it. The medium stops
the run within 1 K of saturation; the state is then the one 1.001 K from it.</p>
<p>x[1]: density in <code>ConvectionMedia</code> at 1 bar. x[2]: density in <code>ConvectionMedia_singleNode</code> at 8 bar. x[3]: heat flow rate of <code>ConvectionMediaSimple</code>. x[4]: time derivative of
<code>propertyTemperature</code> for a pressure that rises by 1 bar/s and a temperature that rises by 2 K/s: near saturation that of the saturation temperature, then 2 K/s.</p>
<p>Status: validated (reference: densities and slope of the saturation curve of CoolProp; surface area times coefficient times temperature difference).</p>
</html>"));
end ConvectionMedia_R134a;
