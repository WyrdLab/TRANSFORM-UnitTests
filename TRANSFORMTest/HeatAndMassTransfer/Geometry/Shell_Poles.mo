within TRANSFORMTest.HeatAndMassTransfer.Geometry;
model Shell_Poles "Conduction from pole to pole of a thin spherical shell: nothing passes the poles, whatever is exposed or connected there"
  extends TRANSFORM.Icons.Example;
  package Mat = TRANSFORM.Media.Solids.CustomSolids.Lambda_50_d_7990_cp_500;
  package Geo = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  package DM = TRANSFORM.HeatAndMassTransfer.DiscritizedModels;
  import Modelica.Constants.pi;
  constant Integer n=6 "Volumes from pole to pole";
  model Shell "Insulated shell with the pattern cos(phi) at the start"
    extends DM.Conduction_2D(
      redeclare package Material = Mat,
      energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
      redeclare model Geometry = Geo.Sphere_2D_r_phi(nR=1, nPhi=n, r_inner=0.99, r_outer=1.01),
      Ts_start={{500 + 100*cos((k - 0.5)*pi/n) for k in 1:n}});
    Real a=sum((materials[1, k].T - 500)*geometry.Vs[1, k]*cos((k - 0.5)*pi/n) for k in 1:n)/sum(geometry.Vs) "Amplitude of the pattern";
  end Shell;
  model Shell_Flux "Insulated shell with ParabolicFlux and a pattern of volume averages at the start"
    parameter SI.Angle dphi[:]=fill(pi/n, n) "Angles of the volumes";
    parameter Real p[size(dphi, 1)] "Volume averages of the pattern";
    extends DM.Conduction_2D(
      redeclare package Material = Mat,
      energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
      redeclare model ConductionModel = DM.BaseClasses.Dimensions_2.ParabolicFlux,
      redeclare model Geometry = Geo.Sphere_2D_r_phi(nR=1, nPhi=size(dphi, 1), r_inner=0.99, r_outer=1.01, dphis={dphi}),
      Ts_start={{500 + 100*p[k] for k in 1:size(dphi, 1)}});
    Real a=sum((materials[1, k].T - 500)*geometry.Vs[1, k]*p[k] for k in 1:size(dphi, 1))/sum(geometry.Vs[1, k]*p[k]^2 for k in 1:size(dphi, 1))
      "Amplitude of the pattern";
  end Shell_Flux;
  model Shell_theta_phi "The shell of Shell, divided around the axis too"
    extends DM.Conduction_2D(
      redeclare package Material = Mat,
      energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
      redeclare model Geometry = Geo.Sphere_2D_theta_phi(nTheta=2, nPhi=n, r_inner=0.99, r_outer=1.01),
      Ts_start={{500 + 100*cos((k - 0.5)*pi/n) for k in 1:n} for j in 1:2});
    Real a=sum((materials[1, k].T - 500)*geometry.Vs[1, k]*cos((k - 0.5)*pi/n) for k in 1:n)/sum(geometry.Vs[1, k] for k in 1:n) "Amplitude of the pattern";
  end Shell_theta_phi;
  model Shell_3D "The shell of Shell in 3-D"
    extends DM.Conduction_3D(
      redeclare package Material = Mat,
      energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
      redeclare model Geometry = Geo.Sphere_3D(nR=1, nTheta=2, nPhi=n, r_inner=0.99, r_outer=1.01),
      Ts_start={{{500 + 100*cos((k - 0.5)*pi/n) for k in 1:n} for j in 1:2}});
    Real a=sum((materials[1, 1, k].T - 500)*geometry.Vs[1, 1, k]*cos((k - 0.5)*pi/n) for k in 1:n)/sum(geometry.Vs[1, 1, k] for k in 1:n) "Amplitude of the pattern";
  end Shell_3D;
  Shell first "State at the first pole, the default";
  Shell both(exposeState_b2=true) "States at both poles";
  Shell none(exposeState_a2=false) "No state at the poles";
  Shell joined "Poles connected with each other";
  Shell held "Last pole held at 300 K";
  Shell joined_flux(redeclare model ConductionModel = DM.BaseClasses.Dimensions_2.ParabolicFlux) "ParabolicFlux, poles connected with each other";
  Shell both_flux(exposeState_b2=true, redeclare model ConductionModel = DM.BaseClasses.Dimensions_2.ParabolicFlux) "ParabolicFlux, states at both poles";
  parameter SI.Angle dphi_thin[n]=cat(1, {0.001}, fill((pi - 0.001)/(n - 1), n - 1)) "Angles with a very thin volume at the first pole";
  Shell_Flux second(dphi=fill(pi/4, 4), p={average_P2((k - 1)*pi/4, k*pi/4) for k in 1:4}) "ParabolicFlux, pattern (3*cos(phi)^2 - 1)/2";
  Shell_Flux thin(dphi=dphi_thin, p={average_P1(sum(dphi_thin[1:k]) - dphi_thin[k], sum(dphi_thin[1:k])) for k in 1:n})
    "ParabolicFlux, very thin first volume, pattern cos(phi), poles connected with each other";
  Shell_theta_phi both_theta_phi(exposeState_b2=true) "Sphere_2D_theta_phi, states at both poles";
  Shell_theta_phi none_theta_phi(exposeState_a2=false) "Sphere_2D_theta_phi, no state at the poles";
  Shell_3D both_3D(exposeState_b3=true) "Sphere_3D, states at both poles";
  Shell_3D none_3D(exposeState_a3=false) "Sphere_3D, no state at the poles";
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature cold(T=300);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=13, x={first.a,both.a,none.a,joined.a,held.a,joined_flux.a,both_flux.a,second.a,thin.a,both_theta_phi.a,none_theta_phi.a,both_3D.a,none_3D.a})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
protected
  function average_P1 "Average of cos(phi) over a volume between two angles"
    input SI.Angle phi_1;
    input SI.Angle phi_2;
    output Real p;
  algorithm
    p := (cos(phi_1) + cos(phi_2))/2;
  end average_P1;
  function average_P2 "Average of (3*cos(phi)^2 - 1)/2 over a volume between two angles"
    input SI.Angle phi_1;
    input SI.Angle phi_2;
    output Real p;
  algorithm
    p := (cos(phi_1)^2 + cos(phi_1)*cos(phi_2) + cos(phi_2)^2 - 1)/2;
  end average_P2;
