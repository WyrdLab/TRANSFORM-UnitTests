within TRANSFORMTest.HeatAndMassTransfer.Resistances;
model Resistances_NoTransfer "Lumped bodies that cool through resistances whose coefficient falls to 0"
  extends TRANSFORM.Icons.Example;
  import Modelica.Fluid.Types.Dynamics;
  package BC = TRANSFORM.HeatAndMassTransfer.BoundaryConditions;
  package Res = TRANSFORM.HeatAndMassTransfer.Resistances;
  model Body = TRANSFORM.HeatAndMassTransfer.Volumes.UnitVolume (V=1e-4, d=2000, cp=500, energyDynamics=Dynamics.FixedInitial) "100 J/K";
  parameter SI.Time t_0=60 "Time from which nothing passes";
  Real s=max(0, 1 - time/t_0) "Falls from 1 to 0";
  Body body[7](T_start={900,800,1100,700,650,600,1000});
  Res.Heat.Convection convection(surfaceArea=0.05, alpha=70*s);
  Res.Heat.Fin fin(surfaceArea=0.08, alpha=60, eta=0.8*s);
  Res.Heat.Radiation radiation(surfaceArea=0.06, epsilon=0.7*s);
  Res.Heat.Plane plane(L=0.02, crossArea=0.03, lambda=1.5*s);
  Res.Heat.Cylinder cylinder(L=0.4, r_in=0.01, r_out=0.03, lambda=0.9*s);
  Res.Heat.Sphere sphere(r_in=0.02, r_out=0.05, lambda=3*s);
  Res.Heat.SemiInfinitePlane deep(crossArea=0.04, lambda=2*s, alpha_d=1e-6, t=40);
  BC.Heat.Temperature cold(T=300);
  // Two substances: the coefficient of the second falls to 0
  TRANSFORM.HeatAndMassTransfer.Volumes.UnitVolume_wTraceMass film_volume(
    V=1e-3, d=2000, cp=500, nC=2, C_start={8,6}, traceDynamics=Dynamics.FixedInitial);
  TRANSFORM.HeatAndMassTransfer.Volumes.UnitVolume_wTraceMass layer_volume(
    V=1e-12, d=2000, cp=500, nC=2, C_start={7,9}, traceDynamics=Dynamics.FixedInitial);
  Res.Mass.Convection film(nC=2, surfaceArea=0.03, alphaM={4e-4,9e-4*s});
  Res.Mass.Plane layer(nC=2, L=1e-4, crossArea=0.02, D_ab={2e-16,3e-16*s});
  BC.Mass.Concentration clean(nC=2, C={1,2});
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={body[1].T,body[2].T,body[3].T,sum(body[4:7].T),film_volume.C[2],layer_volume.C[2]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(body[1].port, convection.port_a);
  connect(body[2].port, fin.port_a);
  connect(body[3].port, radiation.port_a);
  connect(body[4].port, plane.port_a);
  connect(body[5].port, cylinder.port_a);
  connect(body[6].port, sphere.port_a);
  connect(body[7].port, deep.port_a);
  connect(convection.port_b, cold.port);
  connect(fin.port_b, cold.port);
  connect(radiation.port_b, cold.port);
  connect(plane.port_b, cold.port);
  connect(cylinder.port_b, cold.port);
  connect(sphere.port_b, cold.port);
  connect(deep.port_b, cold.port);
  connect(film_volume.portM, film.port_a);
  connect(layer_volume.portM, layer.port_a);
  connect(film.port_b, clean.port);
  connect(layer.port_b, clean.port);
  annotation (experiment(StopTime=100, Interval=1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>HeatAndMassTransfer.Resistances</code> without heat or mass transfer. Lumped bodies of 100 J/K cool to 300 K through resistances whose
coefficient falls linearly to 0 at 60 s and stays there; from then on the bodies keep their temperature.</p>
<p>x[1]: convection. x[2]: fin whose efficiency falls. x[3]: radiation whose emissivity falls. x[4]: sum of the temperatures of the bodies behind a plane, a
cylinder, a sphere and a semi-infinite solid whose conductivity falls. x[5], x[6]: concentration of the second of two substances behind convection and behind
a layer with a diffusion coefficient of 3e-16 m2/s at the start.</p>
<p>Status: validated (reference: exponential solutions; for the radiation the integral of 1/(T^4 - 300^4), both outside Modelica).</p>
</html>"));
end Resistances_NoTransfer;
