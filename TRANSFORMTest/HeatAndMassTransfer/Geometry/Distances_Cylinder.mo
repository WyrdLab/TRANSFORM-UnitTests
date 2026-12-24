within TRANSFORMTest.HeatAndMassTransfer.Geometry;
model Distances_Cylinder "Steps between the volumes of cylinder sectors divided evenly, while the sector grows"
  extends TRANSFORM.Icons.Example;
  package Geo = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  parameter SI.Time t_end=1 "Length of the run";
  SI.Angle angle=1 + 1.5*time/t_end "Sector";
  SI.Length r_o=0.5 + 0.3*time/t_end "Outer radius";
  Geo.Cylinder_1D_theta theta(nTheta=5, r_inner=0.2, r_outer=r_o, angle_theta=angle, length_z=0.8);
  Geo.Cylinder_2D_r_theta r_theta(nR=4, nTheta=3, r_inner=0.2, r_outer=r_o, angle_theta=angle, length_z=0.8);
  Geo.Cylinder_2D_theta_z theta_z(nTheta=6, nZ=2, r_inner=0.2, r_outer=r_o, angle_theta=angle, length_z=0.8*r_o);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={theta.dlengths_1[2],theta.surfaceArea_total,r_theta.dlengths_1[2, 3],r_theta.dlengths_2[4, 1],
        r_theta.surfaceArea_total,theta_z.dlengths_1[3, 2],theta_z.dlengths_2[5, 1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the steps over which heat flows in <code>Cylinder_1D_theta</code>, <code>Cylinder_2D_r_theta</code> and
<code>Cylinder_2D_theta_z</code>. Only the overall sizes are given, so the shapes divide themselves. The sector grows from 1 to 2.5 rad and its outer radius
from 0.5 to 0.8 m; the inner radius is 0.2 m.</p>
<p>x[1], x[2]: <code>Cylinder_1D_theta</code> with 5 sectors: arc of one, and all surfaces but the two cut faces. x[3], x[4], x[5]:
<code>Cylinder_2D_r_theta</code> with 4 x 3 volumes: thickness of a ring, arc in the outermost ring, and both end faces. x[6], x[7]:
<code>Cylinder_2D_theta_z</code> with 6 x 2 volumes: arc and height.</p>
<p>Status: validated (reference: arc at the middle radius of a volume, thickness, height and areas, by hand).</p>
</html>"));
end Distances_Cylinder;
