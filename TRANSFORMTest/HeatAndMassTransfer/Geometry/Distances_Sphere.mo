within TRANSFORMTest.HeatAndMassTransfer.Geometry;
model Distances_Sphere "Steps between the volumes of sphere sectors divided evenly, while the sector grows"
  extends TRANSFORM.Icons.Example;
  package Geo = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  parameter SI.Time t_end=1 "Length of the run";
  SI.Angle angle=1 + 1.5*time/t_end "Sector around the axis";
  SI.Angle cap=0.8 + 0.6*time/t_end "Part from the pole";
  SI.Length r_o=0.5 + 0.3*time/t_end "Outer radius";
  Geo.Sphere_1D_theta theta(nTheta=5, r_inner=0.2, r_outer=r_o, angle_theta=angle, angle_phi=cap);
  Geo.Sphere_2D_r_theta r_theta(nR=4, nTheta=3, r_inner=0.2, r_outer=r_o, angle_theta=angle, angle_phi=cap);
  Geo.Sphere_2D_r_phi r_phi(nR=2, nPhi=5, r_inner=0.2, r_outer=r_o, angle_theta=angle, angle_phi=cap);
  Geo.Sphere_2D_theta_phi theta_phi(nTheta=6, nPhi=2, r_inner=0.2, r_outer=r_o, angle_theta=angle, angle_phi=cap);
  Geo.Sphere_3D all(nR=3, nTheta=2, nPhi=4, r_inner=0.2, r_outer=r_o, angle_theta=angle, angle_phi=cap);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={theta.dlengths_1[2],r_theta.dlengths_1[2, 3],r_theta.dlengths_2[4, 1],r_phi.dlengths_1[2, 4],
        r_phi.dlengths_2[1, 5],theta_phi.dlengths_1[3, 2],theta_phi.dlengths_2[5, 1],all.dlengths_2[2, 2, 4],all.dlengths_3[3, 2, 1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the steps over which heat flows in the sphere shapes. Only the overall sizes are given, so the shapes divide themselves. The part around
the axis grows from 1 to 2.5 rad, that from the pole from 0.8 to 1.4 rad and the outer radius from 0.5 to 0.8 m; the inner radius is 0.2 m.</p>
<p>x[1]: <code>Sphere_1D_theta</code>, arc around the axis. x[2], x[3]: <code>Sphere_2D_r_theta</code>, thickness and arc around the axis. x[4], x[5]:
<code>Sphere_2D_r_phi</code>, thickness and arc from the pole. x[6], x[7]: <code>Sphere_2D_theta_phi</code>, both arcs. x[8], x[9]: <code>Sphere_3D</code>, both
arcs.</p>
<p>Status: validated (reference: arcs at the middle radius and the middle angle of a volume, by hand).</p>
</html>"));
end Distances_Sphere;