equation
  connect(joined.port_a2, joined.port_b2);
  connect(cold.port, held.port_b2[1]);
  connect(joined_flux.port_a2, joined_flux.port_b2);
  connect(thin.port_a2, thin.port_b2);
  annotation (experiment(StopTime=40000, Interval=400, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the poles of a sphere in <code>Conduction_2D</code>. A thin insulated shell of 1 m radius, divided into six volumes from pole
to pole, starts with the temperature pattern cos(&phi;) above a uniform 500 K, and the pattern fades. The face at a pole has no area, so the result
must not depend on what is exposed or connected there.</p>
<p>x[1] to x[5]: amplitude of the pattern with the state exposed at the first pole, at both, at none, with the two poles connected, and with the last
pole held at 300 K. x[6], x[7]: with the flow model <code>ParabolicFlux</code>, the poles connected, and states at both.</p>
<p>x[8]: <code>ParabolicFlux</code> with the state at the first pole and the pattern (3 cos<sup>2</sup>(&phi;) - 1)/2, which fades three times as
fast and is symmetric, so that the end volumes count. x[9]: <code>ParabolicFlux</code> with the poles connected and a first volume of only
0.001 rad. x[10] to x[13]: the shell of x[2] and x[3], states at both poles and at none, with <code>Sphere_2D_theta_phi</code> and with
<code>Sphere_3D</code>.</p>
<p>Status: validated (reference: the same finite volume scheme, steps from center to center, solved outside Modelica for x[1] to x[5] and
x[10] to x[13]; the exact rate of decay, 2*lambda/(rho*cp*r^2), for x[6], x[7] and x[9], and 6*lambda/(rho*cp*r^2) for x[8]).</p>
</html>"));
end Shell_Poles;
