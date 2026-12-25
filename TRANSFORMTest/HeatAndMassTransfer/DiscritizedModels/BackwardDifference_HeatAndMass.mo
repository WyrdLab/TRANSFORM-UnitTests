within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model BackwardDifference_HeatAndMass "Cooling arcs and heated shells with BackwardDifference_1O and BackwardDifferenceMass_1O"
  extends TRANSFORM.Icons.Example;
  package Geo = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  package DM = TRANSFORM.HeatAndMassTransfer.DiscritizedModels;
  package Dim1 = DM.BaseClasses.Dimensions_1;
  package BC = TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat;
  import Modelica.Constants.pi;
  import Modelica.Fluid.Types.Dynamics;
  parameter SI.Time t_end=1000 "Length of the run";
  model Arc "Insulated arc of 2 rad with cosine profiles of temperature and of two substances"
    parameter Integer n "Volumes along the arc";
    DM.HMTransfer_1D wall(
      nC=2,
      exposeState_a1=false,
      exposeState_b1=false,
      energyDynamics=Dynamics.FixedInitial,
      redeclare package Material = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_8000_cp_500,
      redeclare model Geometry = Geo.Cylinder_1D_theta (nTheta=n, r_inner=0.1, r_outer=0.12, angle_theta=2, length_z=0.3),
      redeclare model ConductionModel = Dim1.BackwardDifference_1O,
      redeclare model DiffusionModel = Dim1.BackwardDifferenceMass_1O,
      redeclare model DiffusionCoeff = TRANSFORM.Media.ClosureModels.MassDiffusionCoefficient.Models.GenericCoefficient (D_abs0={8e-6,1.5e-6}),
      Ts_start={500 + 80*cos(pi*(i - 0.5)/n) for i in 1:n},
      Cs_start={{3 + 2*cos(pi*(i - 0.5)/n),5 - 4*cos(2*pi*(i - 0.5)/n)} for i in 1:n});
  end Arc;
  Arc arc4(n=4);
  Arc arc16(n=16);
  model Shell = DM.Conduction_1D (
      exposeState_a1=false,
      exposeState_b1=false,
      energyDynamics=Dynamics.SteadyState,
      T_a1_start=500,
      redeclare package Material = TRANSFORM.Media.Solids.SS316,
      redeclare model ConductionModel = Dim1.BackwardDifference_1O) "Steady shell of a steel whose conductivity rises with temperature";
  Shell cylinder(redeclare model Geometry = Geo.Cylinder_1D_r (nR=5, r_inner=0.05, drs={0.004,0.006,0.01,0.012,0.018}, angle_theta=2.5, length_z=0.4));
  DM.HMTransfer_1D diffusion(
    nC=1,
    exposeState_a1=false,
    exposeState_b1=false,
    energyDynamics=Dynamics.FixedInitial,
    traceDynamics=Dynamics.SteadyState,
    redeclare package Material = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_8000_cp_500,
    redeclare model Geometry = Geo.Cylinder_1D_r (nR=4, r_inner=0.02, drs={0.01,0.005,0.02,0.015}, angle_theta=1.5, length_z=0.6),
    redeclare model DiffusionModel = Dim1.BackwardDifferenceMass_1O,
    redeclare model DiffusionCoeff = TRANSFORM.Media.ClosureModels.MassDiffusionCoefficient.Models.GenericCoefficient (D_abs0={3e-6})) "Steady diffusion through a shell";
  Shell sphere(redeclare model Geometry = Geo.Sphere_1D_r (nR=3, r_inner=0.05, drs={0.01,0.015,0.025}, angle_theta=2.5, angle_phi=1.2));
  Shell sphere24(redeclare model Geometry = Geo.Sphere_1D_r (nR=24, r_inner=0.05, r_outer=0.1, angle_theta=2.5, angle_phi=1.2));
  BC.Temperature hot[3](each use_port=true, each T_ext=600 + 200*time/t_end);
  BC.Temperature cold[3](each T=350);
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Mass.Concentration rich(use_port=true, C_ext={4 + 6*time/t_end});
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Mass.Concentration lean(C={1});
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={arc4.wall.materials[1].T,arc16.wall.materials[1].T,diffusion.portM_a1.n_flow[1]*1e6,arc16.wall.Cs[1, 1],
        arc16.wall.Cs[16, 2],cylinder.port_a1.Q_flow,cylinder.materials[3].T,sphere.port_a1.Q_flow,sphere24.port_a1.Q_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(hot[1].port, cylinder.port_a1);
  connect(cylinder.port_b1, cold[1].port);
  connect(hot[2].port, sphere.port_a1);
  connect(sphere.port_b1, cold[2].port);
  connect(hot[3].port, sphere24.port_a1);
  connect(sphere24.port_b1, cold[3].port);
  connect(rich.port, diffusion.portM_a1);
  connect(diffusion.portM_b1, lean.port);
  annotation (experiment(StopTime=1000, Interval=5, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>BackwardDifference_1O</code> and <code>BackwardDifferenceMass_1O</code>.</p>
<p>An insulated arc of 2 rad with 4 and with 16 volumes starts with a temperature and a first concentration that follow half a period of a cosine along the arc,
and a second concentration that follows a full period. Each profile keeps its shape and fades. x[1], x[2]: temperature of the first volume with 4 and with 16
volumes. x[4]: first concentration there with 16 volumes. x[5]: second concentration at the other end, 16 volumes.</p>
<p>x[3]: molar flow rate in 1e-6 mol/s of a substance that diffuses through a sector of a cylinder in four rings of unequal thickness, steady, while its concentration inside
rises from 4 to 10 mol/m3.</p>
<p>Steady shells between 600 to 800 K inside and 350 K outside. x[6], x[7]: heat flow rate through a sector of a cylinder and
temperature of its third ring, five rings of unequal thickness. x[8], x[9]: heat flow rate through a part of a sphere with three unequal and with 24
equal layers.</p>
<p>Status: validated (reference: the fading of a cosine profile on a grid; for the shells the integral of the conductivity
and the steps in series, for x[9] the exact resistance of the sphere, by hand).</p>
</html>"));
end BackwardDifference_HeatAndMass;
