within TRANSFORMTest.Fluid.FittingsAndResistances;
model VaporFlux_MinorLoss "Vapor flow by the kinetic theory of gases in both directions, and the loss of a fitting without ports"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  parameter SI.Time t_end=1 "Length of the run";
  Modelica.Blocks.Sources.Ramp p_a(
    height=-6e4,
    duration=t_end,
    offset=1.3e5) "Pressure on the side of port_a"
    annotation (Placement(transformation(extent={{-100,-10},{-80,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT side_a(
    redeclare package Medium = Medium,
    use_p_in=true,
    T=400,
    nPorts=1)
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT side_b(
    redeclare package Medium = Medium,
    p=1e5,
    T=500,
    nPorts=1)
    annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.GasKineticTheory surface(
    redeclare package Medium = Medium,
    f=0.04,
    surfaceArea=0.3)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.MinorLossEstimate loss(
    K=2.5,
    rho=900,
    v=3*(1 - 2*time/t_end))
    annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={surface.port_a.m_flow,loss.dp})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(p_a.y, side_a.p_in);
  connect(side_a.ports[1], surface.port_a);
  connect(surface.port_b, side_b.ports[1]);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>GasKineticTheory</code> and <code>MinorLossEstimate</code>.</p>
<p>x[1]: steam flow through 0.3 m2, with 4 % of the molecules that strike the surface passing it, between a side at 400 K whose pressure falls from
1.3 to 0.7 bar and a side at 500 K and 1 bar. The flow turns around at the middle of the run and then has the temperature of the second side.</p>
<p>x[2]: loss of a fitting at a velocity from 3 to -3 m/s. It is positive in both directions.</p>
<p>Status: validated (reference: the two formulas by hand, with steam temperatures from IAPWS-IF97).</p>
</html>"));
end VaporFlux_MinorLoss;
