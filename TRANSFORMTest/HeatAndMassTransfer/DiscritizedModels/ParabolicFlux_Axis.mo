within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model ParabolicFlux_Axis "State at the axis of a rod or at the center of a ball with four or more volumes, with ParabolicFlux"
  extends TRANSFORM.Icons.Example;
  package Mat=TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_8000_cp_500;
  package Geo=TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  package BC=TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat;
  package Dim1=TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1;
  import Modelica.Constants.pi;
  parameter Real R=0.05 "Outer radius";
  parameter Real q0=1e6 "Heat source at the center, q0*(1 - c*r^2/R^2)";
  parameter Real c=0.8;
  model Ball "Steady ball, state at the center"
    parameter Integer n;
    parameter Real R;
    parameter Real q0;
    parameter Real c;
    final parameter Real rf[n + 1]={R*i/n for i in 0:n};
    TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_1D w(
      exposeState_a1=true,
      exposeState_b1=false,
      energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
      T_a1_start=315,
      T_b1_start=300,
      redeclare package Material = Mat,
      redeclare model Geometry = Geo.Sphere_1D_r(nR=n,r_inner=0,r_outer=R),
      redeclare model ConductionModel = Dim1.ParabolicFlux,
      redeclare model InternalHeatModel = Dim1.VolumetricHeatGeneration(
        q_ppps={q0*(1 - c*3/5*(rf[i + 1]^5 - rf[i]^5)/(rf[i + 1]^3 - rf[i]^3)/R^2) for i in 1:n}));
    BC.Adiabatic a;
    BC.Temperature b(T=300);
  equation
    connect(a.port, w.port_a1);
    connect(w.port_b1, b.port);
  end Ball;
  Ball ball4(n=4,R=R,q0=q0,c=c);
  Ball ball5(n=5,R=R,q0=q0,c=c);
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_1D rod(
    exposeState_a1=true,
    exposeState_b1=false,
    T_a1_start=300,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_1D_r(nR=4,r_inner=0,r_outer=R,length_z=1),
    redeclare model ConductionModel = Dim1.ParabolicFlux) "Rod whose surface steps from 300 K to 400 K";
  BC.Adiabatic a_rod;
  BC.Temperature b_rod(use_port=true);
  Modelica.Blocks.Sources.Step step(offset=300,height=100,startTime=1);
  // The matrix of a line and of the same line seen from the other end
  constant Integer n=5;
  final parameter Real rf[n + 1]={i/n for i in 0:n};
  final parameter Real A[n + 1]={4*pi*rf[i]^2 for i in 1:n + 1};
  final parameter Real V[n]={4/3*pi*(rf[i + 1]^3 - rf[i]^3) for i in 1:n};
  final parameter Real Ga[n,n]=TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Functions.parabolicFluxMatrix(
      A, V, fill(1/n, n), true, false, false);
  final parameter Real Gb[n,n]=TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Functions.parabolicFluxMatrix(
      {A[n + 2 - i] for i in 1:n + 1}, {V[n + 1 - i] for i in 1:n}, fill(1/n, n), false, true, false);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=3,
    x={ball4.w.materials[1].T,ball5.w.materials[1].T,rod.materials[1].T},
    x_reference={300 + q0*R^2/20*(1/6 - c/20),300 + q0*R^2/20*(1/6 - c/20),400})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  assert(max(abs(Ga[i, j] - Gb[n + 1 - i, n + 1 - j]) for i in 1:n, j in 1:n) < 1e-9*max(abs(Ga)),
    "The matrix of a line differs from that of the mirrored line");
  connect(a_rod.port, rod.port_a1);
  connect(rod.port_b1, b_rod.port);
  connect(step.y, b_rod.T_ext);
  annotation (experiment(StopTime=1000, Tolerance=1e-08), Documentation(info="<html>
<p>The center temperature of a steady ball of four and of five volumes whose heat source falls toward the surface, against the exact value, and the axis temperature of a rod of four volumes after a step of its surface temperature. The first volume's state is at the axis or center, a face without area. A ball with that face at the other end must give the mirrored matrix.</p>
</html>"));
end ParabolicFlux_Axis;
