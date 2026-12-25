within TRANSFORMTest.Fluid.FittingsAndResistances;
model Bends_Cones_Plates
  "Two bends, an orifice, two perforated plates and a cone in forward and reversed flow, and the coefficients of cones over their angle"
  extends TRANSFORM.Icons.Example;
  import D = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.Diffusers;
  package Medium = Modelica.Media.Water.StandardWater;
  Modelica.Blocks.Sources.Ramp m_flow(height=-2, duration=1, offset=1.2) "From 1.2 to -0.8 kg/s"
    annotation (Placement(transformation(extent={{-100,-10},{-80,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(
    redeclare package Medium = Medium, use_m_flow_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-74,-10},{-54,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.Elbow elbow(
    redeclare package Medium = Medium, dimension=0.03, radius=0.075, angle=Modelica.Units.Conversions.from_deg(75), roughness=3e-5)
    annotation (Placement(transformation(extent={{-50,-10},{-30,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.MiterBend miter(
    redeclare package Medium = Medium, dimension=0.03, angle=Modelica.Units.Conversions.from_deg(60))
    annotation (Placement(transformation(extent={{-30,-10},{-10,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.Orifice orifice(
    redeclare package Medium = Medium, dimension=0.03, diameter_orifice=0.018)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.PerforatedPlate plate_holes(
    redeclare package Medium = Medium, dimension=0.03, use_porosity=false, nHoles=30, diameter_hole=0.004)
    annotation (Placement(transformation(extent={{10,-10},{30,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.PerforatedPlate plate_porosity(
    redeclare package Medium = Medium, dimension=0.03, porosity=0.4)
    annotation (Placement(transformation(extent={{30,-10},{50,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.SmoothAdaptor cone(
    redeclare package Medium = Medium, dimensions_ab={0.03,0.05}, angle=Modelica.Units.Conversions.from_deg(6), roughness=3e-5)
    "Expansion in forward flow"
    annotation (Placement(transformation(extent={{50,-10},{70,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(
    redeclare package Medium = Medium, p=4e6, T=350, nPorts=1)
    annotation (Placement(transformation(extent={{100,-10},{80,10}})));
  SI.Angle angle=Modelica.Units.Conversions.from_deg(10 + 160*time) "Total angle of the cones given to the functions";
  Real K_wide=D.K_conicalDiffuser({9e-4,1e-4}, 5e4, angle, 2e-5) "Expansion to three times the diameter";
  Real K_narrow=D.K_conicalDiffuser({2e-4,4e-4}, 5e4, angle, 2e-5) "Expansion to twice the area";
  Real K_confuser=D.K_conicalConfuser({4e-4,2e-4}, 5e4, angle, 2e-5) "Contraction to half the area";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={elbow.dp,miter.dp,orifice.dp,plate_holes.dp,plate_porosity.dp,cone.dp,K_wide,K_narrow,K_confuser})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(m_flow.y, source.m_flow_in);
  connect(source.ports[1], elbow.port_a);
  connect(elbow.port_b, miter.port_a);
  connect(miter.port_b, orifice.port_a);
  connect(orifice.port_b, plate_holes.port_a);
  connect(plate_holes.port_b, plate_porosity.port_a);
  connect(plate_porosity.port_b, cone.port_a);
  connect(cone.port_b, sink.ports[1]);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Elbow</code>, <code>MiterBend</code>, <code>Orifice</code>, <code>PerforatedPlate</code> and <code>SmoothAdaptor</code>, in
one line of 30 mm with water at 300 K in forward and at 350 K in reversed flow, and for the loss coefficients of cones.</p>
<p>x[1] to x[6]: pressure drop of a smooth bend of 75 deg, a mitered bend of 60 deg, an orifice of 18 mm, a plate with 30 holes of 4 mm, a plate
with 40 % open area, and a cone from 30 to 50 mm with 12 deg between its sides. x[7] to x[9]: coefficients of an expansion to nine times the area, an
expansion to twice the area and a contraction to half the area for angles from 10 to 170 deg.</p>
<p>Status: validated (reference: equations of Rennels and Hudson and of Idelchik with the friction factor of Swamee and Jain and the water
properties of IAPWS, calculated outside Modelica).</p>
</html>"));
end Bends_Cones_Plates;
