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
  Shell first "State at the first pole, the default";
  Shell both(exposeState_b2=true) "States at both poles";
  Shell none(exposeState_a2=false) "No state at the poles";
  Shell joined "Poles connected with each other";
  Shell held "Last pole held at 300 K";
  Shell joined_flux(redeclare model ConductionModel = DM.BaseClasses.Dimensions_2.ParabolicFlux) "ParabolicFlux, poles connected with each other";
  Shell both_flux(exposeState_b2=true, redeclare model ConductionModel = DM.BaseClasses.Dimensions_2.ParabolicFlux) "ParabolicFlux, states at both poles";
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature cold(T=300);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={first.a,both.a,none.a,joined.a,held.a,joined_flux.a,both_flux.a})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(joined.port_a2, joined.port_b2);
  connect(cold.port, held.port_b2[1]);
  connect(joined_flux.port_a2, joined_flux.port_b2);
  annotation (experiment(StopTime=40000, Interval=400, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the poles of a sphere in <code>Conduction_2D</code>. A thin insulated shell of 1 m radius, divided into six volumes from pole
to pole, starts with the temperature pattern cos(&phi;) above a uniform 500 K, and the pattern fades. The face at a pole has no area, so the result
must not depend on what is exposed or connected there.</p>
<p>x[1] to x[5]: amplitude of the pattern with the state exposed at the first pole, at both, at none, with the two poles connected, and with the last
pole held at 300 K. x[6], x[7]: with the flow model <code>ParabolicFlux</code>, the poles connected, and states at both.</p>
<p>Status: validated (reference: the same finite volume scheme, steps from center to center, solved outside Modelica for x[1] to x[5]; the exact rate of
decay, 2*lambda/(rho*cp*r^2), for x[6] and x[7]).</p>
</html>"));
end Shell_Poles;
