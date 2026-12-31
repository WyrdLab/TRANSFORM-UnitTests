within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model Summary_TemperatureProfiles "Temperature along each direction in the summary of insulated solids with unequal volumes"
  extends TRANSFORM.Icons.Example;
  package Material = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_7990_cp_500;
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_2D ring(
    redeclare package Material = Material,
    redeclare model Geometry = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models.Cylinder_2D_r_z (
        nR=3,
        nZ=2,
        r_inner=0.01,
        r_outer=0.05,
        dzs=[0.1,0.3; 0.1,0.3; 0.1,0.3]),
    ds_reference=[7990,5000; 3000,7990; 6000,2000],
    Ts_start=[300,340; 360,420; 500,310]) "Three volumes in radius, two along the axis"
    annotation (Placement(transformation(extent={{-60,-20},{-20,20}})));
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_3D sector(
    redeclare package Material = Material,
    redeclare model Geometry = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models.Cylinder_3D (
        nR=2,
        nTheta=2,
        nZ=2,
        r_inner=0.01,
        r_outer=0.05,
        dthetas={{{0.5,0.5},{1,1}},{{0.5,0.5},{1,1}}},
        dzs={{{0.1,0.3},{0.1,0.3}},{{0.1,0.3},{0.1,0.3}}}),
    ds_reference={{{7990,5000},{3000,7990}},{{6000,2000},{4000,7000}}},
    Ts_start={{{300,340},{360,420}},{{500,310},{450,390}}}) "Two volumes in radius, angle and along the axis"
    annotation (Placement(transformation(extent={{20,-20},{60,20}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={ring.summary.Ts_1[1],ring.summary.Ts_1[3],ring.summary.Ts_2[2],sector.summary.Ts_1[2],sector.summary.Ts_2[1],sector.summary.Ts_3[2]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=60000, Interval=100, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the temperature profiles in <code>summary</code> of <code>Conduction_2D</code> and <code>Conduction_3D</code>: a ring and a sector of a
ring, both insulated, whose volumes differ in size and in density. At the start each profile is the average, by mass, of the given start temperatures.
At the end the temperature is the same everywhere, the average over the whole solid.</p>
<p>x[1] to x[3]: ring, first and last volume in radius, second along the axis. x[4] to x[6]: sector, second volume in radius, first in angle, second along
the axis.</p>
<p>Status: validated (reference: averages by mass of the start temperatures, calculated outside Modelica).</p>
</html>"));
end Summary_TemperatureProfiles;
