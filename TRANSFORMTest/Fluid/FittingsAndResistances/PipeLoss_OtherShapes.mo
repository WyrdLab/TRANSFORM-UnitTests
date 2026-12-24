within TRANSFORMTest.Fluid.FittingsAndResistances;
model PipeLoss_OtherShapes "PipeLoss with a sector of a circle, an ellipse and a section whose sizes and factors are all given"
  extends TRANSFORM.Icons.Example;
  import S = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.PipeLossResistance;
  package Medium = Modelica.Media.Water.StandardWater;
  S.CircleSector sector(r0=0.02, theta=Modelica.Units.Conversions.from_deg(20 + 160*time)) "20 to 180 deg";
  S.Ellipse ellipse(a0=0.01, b0=0.01/(1 + 4*time)) "Axes 1:1 to 5:1";
  Modelica.Blocks.Sources.Ramp m_flow(height=-0.01, duration=1, offset=0.006) "From 6 to -4 g/s"
    annotation (Placement(transformation(extent={{-90,-10},{-70,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(
    redeclare package Medium = Medium, use_m_flow_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.PipeLoss pipe_sector(
    redeclare package Medium = Medium,
    redeclare model Geometry = S.CircleSector (r0=0.02, theta=Modelica.Constants.pi/3, dlength=2))
    annotation (Placement(transformation(extent={{-30,-10},{-10,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.PipeLoss pipe_ellipse(
    redeclare package Medium = Medium,
    redeclare model Geometry = S.Ellipse (a0=0.004, b0=0.01, dlength=2))
    annotation (Placement(transformation(extent={{0,-10},{20,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.PipeLoss pipe_given(
    redeclare package Medium = Medium,
    redeclare model Geometry = S.Generic (dimension=0.01, crossArea=3e-4, perimeter=0.12, k_lam=1.4, k_turb=1.1, dlength=2))
    annotation (Placement(transformation(extent={{30,-10},{50,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(
    redeclare package Medium = Medium, p=1e6, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{90,-10},{70,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={sector.ks[1],sector.dimension,ellipse.ks[1],ellipse.dimension,pipe_sector.dp,pipe_ellipse.dp,pipe_given.dp,pipe_given.v_b})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(m_flow.y, source.m_flow_in);
  connect(source.ports[1], pipe_sector.port_a);
  connect(pipe_sector.port_b, pipe_ellipse.port_a);
  connect(pipe_ellipse.port_b, pipe_given.port_a);
  connect(pipe_given.port_b, sink.ports[1]);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the sections <code>CircleSector</code>, <code>Ellipse</code> and <code>Generic</code> of <code>PipeLossResistance</code>, by themselves and in
<code>PipeLoss</code>: 2 m of each with water at 300 K in laminar flow, forward and reversed.</p>
<p>x[1], x[2]: laminar factor and hydraulic diameter of a sector of 20 to 180 deg. x[3], x[4]: the same of an ellipse whose axes go from 1:1 to 5:1.
x[5] to x[7]: pressure drop in a sector of 60 deg, an ellipse of 8 x 20 mm and a section with a given diameter, area and laminar factor. x[8]: velocity in the last one.</p>
<p>The turbulent factors of the sector are not checked.</p>
<p>Status: validated (reference: exact laminar flow in a sector, a series, and in an ellipse, with the complete elliptic integral for its perimeter).</p>
</html>"));
end PipeLoss_OtherShapes;
