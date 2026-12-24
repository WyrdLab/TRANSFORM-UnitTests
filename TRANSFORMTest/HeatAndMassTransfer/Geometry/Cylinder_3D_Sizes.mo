within TRANSFORMTest.HeatAndMassTransfer.Geometry;
model Cylinder_3D_Sizes "Volumes, faces and steps of a cylinder sector divided in three dimensions"
  extends TRANSFORM.Icons.Example;
  package Geo = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  parameter SI.Time t_end=1 "Length of the run";
  parameter SI.Length dr[3]={0.1,0.2,0.15} "Rings from 0.2 m outward";
  parameter SI.Angle dtheta[2]={0.5,0.8} "Sectors";
  SI.Length dz[4]={0.1,0.3,0.2,0.4}*(1 + time/t_end) "Slices";
  Geo.Cylinder_3D g(
    nR=3,
    nTheta=2,
    nZ=4,
    r_inner=0.2,
    drs={{{dr[i] for k in 1:4} for j in 1:2} for i in 1:3},
    dthetas={{{dtheta[j] for k in 1:4} for j in 1:2} for i in 1:3},
    dzs={{{dz[k] for k in 1:4} for j in 1:2} for i in 1:3});
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={g.Vs[2, 1, 3],g.V_total,g.crossAreas_1[3, 2, 2],g.crossAreas_1[4, 1, 4],g.crossAreas_2[2, 3, 2],
        g.crossAreas_3[3, 1, 5],g.dlengths_1[3, 1, 1],g.dlengths_2[2, 2, 1],g.dlengths_3[1, 2, 4]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Cylinder_3D</code> with 3 rings, 2 sectors and 4 slices of unequal size. The slices double their height.</p>
<p>x[1], x[2]: one volume and all together. x[3], x[4]: a face between two rings and one on the outer surface. x[5]: a face at the end of the sector. x[6]: a face
on top. x[7] to x[9]: thickness, arc at the middle radius and height of three volumes. x[6] to x[8] do not change with the height.</p>
<p>Status: validated (reference: the closed forms, by hand).</p>
</html>"));
end Cylinder_3D_Sizes;
