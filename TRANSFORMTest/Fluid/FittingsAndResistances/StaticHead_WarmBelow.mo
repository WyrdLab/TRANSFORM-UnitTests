within TRANSFORMTest.Fluid.FittingsAndResistances;
model StaticHead_WarmBelow
  "PipeLoss with the warm water below the cold, upward and downward, and a rise without length"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  constant Real pi=Modelica.Constants.pi;
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{70,70},{90,90}})));
  parameter SI.Pressure p_top=1e6 "Pressure at the top";
  SI.PressureDifference dp[3]={49170 + 15*cos(pi*time),43000 + 1500*cos(pi*time),29000 + 2000*cos(pi*time)} "Pressure at the bottom above that at the top";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT bottom[3](redeclare each package Medium = Medium, each use_p_in=true, p_in=p_top .+ dp, T={350,400,300}, each nPorts=1)
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT top[3](redeclare each package Medium = Medium, each p=p_top, T={300,300,350}, each nPorts=1)
    annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.PipeLoss wide(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.PipeLossResistance.Circle (dimension_avg=1, dlength=6, dheight=5),
    K_ab=1,
    K_ba=2) "Upward, warm water below" annotation (Placement(transformation(extent={{-10,30},{10,50}})));
  TRANSFORM.Fluid.FittingsAndResistances.PipeLoss narrow(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.PipeLossResistance.Circle (dimension_avg=0.04, dlength=7, dheight=5),
    K_ab=1,
    K_ba=2) "Downward, warm water below" annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.PipeLoss noLength(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.PipeLossResistance.Circle (dimension_avg=0.03, dlength=0, dheight=3),
    K_ab=1.5,
    K_ba=2.5) "Height and minor losses without a length, warm water above; the flow reverses" annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={wide.port_a.m_flow,narrow.port_a.m_flow,noLength.port_a.m_flow})
    annotation (Placement(transformation(extent={{80,-90},{100,-70}})));
equation
  connect(bottom[1].ports[1], wide.port_a);
  connect(wide.port_b, top[1].ports[1]);
  connect(bottom[2].ports[1], narrow.port_a);
  connect(narrow.port_b, top[2].ports[1]);
  connect(bottom[3].ports[1], noLength.port_a);
  connect(noLength.port_b, top[3].ports[1]);
  annotation (experiment(StopTime=2, Interval=0.005, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of the static head of <code>PipeLoss</code> with the denser water on top, and without a pipe length. Water of 350 K below water of 300 K in a pipe of 1 m bore flows up, the pressure at the bottom is above both static heads;
water of 400 K below water of 300 K in a pipe of 40 mm is pressed down, the pressure at the bottom is below both. Both pipes rise by 5 m.
A third <code>PipeLoss</code> of 30 mm has a height of 3 m, minor losses and no length; there the warm water is on top and the flow reverses.</p>
<p>x[1] to x[3]: the three flows.</p>
<p>Status: validated (reference: density*gravity*height of the arriving water, Swamee-Jain friction and minor losses, by hand with IAPWS-IF97 properties).</p>
</html>"));
end StaticHead_WarmBelow;
