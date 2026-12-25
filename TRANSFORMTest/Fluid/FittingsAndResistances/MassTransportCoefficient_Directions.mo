within TRANSFORMTest.Fluid.FittingsAndResistances;
model MassTransportCoefficient_Directions
  "Flow driven by a temperature difference that changes sign"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  Modelica.Blocks.Sources.Ramp T_b(
    height=80,
    duration=1,
    offset=300) "Temperature on the side of port_b"
    annotation (Placement(transformation(extent={{100,-10},{80,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT side_a(
    redeclare package Medium = Medium,
    p=2e5,
    T=340,
    nPorts=1)
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT side_b(
    redeclare package Medium = Medium,
    use_T_in=true,
    p=1e5,
    nPorts=1)
    annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.MassTranportCoefficient resistance(
    redeclare package Medium = Medium,
    alphaM0=0.002,
    surfaceArea=1.5)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  SI.EnthalpyFlowRate H_flow=resistance.port_a.m_flow*actualStream(resistance.port_a.h_outflow)
    "Enthalpy flow rate from side a to side b";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={resistance.port_a.m_flow,H_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(T_b.y, side_b.T_in);
  connect(side_a.ports[1], resistance.port_a);
  connect(resistance.port_b, side_b.ports[1]);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>MassTranportCoefficient</code>: 0.002 kg/(s.m2.K) and 1.5 m2 between water at 340 K and water whose temperature
rises from 300 to 380 K, so that the flow turns around at the middle of the run.</p>
<p>x[1]: mass flow rate from the first to the second side. x[2]: enthalpy flow rate, with the temperature of the side the fluid comes from.</p>
<p>Status: validated (reference: coefficient times area times temperature difference, and the heat capacity, by hand).</p>
</html>"));
end MassTransportCoefficient_Directions;
