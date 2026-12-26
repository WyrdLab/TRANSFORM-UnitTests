within TRANSFORMTest.HeatAndMassTransfer.Geometry;
model FaceAreas_Cylinder
  "Volumes and face areas of the cylinder geometries against closed forms from the cell edges"
  extends TRANSFORM.Icons.Example;
  package Geo = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  // A cell spans r in [r1,r2], theta in [t1,t2] and z in [z1,z2].
  // Exact: volume (r2^2-r1^2)/2*(t2-t1)*(z2-z1); face at r: r*(t2-t1)*(z2-z1);
  // face at theta: (r2-r1)*(z2-z1); face at z: (r2^2-r1^2)/2*(t2-t1).
  // Each y_* is 1 + the summed relative error of all volumes and faces of one geometry.
  parameter Real re[5] = {0.2,0.3,0.5,0.8,1.0} "Radial edges, uneven";
  parameter Real dr[4] = {re[i + 1] - re[i] for i in 1:4};
  parameter Real te[4] = {0,0.6,1.2,2.0} "Theta edges, partial ring";
  parameter Real dt[3] = {te[j + 1] - te[j] for j in 1:3};
  parameter Real ze[4] = {0,0.2,0.4,0.7} "Axial edges, uneven";
  parameter Real dz[3] = {ze[k + 1] - ze[k] for k in 1:3};
  parameter Real T = te[4] "Theta extent of a geometry not split in theta";
  parameter Real L = ze[4] "Length of a geometry not split in z";

  // 1-D in r, 4 volumes
  Geo.Cylinder_1D_r g1r(nR=4, r_inner=re[1], r_outer=re[5], drs=dr, angle_theta=T, length_z=L);
  Real y_1D_r = 1
    + sum(abs(g1r.Vs[i] - (re[i + 1]^2 - re[i]^2)/2*T*L) for i in 1:4)/sum((re[i + 1]^2 - re[i]^2)/2*T*L for i in 1:4)
    + sum(abs(g1r.crossAreas_1[i] - re[i]*T*L) for i in 1:5)/sum(re[i]*T*L for i in 1:5)
    + sum(abs(g1r.surfaceAreas_2a[i] - dr[i]*L) + abs(g1r.surfaceAreas_2b[i] - dr[i]*L) for i in 1:4)/sum(2*dr[i]*L for i in 1:4)
    + sum(abs(g1r.surfaceAreas_3a[i] - (re[i + 1]^2 - re[i]^2)/2*T) + abs(g1r.surfaceAreas_3b[i] - (re[i + 1]^2 - re[i]^2)/2*T) for i in 1:4)/sum((re[i + 1]^2 - re[i]^2)*T for i in 1:4)
    "Cylinder_1D_r";

  // 1-D in theta, 3 volumes, one radial layer
  Geo.Cylinder_1D_theta g1t(nTheta=3, r_inner=re[1], r_outer=re[5], dthetas=dt, angle_theta=T, length_z=L);
  Real y_1D_theta = 1
    + sum(abs(g1t.Vs[j] - (re[5]^2 - re[1]^2)/2*dt[j]*L) for j in 1:3)/sum((re[5]^2 - re[1]^2)/2*dt[j]*L for j in 1:3)
    + sum(abs(g1t.crossAreas_1[j] - (re[5] - re[1])*L) for j in 1:4)/(4*(re[5] - re[1])*L)
    + sum(abs(g1t.surfaceAreas_2a[j] - re[1]*dt[j]*L) + abs(g1t.surfaceAreas_2b[j] - re[5]*dt[j]*L) for j in 1:3)/sum((re[1] + re[5])*dt[j]*L for j in 1:3)
    + sum(abs(g1t.surfaceAreas_3a[j] - (re[5]^2 - re[1]^2)/2*dt[j]) + abs(g1t.surfaceAreas_3b[j] - (re[5]^2 - re[1]^2)/2*dt[j]) for j in 1:3)/sum((re[5]^2 - re[1]^2)*dt[j] for j in 1:3)
    "Cylinder_1D_theta";

  // 1-D in z, 3 volumes
  Geo.Cylinder_1D_z g1z(nZ=3, r_inner=re[1], r_outer=re[5], dzs=dz, angle_theta=T, length_z=L);
  Real y_1D_z = 1
    + sum(abs(g1z.Vs[k] - (re[5]^2 - re[1]^2)/2*T*dz[k]) for k in 1:3)/sum((re[5]^2 - re[1]^2)/2*T*dz[k] for k in 1:3)
    + sum(abs(g1z.crossAreas_1[k] - (re[5]^2 - re[1]^2)/2*T) for k in 1:4)/(4*(re[5]^2 - re[1]^2)/2*T)
    + sum(abs(g1z.surfaceAreas_2a[k] - re[1]*T*dz[k]) + abs(g1z.surfaceAreas_2b[k] - re[5]*T*dz[k]) for k in 1:3)/sum((re[1] + re[5])*T*dz[k] for k in 1:3)
    + sum(abs(g1z.surfaceAreas_3a[k] - (re[5] - re[1])*dz[k]) + abs(g1z.surfaceAreas_3b[k] - (re[5] - re[1])*dz[k]) for k in 1:3)/sum(2*(re[5] - re[1])*dz[k] for k in 1:3)
    "Cylinder_1D_z";

  // 2-D in r and theta, 4 x 3 volumes
  Geo.Cylinder_2D_r_theta g2rt(nR=4, nTheta=3, r_inner=re[1], r_outer=re[5], angle_theta=T, length_z=L,
    drs={{dr[i] for j in 1:3} for i in 1:4}, dthetas={{dt[j] for j in 1:3} for i in 1:4});
  Real y_2D_r_theta = 1
    + sum(abs(g2rt.Vs[i, j] - (re[i + 1]^2 - re[i]^2)/2*dt[j]*L) for i in 1:4, j in 1:3)/sum((re[i + 1]^2 - re[i]^2)/2*dt[j]*L for i in 1:4, j in 1:3)
    + sum(abs(g2rt.crossAreas_1[i, j] - re[i]*dt[j]*L) for i in 1:5, j in 1:3)/sum(re[i]*dt[j]*L for i in 1:5, j in 1:3)
    + sum(abs(g2rt.crossAreas_2[i, j] - dr[i]*L) for i in 1:4, j in 1:4)/sum(dr[i]*L for i in 1:4, j in 1:4)
    + sum(abs(g2rt.surfaceAreas_3a[i, j] - (re[i + 1]^2 - re[i]^2)/2*dt[j]) + abs(g2rt.surfaceAreas_3b[i, j] - (re[i + 1]^2 - re[i]^2)/2*dt[j]) for i in 1:4, j in 1:3)/sum((re[i + 1]^2 - re[i]^2)*dt[j] for i in 1:4, j in 1:3)
    "Cylinder_2D_r_theta";

  // 2-D in r and z, 4 x 3 volumes
  Geo.Cylinder_2D_r_z g2rz(nR=4, nZ=3, r_inner=re[1], r_outer=re[5], angle_theta=T, length_z=L,
    drs={{dr[i] for k in 1:3} for i in 1:4}, dzs={{dz[k] for k in 1:3} for i in 1:4});
  Real y_2D_r_z = 1
    + sum(abs(g2rz.Vs[i, k] - (re[i + 1]^2 - re[i]^2)/2*T*dz[k]) for i in 1:4, k in 1:3)/sum((re[i + 1]^2 - re[i]^2)/2*T*dz[k] for i in 1:4, k in 1:3)
    + sum(abs(g2rz.crossAreas_1[i, k] - re[i]*T*dz[k]) for i in 1:5, k in 1:3)/sum(re[i]*T*dz[k] for i in 1:5, k in 1:3)
    + sum(abs(g2rz.crossAreas_2[i, k] - (re[i + 1]^2 - re[i]^2)/2*T) for i in 1:4, k in 1:4)/sum((re[i + 1]^2 - re[i]^2)/2*T for i in 1:4, k in 1:4)
    + sum(abs(g2rz.surfaceAreas_3a[i, k] - dr[i]*dz[k]) + abs(g2rz.surfaceAreas_3b[i, k] - dr[i]*dz[k]) for i in 1:4, k in 1:3)/sum(2*dr[i]*dz[k] for i in 1:4, k in 1:3)
    "Cylinder_2D_r_z";

  // 2-D in theta and z, 3 x 3 volumes, one radial layer
  Geo.Cylinder_2D_theta_z g2tz(nTheta=3, nZ=3, r_inner=re[1], r_outer=re[5], angle_theta=T, length_z=L,
    dthetas={{dt[j] for k in 1:3} for j in 1:3}, dzs={{dz[k] for k in 1:3} for j in 1:3});
  Real y_2D_theta_z = 1
    + sum(abs(g2tz.Vs[j, k] - (re[5]^2 - re[1]^2)/2*dt[j]*dz[k]) for j in 1:3, k in 1:3)/sum((re[5]^2 - re[1]^2)/2*dt[j]*dz[k] for j in 1:3, k in 1:3)
    + sum(abs(g2tz.crossAreas_1[j, k] - (re[5] - re[1])*dz[k]) for j in 1:4, k in 1:3)/sum((re[5] - re[1])*dz[k] for j in 1:4, k in 1:3)
    + sum(abs(g2tz.crossAreas_2[j, k] - (re[5]^2 - re[1]^2)/2*dt[j]) for j in 1:3, k in 1:4)/sum((re[5]^2 - re[1]^2)/2*dt[j] for j in 1:3, k in 1:4)
    + sum(abs(g2tz.surfaceAreas_3a[j, k] - re[1]*dt[j]*dz[k]) + abs(g2tz.surfaceAreas_3b[j, k] - re[5]*dt[j]*dz[k]) for j in 1:3, k in 1:3)/sum((re[1] + re[5])*dt[j]*dz[k] for j in 1:3, k in 1:3)
    "Cylinder_2D_theta_z";

  // 2-D in r and z, 4 x 3 volumes, with only the inner radii given
  parameter Real ri[3] = {0.2,0.35,0.5} "Inner radii along z";
  Geo.Cylinder_2D_r_z g2ri(nR=4, nZ=3, rs_inner=ri, r_outer=re[5], angle_theta=T, length_z=L);
  Real y_taper = 1
    + sum(abs(sum(g2ri.Vs[:, k]) - (re[5]^2 - ri[k]^2)/2*T*L/3) for k in 1:3)/sum((re[5]^2 - ri[k]^2)/2*T*L/3 for k in 1:3)
    + sum(abs(g2ri.crossAreas_1[1, k] - ri[k]*T*L/3) + abs(g2ri.crossAreas_1[5, k] - re[5]*T*L/3) for k in 1:3)/sum((ri[k] + re[5])*T*L/3 for k in 1:3)
    "Cylinder_2D_r_z with an inner radius that changes along z";

  model CutFaces "Two faces at constant theta of the shapes not split in theta, as part of 2*(r_outer - r_inner)*length_z"
    parameter Modelica.Units.SI.Angle angle "Angle around the axis";
    constant Modelica.Units.SI.Length r_inner=0.2 "Inner radius";
    constant Modelica.Units.SI.Length r_outer=1 "Outer radius";
    constant Modelica.Units.SI.Length length_z=0.7 "Length";
    Geo.Cylinder_1D_r r(nR=2, r_inner=r_inner, r_outer=r_outer, length_z=length_z, angle_theta=angle);
    Geo.Cylinder_1D_z z(nZ=2, r_inner=r_inner, r_outer=r_outer, length_z=length_z, angle_theta=angle);
    Geo.Cylinder_2D_r_z r_z(nR=2, nZ=3, r_inner=r_inner, r_outer=r_outer, length_z=length_z, angle_theta=angle);
    Real A[3]={sum(r.surfaceAreas_2a) + sum(r.surfaceAreas_2b),sum(z.surfaceAreas_3a) + sum(z.surfaceAreas_3b),sum(r_z.surfaceAreas_3a) + sum(r_z.surfaceAreas_3b)}/(2*(r_outer - r_inner)*length_z);
  end CutFaces;
  CutFaces typed(angle=6.2831853) "Whole circle with the angle as a user types it: no cut";
  CutFaces short(angle=2*Modelica.Constants.pi - 1e-5) "Not quite closed: cut";
  Real y_cut = 1 + sum(abs(typed.A[i]) for i in 1:3) + sum(abs(short.A[i] - 1) for i in 1:3) "Faces at the cut";

  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={y_1D_r,y_1D_theta,y_1D_z,y_2D_r_theta,y_2D_r_z,y_2D_theta_z,y_cut,y_taper})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1), Documentation(info="<html>
<p>Each cylinder geometry, with uneven radial and axial cells and a partial ring, against closed-form volumes and face areas computed from the cell edges. Every tracked value is 1 when all volumes and faces are exact; the amount above 1 is the summed relative error. The seventh value is for shapes that are not divided around the axis: the faces at the cut have no area for a whole circle, also with an angle typed as 6.2831853, and their full area 1e-5 rad short of it. The eighth is <code>Cylinder_2D_r_z</code> with an inner radius that differs along the axis and is given alone: volume, inner and outer face of each axial layer.</p>
<p>Status: validated (reference: the closed forms).</p>
</html>"));
end FaceAreas_Cylinder;
