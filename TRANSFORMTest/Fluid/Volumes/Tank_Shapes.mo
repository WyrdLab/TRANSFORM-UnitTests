within TRANSFORMTest.Fluid.Volumes;
model Tank_Shapes "Level in tanks of four shapes that fill at the same rate, one of them also from a height of its table"
  extends TRANSFORM.Icons.Example;
  // Each tank gets the same volume of a liquid of constant density, so the level follows from the shape alone.
  // The table is a cone frustum with a cylinder on it.
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  import Modelica.Fluid.Types.Dynamics;
  parameter SI.VolumeFlowRate V_flow=0.01 "Volume flow rate into each tank";
  parameter SI.Volume V_start=0.1 "Liquid in each tank at the start";
  TRANSFORM.Fluid.Volumes.Tank sphere(redeclare package Medium = Medium, nPorts=1, massDynamics=Dynamics.FixedInitial, level_start=0.1841540372,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.Volume_withLevel.Cylinder_hemisphericalHeads (length=0, r_inner=1))
    annotation (Placement(transformation(extent={{-80,20},{-60,40}})));
  TRANSFORM.Fluid.Volumes.Tank heads(redeclare package Medium = Medium, nPorts=1, massDynamics=Dynamics.FixedInitial, level_start=0.2480547160,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.Volume_withLevel.Cylinder_hemisphericalHeads (length=3, r_inner=0.6))
    annotation (Placement(transformation(extent={{-40,20},{-20,40}})));
  TRANSFORM.Fluid.Volumes.Tank lying(redeclare package Medium = Medium, nPorts=1, massDynamics=Dynamics.FixedInitial, level_start=0.1,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.Volume_withLevel.Cylinder (orientation="Horizontal", length=3, r_inner=0.7))
    annotation (Placement(transformation(extent={{0,20},{20,40}})));
  TRANSFORM.Fluid.Volumes.Tank table(redeclare package Medium = Medium, nPorts=1, massDynamics=Dynamics.FixedInitial, level_start=0.2,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.Volume_withLevel.AreaTable (heights={0,0.5,1.5,3}, areas={0.4,1,2,2}))
    annotation (Placement(transformation(extent={{40,20},{60,40}})));
  TRANSFORM.Fluid.Volumes.Tank knot(redeclare package Medium = Medium, nPorts=1, massDynamics=Dynamics.FixedInitial, level_start=0.5,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.Volume_withLevel.AreaTable (heights={0,0.5,1.5,3}, areas={0.4,1,2,2}))
    "Starts at a height of the table" annotation (Placement(transformation(extent={{80,20},{100,40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source[5](redeclare each package Medium = Medium, each m_flow=V_flow*995.586, each T=293.15, each nPorts=1)
    annotation (Placement(transformation(extent={{-80,-20},{-60,0}})));
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  inner TRANSFORM.Fluid.System system annotation (Placement(transformation(extent={{-70,80},{-50,100}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={sphere.level,heads.level,lying.level,table.level,table.geometry.surfaceArea_WL,heads.geometry.surfaceArea_VL,knot.level})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source[1].ports[1], sphere.ports[1]) annotation (Line(points={{-60,-10},{-70,-10},{-70,20}}, color={0,127,255}));
  connect(source[2].ports[1], heads.ports[1]) annotation (Line(points={{-60,-10},{-30,-10},{-30,20}}, color={0,127,255}));
  connect(source[3].ports[1], lying.ports[1]) annotation (Line(points={{-60,-10},{10,-10},{10,20}}, color={0,127,255}));
  connect(source[4].ports[1], table.ports[1]) annotation (Line(points={{-60,-10},{50,-10},{50,20}}, color={0,127,255}));
  connect(source[5].ports[1], knot.ports[1]) annotation (Line(points={{-60,-10},{90,-10},{90,20}}, color={0,127,255}));
  annotation (experiment(StopTime=350, Interval=1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"));
end Tank_Shapes;
