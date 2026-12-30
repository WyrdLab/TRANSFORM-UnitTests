within TRANSFORMTest.Fluid.FittingsAndResistances;
model Fittings_MoistAir "Resistances with moist air of a different humidity on each side"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Air.MoistAir;
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT warm(
    redeclare package Medium = Medium,
    use_p_in=true,
    T=310,
    X={0.02,0.98},
    nPorts=3) "20 g of water in 1 kg of moist air"
    annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT cold(
    redeclare package Medium = Medium,
    p=1e5,
    T=290,
    X={0.005,0.995},
    nPorts=3) "5 g of water in 1 kg of moist air"
    annotation (Placement(transformation(extent={{80,-10},{60,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.NominalLoss nominal(
    redeclare package Medium = Medium,
    dp_nominal=100,
    m_flow_nominal=0.1,
    d_nominal=1.2)
    annotation (Placement(transformation(extent={{-10,30},{10,50}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance linear(redeclare package Medium = Medium, R=1000)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance before(redeclare package Medium = Medium, R=500)
    annotation (Placement(transformation(extent={{-40,-50},{-20,-30}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volume(
    redeclare package Medium = Medium,
    p_start=1.0005e5,
    T_start=310,
    X_start={0.02,0.98},
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.1))
    annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance after(redeclare package Medium = Medium, R=500)
    annotation (Placement(transformation(extent={{20,-50},{40,-30}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={nominal.port_a.m_flow,Medium.density(linear.state),volume.medium.Xi[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  warm.p_in = 1e5 + 100*cos(2*Modelica.Constants.pi*time/20);
  connect(warm.ports[1], nominal.port_a);
  connect(nominal.port_b, cold.ports[1]);
  connect(warm.ports[2], linear.port_a);
  connect(linear.port_b, cold.ports[2]);
  connect(warm.ports[3], before.port_a);
  connect(before.port_b, volume.port_a);
  connect(volume.port_b, after.port_a);
  connect(after.port_b, cold.ports[3]);
  annotation (experiment(StopTime=20, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of the resistances with a fluid that carries its own composition. Air of 310 K with 20 g/kg of water and of 290 K with 5 g/kg; the
pressure difference swings from 100 to -100 Pa and back, so that the arriving air changes.</p>
<p>x[1]: flow through <code>NominalLoss</code>. x[2]: density of the air that arrives at <code>SpecifiedResistance</code>. x[3]: water content of a
<code>SimpleVolume</code> between two resistances.</p>
<p>Status: validated (reference: ideal gas law with the gas constants of air and steam, and the quadratic pressure loss, by hand, for x[1] and x[2] at
0, 10 and 20 s); x[3] is regression-locked only.</p>
</html>"));
end Fittings_MoistAir;
