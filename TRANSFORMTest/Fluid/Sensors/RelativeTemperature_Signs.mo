within TRANSFORMTest.Fluid.Sensors;
model RelativeTemperature_Signs "Temperature difference between two fluids that changes its sign"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  parameter SI.Time t_end=1 "Length of the run";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT side_a(redeclare package Medium = Medium, p=1e5, use_T_in=true, T_in=290 + 40*time/t_end, nPorts=2);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT side_b(redeclare package Medium = Medium, p=1e5, T=310, nPorts=2);
  TRANSFORM.Fluid.Sensors.RelativeTemperature a_minus_b(redeclare package Medium = Medium);
  TRANSFORM.Fluid.Sensors.RelativeTemperature b_minus_a(redeclare package Medium = Medium, refPort_a=false);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={a_minus_b.T_rel,b_minus_a.T_rel,max(a_minus_b.T_rel, 0),max(b_minus_a.T_rel, 0)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(side_a.ports[1], a_minus_b.port_a);
  connect(a_minus_b.port_b, side_b.ports[1]);
  connect(side_a.ports[2], b_minus_a.port_a);
  connect(b_minus_a.port_b, side_b.ports[2]);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Fluid.Sensors.RelativeTemperature</code>: water between 290 and 330 K on one side and at 310 K on the other.</p>
<p>x[1], x[2]: the difference in both directions. x[3], x[4]: its positive part. Dymola and OpenModelica give these values also when the signal is declared with a lower limit of zero, as it was before: the test holds the sign,
it does not prove that correction.</p>
<p>Status: validated (reference: by hand).</p>
</html>"));
end RelativeTemperature_Signs;
