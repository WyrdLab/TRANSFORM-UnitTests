within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model ParabolicFlux_Heated "Uniformly heated rod and shell; seven parallel walls; heat through the side ports"
  extends TRANSFORM.Icons.Example;
  package Mat=TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_8000_cp_500;
  package Geo=TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  package BC=TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat;
  import Modelica.Constants.pi;
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_1D rod(
    exposeState_a1=false,
    exposeState_b1=false,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    T_a1_start=400,
    T_b1_start=300,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_1D_r(nR=3,r_inner=0,r_outer=0.05,length_z=1),
    redeclare model ConductionModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.ParabolicFlux,
    nParallel=1,
    redeclare model InternalHeatModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.VolumetricHeatGeneration(q_ppp=1e6));
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_1D shell(
    exposeState_a1=false,
    exposeState_b1=false,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    T_a1_start=400,
    T_b1_start=300,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_1D_r(nR=3,r_inner=1,r_outer=4.75,length_z=1),
    redeclare model ConductionModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.ParabolicFlux,
    nParallel=7,
    redeclare model InternalHeatModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.VolumetricHeatGeneration(q_ppp=q));
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_1D side(
    exposeState_a1=false,
    exposeState_b1=false,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    T_a1_start=300,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_1D_r(nR=3,r_inner=0,r_outer=0.05,length_z=1),
    redeclare model ConductionModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.ParabolicFlux);
  BC.Adiabatic ar, as_;
  BC.Temperature br(T=300), bs(T=300), ash(T=400), bsh(T=300);
  BC.HeatFlow hf[3](Q_flow={1e6*pi*(0.05/3)^2*(i^2 - (i - 1)^2) for i in 1:3});
  parameter Real q=500 "Heat generated per unit volume in each wall";
  Real Qs_exact=7*2*pi*(q/2 - (20*(300 - 400) + q*(4.75^2 - 1)/4)/log(4.75)) "Heat flow at the inner face of the shell, all walls";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=4,
    x={rod.port_a1.T,side.port_a1.T,shell.port_a1.Q_flow,rod.port_b1.Q_flow},
    x_reference={300 + 1e6*0.05^2/4/20,300 + 1e6*0.05^2/4/20,Qs_exact,-1e6*pi*0.05^2})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(ar.port, rod.port_a1);
  connect(rod.port_b1, br.port);
  connect(as_.port, side.port_a1);
  connect(side.port_b1, bs.port);
  connect(hf.port, side.port_external);
  connect(ash.port, shell.port_a1);
  connect(shell.port_b1, bsh.port);
  annotation (experiment(StopTime=1), Documentation(info="<html>
<p>A uniformly heated rod has the exact axis temperature with three volumes, also when the heat comes through the side ports; the heat flow into a heated thick shell of seven parallel walls is exact.</p>
</html>"));
end ParabolicFlux_Heated;
