within TRANSFORMTest.Fluid.Volumes;
model Annulus_Volume "Fluid volume in the shape of an annulus: its size and its response to a warmer inflow"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  import Modelica.Constants.pi;
  parameter SI.Length length=2;
  parameter SI.Radius r_inner=0.1;
  parameter SI.Radius r_outer=0.2;
  parameter SI.Volume V=pi*(r_outer^2 - r_inner^2)*length "By hand";
  parameter SI.MassFlowRate m_flow=2;
  parameter SI.Temperature T_in=350;
  parameter SI.Temperature T_start=300;
  TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.Annulus geometry(
    length=length*(1 + time/100),
    angle=pi/6,
    crossArea_inner=pi*r_inner^2,
    crossArea_outer=pi*r_outer^2) "Geometry alone, with a length that grows"
    annotation (Placement(transformation(extent={{-10,40},{10,60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(
    redeclare package Medium = Medium,
    m_flow=m_flow,
    T=T_in,
    nPorts=1) annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volume(
    redeclare package Medium = Medium,
    p_start=1e5,
    T_start=T_start,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.Annulus (
        length=length,
        crossArea_inner=pi*r_inner^2,
        crossArea_outer=pi*r_outer^2)) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(
    redeclare package Medium = Medium,
    p=1e5,
    T=T_start,
    nPorts=1) annotation (Placement(transformation(extent={{90,-10},{70,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance(redeclare package Medium = Medium, R=1)
    annotation (Placement(transformation(extent={{30,-10},{50,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=3,
    x={geometry.V,volume.medium.T,geometry.dheight},
    x_reference={V*(1 + time/100),T_in - (T_in - T_start)*exp(-m_flow*time/(995.586*V)),
        length*(1 + time/100)*0.5})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source.ports[1], volume.port_a) annotation (Line(points={{-40,0},{-6,0}}, color={0,127,255}));
  connect(volume.port_b, resistance.port_a) annotation (Line(points={{6,0},{33,0}}, color={0,127,255}));
  connect(resistance.port_b, sink.ports[1]) annotation (Line(points={{47,0},{70,0}}, color={0,127,255}));
  annotation (experiment(StopTime=100, Interval=1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test for <code>TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.Annulus</code>: 2 m long, radii
0.1 m and 0.2 m. Water at 350 K enters at 2 kg/s; the water in the volume starts at 300 K.</p>
<p>x[1]: volume of the geometry, whose length grows from 2 m to 4 m. x[2]: temperature of the well-mixed water in the
volume. x[3]: elevation change of the geometry, which rises at 30 degrees.</p>
<p>Status: validated (reference: <code>pi*(r_outer^2 - r_inner^2)*length</code> and <code>length*sin(30 deg)</code>, and the exponential response of a
well-mixed volume of that size).</p>
</html>"));
end Annulus_Volume;
