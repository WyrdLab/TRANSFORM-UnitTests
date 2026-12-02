within TRANSFORMTest.HeatAndMassTransfer.Geometry;
model FaceAreas_Sphere
  "Volumes and face areas of the sphere geometries against closed forms from the cell edges"
  extends TRANSFORM.Icons.Example;
  package Geo = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  // A cell spans r in [r1,r2], theta (azimuth) in [t1,t2] and phi (from the pole) in [p1,p2].
  // Exact: volume (r2^3-r1^3)/3*(t2-t1)*(cos(p1)-cos(p2)); face at r: r^2*(t2-t1)*(cos(p1)-cos(p2));
  // face at theta (half plane): (r2^2-r1^2)/2*(p2-p1); face at phi (cone): (r2^2-r1^2)/2*(t2-t1)*sin(p).
  // Each y_* is 1 + the summed relative error of all volumes and faces of one geometry.
  parameter Real re[5] = {0.2,0.3,0.5,0.8,1.0} "Radial edges, uneven";
  parameter Real dr[4] = {re[i + 1] - re[i] for i in 1:4};
  parameter Real te[4] = {0,0.6,1.2,2.0} "Theta edges, partial ring";
  parameter Real dt[3] = {te[j + 1] - te[j] for j in 1:3};
  parameter Real pe[4] = {0,0.3,0.7,1.2} "Phi edges, partial cap";
  parameter Real dp[3] = {pe[k + 1] - pe[k] for k in 1:3};
  parameter Real T = te[4] "Theta extent of a geometry not split in theta";
  parameter Real P = pe[4] "Phi extent of a geometry not split in phi";

  // 1-D in r, 4 volumes
  Geo.Sphere_1D_r g1r(nR=4, r_inner=re[1], r_outer=re[5], drs=dr, angle_theta=T, angle_phi=P);
  Real y_1D_r = 1
    + sum(abs(g1r.Vs[i] - (re[i + 1]^3 - re[i]^3)/3*T*(1 - cos(P))) for i in 1:4)/sum((re[i + 1]^3 - re[i]^3)/3*T*(1 - cos(P)) for i in 1:4)
    + sum(abs(g1r.crossAreas_1[i] - re[i]^2*T*(1 - cos(P))) for i in 1:5)/sum(re[i]^2*T*(1 - cos(P)) for i in 1:5)
    + sum(abs(g1r.surfaceAreas_2a[i] - (re[i + 1]^2 - re[i]^2)/2*P) + abs(g1r.surfaceAreas_2b[i] - (re[i + 1]^2 - re[i]^2)/2*P) for i in 1:4)/sum((re[i + 1]^2 - re[i]^2)*P for i in 1:4)
    + sum(abs(g1r.surfaceAreas_3a[i] - 0) + abs(g1r.surfaceAreas_3b[i] - (re[i + 1]^2 - re[i]^2)/2*T*sin(P)) for i in 1:4)/sum((re[i + 1]^2 - re[i]^2)/2*T*sin(P) for i in 1:4)
    "Sphere_1D_r";

  // 1-D in theta, 3 volumes, one radial layer
  Geo.Sphere_1D_theta g1t(nTheta=3, r_inner=re[1], r_outer=re[5], dthetas=dt, angle_theta=T, angle_phi=P);
  Real y_1D_theta = 1
    + sum(abs(g1t.Vs[j] - (re[5]^3 - re[1]^3)/3*dt[j]*(1 - cos(P))) for j in 1:3)/sum((re[5]^3 - re[1]^3)/3*dt[j]*(1 - cos(P)) for j in 1:3)
    + sum(abs(g1t.crossAreas_1[j] - (re[5]^2 - re[1]^2)/2*P) for j in 1:4)/(4*(re[5]^2 - re[1]^2)/2*P)
    + sum(abs(g1t.surfaceAreas_2a[j] - re[1]^2*dt[j]*(1 - cos(P))) + abs(g1t.surfaceAreas_2b[j] - re[5]^2*dt[j]*(1 - cos(P))) for j in 1:3)/sum((re[1]^2 + re[5]^2)*dt[j]*(1 - cos(P)) for j in 1:3)
    + sum(abs(g1t.surfaceAreas_3a[j] - 0) + abs(g1t.surfaceAreas_3b[j] - (re[5]^2 - re[1]^2)/2*dt[j]*sin(P)) for j in 1:3)/sum((re[5]^2 - re[1]^2)/2*dt[j]*sin(P) for j in 1:3)
    "Sphere_1D_theta";

  // 2-D in r and theta, 4 x 3 volumes
  Geo.Sphere_2D_r_theta g2rt(nR=4, nTheta=3, r_inner=re[1], r_outer=re[5], angle_theta=T, angle_phi=P,
    drs={{dr[i] for j in 1:3} for i in 1:4}, dthetas={{dt[j] for j in 1:3} for i in 1:4});
  Real y_2D_r_theta = 1
    + sum(abs(g2rt.Vs[i, j] - (re[i + 1]^3 - re[i]^3)/3*dt[j]*(1 - cos(P))) for i in 1:4, j in 1:3)/sum((re[i + 1]^3 - re[i]^3)/3*dt[j]*(1 - cos(P)) for i in 1:4, j in 1:3)
    + sum(abs(g2rt.crossAreas_1[i, j] - re[i]^2*dt[j]*(1 - cos(P))) for i in 1:5, j in 1:3)/sum(re[i]^2*dt[j]*(1 - cos(P)) for i in 1:5, j in 1:3)
    + sum(abs(g2rt.crossAreas_2[i, j] - (re[i + 1]^2 - re[i]^2)/2*P) for i in 1:4, j in 1:4)/sum((re[i + 1]^2 - re[i]^2)/2*P for i in 1:4, j in 1:4)
    + sum(abs(g2rt.surfaceAreas_3a[i, j] - 0) + abs(g2rt.surfaceAreas_3b[i, j] - (re[i + 1]^2 - re[i]^2)/2*dt[j]*sin(P)) for i in 1:4, j in 1:3)/sum((re[i + 1]^2 - re[i]^2)/2*dt[j]*sin(P) for i in 1:4, j in 1:3)
    "Sphere_2D_r_theta";

  // 2-D in r and phi, 4 x 3 volumes
  Geo.Sphere_2D_r_phi g2rp(nR=4, nPhi=3, r_inner=re[1], r_outer=re[5], angle_theta=T, angle_phi=P,
    drs={{dr[i] for k in 1:3} for i in 1:4}, dphis={{dp[k] for k in 1:3} for i in 1:4});
  Real y_2D_r_phi = 1
    + sum(abs(g2rp.Vs[i, k] - (re[i + 1]^3 - re[i]^3)/3*T*(cos(pe[k]) - cos(pe[k + 1]))) for i in 1:4, k in 1:3)/sum((re[i + 1]^3 - re[i]^3)/3*T*(cos(pe[k]) - cos(pe[k + 1])) for i in 1:4, k in 1:3)
    + sum(abs(g2rp.crossAreas_1[i, k] - re[i]^2*T*(cos(pe[k]) - cos(pe[k + 1]))) for i in 1:5, k in 1:3)/sum(re[i]^2*T*(cos(pe[k]) - cos(pe[k + 1])) for i in 1:5, k in 1:3)
    + sum(abs(g2rp.crossAreas_2[i, k] - (re[i + 1]^2 - re[i]^2)/2*T*sin(pe[k])) for i in 1:4, k in 1:4)/sum((re[i + 1]^2 - re[i]^2)/2*T*sin(pe[k]) for i in 1:4, k in 1:4)
    + sum(abs(g2rp.surfaceAreas_3a[i, k] - (re[i + 1]^2 - re[i]^2)/2*dp[k]) + abs(g2rp.surfaceAreas_3b[i, k] - (re[i + 1]^2 - re[i]^2)/2*dp[k]) for i in 1:4, k in 1:3)/sum((re[i + 1]^2 - re[i]^2)*dp[k] for i in 1:4, k in 1:3)
    "Sphere_2D_r_phi";

  // 2-D in theta and phi, 3 x 3 volumes, one radial layer
  Geo.Sphere_2D_theta_phi g2tp(nTheta=3, nPhi=3, r_inner=re[1], r_outer=re[5], angle_theta=T, angle_phi=P,
    dthetas={{dt[j] for k in 1:3} for j in 1:3}, dphis={{dp[k] for k in 1:3} for j in 1:3});
  Real y_2D_theta_phi = 1
    + sum(abs(g2tp.Vs[j, k] - (re[5]^3 - re[1]^3)/3*dt[j]*(cos(pe[k]) - cos(pe[k + 1]))) for j in 1:3, k in 1:3)/sum((re[5]^3 - re[1]^3)/3*dt[j]*(cos(pe[k]) - cos(pe[k + 1])) for j in 1:3, k in 1:3)
    + sum(abs(g2tp.crossAreas_1[j, k] - (re[5]^2 - re[1]^2)/2*dp[k]) for j in 1:4, k in 1:3)/sum((re[5]^2 - re[1]^2)/2*dp[k] for j in 1:4, k in 1:3)
    + sum(abs(g2tp.crossAreas_2[j, k] - (re[5]^2 - re[1]^2)/2*dt[j]*sin(pe[k])) for j in 1:3, k in 1:4)/sum((re[5]^2 - re[1]^2)/2*dt[j]*sin(pe[k]) for j in 1:3, k in 1:4)
    + sum(abs(g2tp.surfaceAreas_3a[j, k] - re[1]^2*dt[j]*(cos(pe[k]) - cos(pe[k + 1]))) + abs(g2tp.surfaceAreas_3b[j, k] - re[5]^2*dt[j]*(cos(pe[k]) - cos(pe[k + 1]))) for j in 1:3, k in 1:3)/sum((re[1]^2 + re[5]^2)*dt[j]*(cos(pe[k]) - cos(pe[k + 1])) for j in 1:3, k in 1:3)
    "Sphere_2D_theta_phi";

  // 3-D, 3 x 3 x 3 volumes (equal counts; unequal counts are a separate test)
  parameter Real re3[4] = {0.2,0.3,0.5,1.0};
  Geo.Sphere_3D g3(nR=3, nTheta=3, nPhi=3, r_inner=re3[1], r_outer=re3[4], angle_theta=T, angle_phi=P,
    drs={{{re3[i + 1] - re3[i] for k in 1:3} for j in 1:3} for i in 1:3},
    dthetas={{{dt[j] for k in 1:3} for j in 1:3} for i in 1:3},
    dphis={{{dp[k] for k in 1:3} for j in 1:3} for i in 1:3});
  Real y_3D = 1
    + sum(abs(g3.Vs[i, j, k] - (re3[i + 1]^3 - re3[i]^3)/3*dt[j]*(cos(pe[k]) - cos(pe[k + 1]))) for i in 1:3, j in 1:3, k in 1:3)/sum((re3[i + 1]^3 - re3[i]^3)/3*dt[j]*(cos(pe[k]) - cos(pe[k + 1])) for i in 1:3, j in 1:3, k in 1:3)
    + sum(abs(g3.crossAreas_1[i, j, k] - re3[i]^2*dt[j]*(cos(pe[k]) - cos(pe[k + 1]))) for i in 1:4, j in 1:3, k in 1:3)/sum(re3[i]^2*dt[j]*(cos(pe[k]) - cos(pe[k + 1])) for i in 1:4, j in 1:3, k in 1:3)
    + sum(abs(g3.crossAreas_2[i, j, k] - (re3[i + 1]^2 - re3[i]^2)/2*dp[k]) for i in 1:3, j in 1:4, k in 1:3)/sum((re3[i + 1]^2 - re3[i]^2)/2*dp[k] for i in 1:3, j in 1:4, k in 1:3)
    + sum(abs(g3.crossAreas_3[i, j, k] - (re3[i + 1]^2 - re3[i]^2)/2*dt[j]*sin(pe[k])) for i in 1:3, j in 1:3, k in 1:4)/sum((re3[i + 1]^2 - re3[i]^2)/2*dt[j]*sin(pe[k]) for i in 1:3, j in 1:3, k in 1:4)
    "Sphere_3D";

  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={y_1D_r,y_1D_theta,y_2D_r_theta,y_2D_r_phi,y_2D_theta_phi,y_3D})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1), Documentation(info="<html>
<p>Each sphere geometry, with uneven radial cells and a partial ring and cap, against closed-form volumes and face areas computed from the cell edges. Every tracked value is 1 when all volumes and faces are exact; the amount above 1 is the summed relative error.</p>
</html>"));
end FaceAreas_Sphere;
