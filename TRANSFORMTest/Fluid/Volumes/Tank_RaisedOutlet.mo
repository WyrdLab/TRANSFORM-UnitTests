within TRANSFORMTest.Fluid.Volumes;
model Tank_RaisedOutlet "Outflow that ends when the level falls to the opening of the outlet"
  extends TRANSFORM.Icons.Example;
  // Two outlets with their lower edge at 1 m: a wide one drained by gravity alone and a narrow one behind which the pressure is lower.
  // The third tank gets liquid through the same opening, from a higher pressure, while its level is below it.
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  import Modelica.Fluid.Types.Dynamics;
  TRANSFORM.Fluid.Volumes.Tank tank[3](
    redeclare each package Medium = Medium,
    each nPorts=1,
    each heights={1},
    each use_openings=true,
    diameters={{0.4},{0.1},{0.4}},
    redeclare each model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.Volume_withLevel.Cylinder (length=3, r_inner=1),
    each p_surface=1e5,
    level_start={1.6,1.6,0.8},
    each massDynamics=Dynamics.FixedInitial) annotation (Placement(transformation(extent={{-40,0},{0,40}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance[3](redeclare each package Medium = Medium, R={20,2e3,500})
    annotation (Placement(transformation(extent={{0,-40},{20,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink[3](redeclare each package Medium = Medium, p={1e5,0.9e5,1.05e5}, each T=293.15, each nPorts=1)
    annotation (Placement(transformation(extent={{80,-40},{60,-20}})));
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  inner TRANSFORM.Fluid.System system annotation (Placement(transformation(extent={{-70,80},{-50,100}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={tank[1].level,tank[2].level,tank[3].level,resistance[1].port_a.m_flow,resistance[2].port_a.m_flow,tank[1].covered[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  for i in 1:3 loop
    connect(tank[i].ports[1], resistance[i].port_a) annotation (Line(points={{-20,0},{-20,-30},{3,-30}}, color={0,127,255}));
    connect(resistance[i].port_b, sink[i].ports[1]) annotation (Line(points={{17,-30},{60,-30}}, color={0,127,255}));
  end for;
  annotation (experiment(StopTime=400, Interval=0.5, Tolerance=1e-08, __Dymola_Algorithm="Dassl"));
end Tank_RaisedOutlet;
