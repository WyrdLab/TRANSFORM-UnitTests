within TRANSFORMTest.Fluid.FittingsAndResistances;
model PipeLoss_MinorLoss
  "PipeLoss, Exit and Entrance with loss coefficients, the flow set as a sine through zero"
  extends TRANSFORM.Icons.Example;
  // The minor loss must follow dp_K = K*m_flow*|m_flow|/(2*d*A^2), with K_ab for flow from
  // port_a to port_b and K_ba the other way. Exit and Entrance use the same law with one K; their K
  // is written as a whole number on purpose (Dymola once failed to translate that).
  package Medium = Modelica.Media.Water.StandardWater;
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{70,70},{90,90}})));
  Modelica.Blocks.Sources.Sine m_flow_set(amplitude=1, f=0.5) "Mass flow rate entering port_a"
    annotation (Placement(transformation(extent={{-90,10},{-70,30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(
    redeclare package Medium = Medium, use_m_flow_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-50,-10},{-30,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.PipeLoss loss(
    redeclare package Medium = Medium, K_ab=1, K_ba=2,
    redeclare model Geometry =
      TRANSFORM.Fluid.ClosureRelations.Geometry.Models.PipeLossResistance.Circle(dimension_avg=0.05, dlength=1))
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(
    redeclare package Medium = Medium, p=1e5, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{90,-10},{110,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.Exit exit(redeclare package Medium = Medium, K=2)
    "Whole-number K, as a user may write it"
    annotation (Placement(transformation(extent={{20,-10},{40,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.Entrance entrance(redeclare package Medium = Medium, K=1)
    "Whole-number K, as a user may write it"
    annotation (Placement(transformation(extent={{50,-10},{70,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={loss.dp_K, loss.dp, exit.dp, entrance.dp})
    annotation (Placement(transformation(extent={{70,-70},{90,-50}})));
equation
  connect(m_flow_set.y, source.m_flow_in);
  connect(source.ports[1], loss.port_a);
  connect(loss.port_b, exit.port_a);
  connect(exit.port_b, entrance.port_a);
  connect(entrance.port_b, sink.ports[1]);
  annotation (experiment(StopTime=2, Interval=0.005, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    __OpenModelica_simulationFlags(noHomotopyOnFirstTry="()"),
    Documentation(info="<html>
<p>Regression test of the minor loss of <code>PipeLoss</code> (diameter 0.05 m, length 1 m, <code>K_ab</code> = 1, <code>K_ba</code> = 2) with 1 kg/s of water at 300 K forward at t = 0.5 s and backward at t = 1.5 s. unitTests.x[1] is the minor loss <code>dp_K</code>, x[2] the whole pressure drop. Downstream, an <code>Exit</code> (<code>K = 2</code>) and an <code>Entrance</code> (<code>K = 1</code>), both 0.05 m, both with <code>K</code> written as a whole number: x[3] and x[4] are their pressure drops.</p>
<p>Status: validated (reference: the minor-loss law dp = K*rho*v^2/2 = K*m_flow^2/(2*rho*A^2), by hand with the IAPWS-IF97 density).</p>
</html>"));
end PipeLoss_MinorLoss;
