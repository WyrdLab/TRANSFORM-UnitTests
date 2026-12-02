within TRANSFORMTest.HeatAndMassTransfer.Geometry;
model Sphere_3D_UnequalCounts
  "Sphere_3D with different volume counts in r, theta and phi: areas against closed forms, and conduction along a shell"
  extends TRANSFORM.Icons.Example;
  package Mat = TRANSFORM.Media.Solids.CustomSolids.Lambda_50_d_7990_cp_500;
  package Geo = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  import Modelica.Constants.pi;
  // Exact areas as in FaceAreas_Sphere. y_* is 1 + the summed relative error of all volumes and faces.
  parameter Real re[5] = {0.2,0.3,0.5,0.8,1.0} "Radial edges, uneven";
  parameter Real te[4] = {0,0.6,1.2,2.0} "Theta edges, partial ring";
  parameter Real dt[3] = {te[j + 1] - te[j] for j in 1:3};
  parameter Real pe[3] = {0,0.5,1.2} "Phi edges, partial cap";
  parameter Real dp[2] = {pe[k + 1] - pe[k] for k in 1:2};
  Geo.Sphere_3D g(nR=4, nTheta=3, nPhi=2, r_inner=re[1], r_outer=re[5], angle_theta=te[4], angle_phi=pe[3],
    drs={{{re[i + 1] - re[i] for k in 1:2} for j in 1:3} for i in 1:4},
    dthetas={{{dt[j] for k in 1:2} for j in 1:3} for i in 1:4},
    dphis={{{dp[k] for k in 1:2} for j in 1:3} for i in 1:4}) "4 x 3 x 2 volumes, partial ring and cap";
  Real y_partial = 1
    + sum(abs(g.Vs[i, j, k] - (re[i + 1]^3 - re[i]^3)/3*dt[j]*(cos(pe[k]) - cos(pe[k + 1]))) for i in 1:4, j in 1:3, k in 1:2)/sum((re[i + 1]^3 - re[i]^3)/3*dt[j]*(cos(pe[k]) - cos(pe[k + 1])) for i in 1:4, j in 1:3, k in 1:2)
    + sum(abs(g.crossAreas_1[i, j, k] - re[i]^2*dt[j]*(cos(pe[k]) - cos(pe[k + 1]))) for i in 1:5, j in 1:3, k in 1:2)/sum(re[i]^2*dt[j]*(cos(pe[k]) - cos(pe[k + 1])) for i in 1:5, j in 1:3, k in 1:2)
    + sum(abs(g.crossAreas_2[i, j, k] - (re[i + 1]^2 - re[i]^2)/2*dp[k]) for i in 1:4, j in 1:4, k in 1:2)/sum((re[i + 1]^2 - re[i]^2)/2*dp[k] for i in 1:4, j in 1:4, k in 1:2)
    + sum(abs(g.crossAreas_3[i, j, k] - (re[i + 1]^2 - re[i]^2)/2*dt[j]*sin(pe[k])) for i in 1:4, j in 1:3, k in 1:3)/sum((re[i + 1]^2 - re[i]^2)/2*dt[j]*sin(pe[k]) for i in 1:4, j in 1:3, k in 1:3)
    "Sphere_3D, partial";

  // Thin whole shell, 1 x 8 x 6 volumes: the pattern sin(phi)*cos(theta) fades at 2*lambda/(rho*cp*r^2)
  parameter Integer nTheta=8;
  parameter Integer nPhi=6;
  parameter SI.Temperature T0=500;
  parameter SI.TemperatureDifference dT=100;
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_3D shell(
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Sphere_3D(nR=1, nTheta=nTheta, nPhi=nPhi, r_inner=0.99, r_outer=1.01),
    Ts_start={{{T0 + dT*sin((k - 0.5)*pi/nPhi)*cos((j - 0.5)*2*pi/nTheta) for k in 1:nPhi} for j in 1:nTheta}})
    "Whole shell; the ring is closed below, the other ports are unconnected (insulated)";
  Real a_shell = sum((shell.materials[1, j, k].T - T0)*shell.Vs[1, j, k]*sin((k - 0.5)*pi/nPhi)*cos((j - 0.5)*2*pi/nTheta) for j in 1:nTheta, k in 1:nPhi)/sum(shell.Vs)
    "Amplitude of the sin(phi)*cos(theta) pattern";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={y_partial,a_shell,shell.materials[1, 1, 1].T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(shell.port_a2, shell.port_b2);
  annotation (experiment(StopTime=40000, __Dymola_NumberOfIntervals=200, Tolerance=1e-08), Documentation(info="<html>
<p>Sphere_3D with a different number of volumes in each direction. The volumes and face areas of a partial sphere are compared with closed forms from the cell edges (the tracked value is 1 when all are exact), and a thin insulated shell shows how fast heat moves along it: the first temperature pattern fades as exp(-2&lambda;t/(&rho;c<sub>p</sub>r<sup>2</sup>)).</p>
</html>"));
end Sphere_3D_UnequalCounts;
