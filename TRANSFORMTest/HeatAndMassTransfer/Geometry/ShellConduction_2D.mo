within TRANSFORMTest.HeatAndMassTransfer.Geometry;
model ShellConduction_2D
  "Conduction along a thin spherical shell: the first temperature pattern fades at the exact rate"
  extends TRANSFORM.Icons.Example;
  package Mat = TRANSFORM.Media.Solids.CustomSolids.Lambda_50_d_7990_cp_500;
  package Geo = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  import Modelica.Constants.pi;
  // On a thin shell of radius r, a pattern T0 + dT*cos(phi) (or sin(phi)*cos(theta)) fades as
  // exp(-2*lambda/(rho*cp*r^2)*t). The amplitudes a_* are the volume-weighted projections of the
  // shell temperatures onto that pattern; rate is the exact decay rate for comparison.
  parameter Integer nPhi=30 "Volumes from pole to pole in phi_shell";
  parameter Integer nTheta=8 "Volumes around the ring in thetaPhi_shell";
  parameter Integer nPhi2=8 "Volumes from pole to pole in thetaPhi_shell";
  parameter SI.Temperature T0=500;
  parameter SI.TemperatureDifference dT=100;
  final parameter Real rate=2*50/(7990*500*1^2) "Exact decay rate, 1/s (shell radius 1 m)";

  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_2D phi_shell(
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Sphere_2D_r_phi(nR=1, nPhi=nPhi, r_inner=0.99, r_outer=1.01),
    Ts_start={{T0 + dT*cos((k - 0.5)*pi/nPhi) for k in 1:nPhi}})
    "Whole shell, split from pole to pole; all ports unconnected (insulated)";
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_2D thetaPhi_shell(
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Sphere_2D_theta_phi(nTheta=nTheta, nPhi=nPhi2, r_inner=0.99, r_outer=1.01),
    Ts_start={{T0 + dT*sin((k - 0.5)*pi/nPhi2)*cos((j - 0.5)*2*pi/nTheta) for k in 1:nPhi2} for j in 1:nTheta})
    "Whole shell, split around the ring and from pole to pole; the ring is closed below";
  Real a_phi = sum((phi_shell.materials[1, k].T - T0)*phi_shell.Vs[1, k]*cos((k - 0.5)*pi/nPhi) for k in 1:nPhi)/sum(phi_shell.Vs)
    "Amplitude of the cos(phi) pattern";
  Real a_thetaPhi = sum((thetaPhi_shell.materials[j, k].T - T0)*thetaPhi_shell.Vs[j, k]*sin((k - 0.5)*pi/nPhi2)*cos((j - 0.5)*2*pi/nTheta) for j in 1:nTheta, k in 1:nPhi2)/sum(thetaPhi_shell.Vs)
    "Amplitude of the sin(phi)*cos(theta) pattern";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={a_phi,a_thetaPhi,phi_shell.materials[1, 1].T,thetaPhi_shell.materials[1, 1].T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  for k in 1:nPhi2 loop
    connect(thetaPhi_shell.port_a1[k], thetaPhi_shell.port_b1[k]);
  end for;
  annotation (experiment(StopTime=40000, __Dymola_NumberOfIntervals=200, Tolerance=1e-08), Documentation(info="<html>
<p>Heat conduction along a thin spherical shell (radius 1 m, 2 cm thick, insulated), in the two 2-D sphere geometries that conduct along the shell. The shell starts with the first temperature pattern above a uniform temperature; that pattern fades at a known rate, 2&lambda;/(&rho;c<sub>p</sub>r<sup>2</sup>). The tracked amplitudes show how fast the model lets heat move along the shell.</p>
</html>"));
end ShellConduction_2D;
