within TRANSFORMTest.Fluid.ClosureRelations;
model Geometry_FlowPaths "Areas, volumes and heights of annuli, ducts, a shell side and a cylinder"
  extends TRANSFORM.Icons.Example;
  constant Modelica.Units.SI.Length m=1 "Unit of length, for sums of values with different units";
  package G = TRANSFORM.Fluid.ClosureRelations.Geometry.Models;
  Real s=1 + 0.5*time "Factor on one size of each shape, 1 to 1.5";
  G.DistributedVolume_1D.GenericAnnulus annulus(
    nV=2,
    nSurfaces=2,
    rs_inner={0.01,0.02*s},
    rs_outer={0.03,0.05},
    dlengths={1,2.5}) annotation (Placement(transformation(extent={{-80,20},{-60,40}})));
  G.DistributedVolume_1D.GenericDuct duct(
    nV=2,
    widths_inner={0.01,0.02},
    heights_inner={0.03,0.01},
    widths_outer={0.05,0.06*s},
    heights_outer={0.08,0.04},
    dlengths={2,0.5}) annotation (Placement(transformation(extent={{-40,20},{-20,40}})));
  G.DistributedVolume_1D.StraightDuct straightDuct(
    nV=4,
    nSurfaces=2,
    width_inner=0.01,
    height_inner=0.03,
    width_outer=0.05*s,
    height_outer=0.08,
    length=6,
    angle=-Modelica.Constants.pi/6,
    height_a=2) annotation (Placement(transformation(extent={{0,20},{20,40}})));
  G.DistributedVolume_1D.ShellSide_STHX shell(
    nV=5,
    nTubes=40,
    length_shell=3,
    D_o_shell=0.4,
    D_i_shell=0.1,
    length_tube=3*s,
    D_o_tube=0.02) annotation (Placement(transformation(extent={{40,20},{60,40}})));
  G.DistributedVolume_1D.ShellSide_STHX shell_byArea(
    nTubes=5,
    length_shell=2,
    crossAreaEmpty_shell=Modelica.Constants.pi/4*((0.4*s)^2 - 0.1^2),
    perimeterEmpty_shell=Modelica.Constants.pi*(0.4*s + 0.1),
    length_tube=2,
    D_o_tube=0.02) annotation (Placement(transformation(extent={{-40,-40},{-20,-20}})));
  G.DistributedVolume_1D.HeatExchanger.ShellAndTubeHX exchanger_byArea(
    nTubes=5,
    length_shell=2,
    crossAreaEmpty_shell=Modelica.Constants.pi/4*((0.36*s)^2 - 0.12^2),
    perimeterEmpty_shell=Modelica.Constants.pi*(0.36*s + 0.12),
    length_tube=2,
    dimension_tube=0.016,
    th_wall=0.002) annotation (Placement(transformation(extent={{0,-40},{20,-20}})));
  G.LumpedVolume.Cylinder_specifyDiameter cylinder(
    length=3,
    dimension=0.4*s,
    angle=Modelica.Constants.pi/6,
    height_a=1) annotation (Placement(transformation(extent={{-80,-40},{-60,-20}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=12, x={annulus.V_total,annulus.dimensions[2],annulus.surfaceArea_total,duct.V_total/m^3 + duct.surfaceAreas[1, 1]/m^2 + duct.surfaceAreas[2, 1]/m^2,
        duct.dimensions[2],straightDuct.height_b/m + straightDuct.surfaceAreas[3, 1]/m^2 + straightDuct.crossAreas[1]/m^2,shell.crossAreas[2],shell.perimeters[4]/m +
        shell.surfaceAreas[4, 1]/m^2,cylinder.V/m^3 + cylinder.height_b/m,shell_byArea.D_o_shell,
        exchanger_byArea.D_o_shell,shell.dimension})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>GenericAnnulus</code>, <code>GenericDuct</code>, <code>StraightDuct</code>, <code>ShellSide_STHX</code>,
<code>HeatExchanger.ShellAndTubeHX</code> and <code>Cylinder_specifyDiameter</code> of <code>TRANSFORM.Fluid.ClosureRelations.Geometry.Models</code>. One size of each shape grows by half
during the run.</p>
<p>x[1] to x[3]: volume, hydraulic diameter of the second part and wall area of an annulus in two parts. x[4], x[5]: volume plus wall area, and hydraulic
diameter of the second part, of a duct around a solid core, in two parts. x[6]: height of the outlet plus the wall area of one of four volumes plus the
flow area of a duct that falls at 30 deg. x[7], x[8]: flow area, and wetted perimeter plus the area of the tubes in one of five volumes, around 40 tubes
that become longer than the shell. x[9]: volume plus height of the top of a cylinder at 30 deg. x[10], x[11]: outer diameter of ring-shaped shells,
of <code>ShellSide_STHX</code> and <code>ShellAndTubeHX</code>, given by area and perimeter. x[12]: hydraulic diameter of the shell with its tubes.</p>
<p>Status: validated (reference: areas and perimeters of circles and rectangles, by hand).</p>
</html>"));
end Geometry_FlowPaths;
