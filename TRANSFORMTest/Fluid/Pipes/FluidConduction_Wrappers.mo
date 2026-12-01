within TRANSFORMTest.Fluid.Pipes;
model FluidConduction_Wrappers "Decay of a temperature step in closed pipes with a wall, with two walls and with a wall and insulation"
  extends TRANSFORM.Icons.Example;
  package Medium = TRANSFORM.Media.Fluids.Sodium.ConstantPropertyLiquidSodium;
  package Wall = TRANSFORM.Media.Solids.SS316;
  parameter SI.Temperature T_hot=600;
  parameter SI.Temperature T_cold=500;
  parameter SI.AbsolutePressure p=1e5;
  parameter SI.Length dimension=0.1;
  parameter SI.Length length=0.3;
  parameter SI.ThermalConductivity k_add=30 "Added conductivity";
  parameter SI.Temperature Ts_start[4]={T_hot,T_hot,T_cold,T_cold};
  final parameter Real shape[4]={cos(Modelica.Constants.pi*(i - 0.5)/4) for i in 1:4} "Temperature shape of the slowest mode";
  final parameter SI.Frequency rate=(Medium.lambda_const + k_add)/(Medium.d_const*Medium.cv_const)*2*(1 - cos(Modelica.Constants.pi/4))/(length/4)^2
    "Decay rate of the slowest mode";
  Real amplitude_withWall=pipe_withWall.pipe.mediums.T*shape/(Ts_start*shape);
  Real amplitude_withWallx2=pipe_withWallx2.pipe.mediums.T*shape/(Ts_start*shape);
  Real amplitude_withWallAndInsulation=pipe_withWallAndInsulation.pipe.mediums.T*shape/(Ts_start*shape);
  TRANSFORM.Fluid.Pipes.GenericPipe_withWall pipe_withWall(
    redeclare package Medium = Medium,
    redeclare package Material = Wall,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.Pipe_Wall.StraightPipe(dimension=dimension,length=length,nV=4,nR=2,th_wall=0.003),
    redeclare model FlowModel = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.Nominal_Linear(dp_nominal=10,m_flow_nominal=0.1),
    redeclare model HeatTransfer = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas(alpha0=0),
    redeclare model FluidConduction = TRANSFORM.Fluid.ClosureRelations.FluidConduction.Models.DistributedVolume_1D.Conduction(k_add=fill(k_add, 4)),
    exposeState_a=false,
    exposeState_b=true,
    p_a_start=p,
    p_b_start=p,
    Ts_start=Ts_start,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    energyDynamics_wall=Modelica.Fluid.Types.Dynamics.FixedInitial,
    T_a1_start=T_cold);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT boundary1(redeclare package Medium = Medium,p=p,T=T_cold,nPorts=1);
  TRANSFORM.Fluid.Pipes.GenericPipe_withWallx2 pipe_withWallx2(
    redeclare package Medium = Medium,
    redeclare package Material = Wall,
    redeclare package Material_2 = TRANSFORM.Media.Solids.FiberGlassGeneric,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.Pipe_Wallx2.StraightPipe(dimension=dimension,length=length,nV=4,nR=2,nR_2=2,th_wall=0.003,th_wall_2=0.01),
    redeclare model FlowModel = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.Nominal_Linear(dp_nominal=10,m_flow_nominal=0.1),
    redeclare model HeatTransfer = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas(alpha0=0),
    redeclare model FluidConduction = TRANSFORM.Fluid.ClosureRelations.FluidConduction.Models.DistributedVolume_1D.Conduction(k_add=fill(k_add, 4)),
    exposeState_a=false,
    exposeState_b=true,
    p_a_start=p,
    p_b_start=p,
    Ts_start=Ts_start,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    energyDynamics_wall=Modelica.Fluid.Types.Dynamics.FixedInitial,
    T_a1_start=T_cold);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT boundary2(redeclare package Medium = Medium,p=p,T=T_cold,nPorts=1);
  TRANSFORM.Fluid.Pipes.GenericPipe_withWallAndInsulation pipe_withWallAndInsulation(
    redeclare package Medium = Medium,
    redeclare package Material_wall = Wall,
    redeclare package Material_insulation = TRANSFORM.Media.Solids.FiberGlassGeneric,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe(dimension=dimension,length=length,nV=4),
    redeclare model FlowModel = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.Nominal_Linear(dp_nominal=10,m_flow_nominal=0.1),
    redeclare model HeatTransfer = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas(alpha0=0),
    redeclare model FluidConduction = TRANSFORM.Fluid.ClosureRelations.FluidConduction.Models.DistributedVolume_1D.Conduction(k_add=fill(k_add, 4)),
    exposeState_a=false,
    exposeState_b=true,
    p_a_start=p,
    p_b_start=p,
    Ts_start=Ts_start,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    energyDynamics_wall=Modelica.Fluid.Types.Dynamics.FixedInitial,
    energyDynamics_insulation=Modelica.Fluid.Types.Dynamics.FixedInitial,
    ths_wall=fill(0.003, 4),
    ths_insulation=fill(0.01, 4),
    T_wall_start=T_cold);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT boundary3(redeclare package Medium = Medium,p=p,T=T_cold,nPorts=1);
  inner TRANSFORM.Fluid.SystemTF systemTF;
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=3,
    x={amplitude_withWall,amplitude_withWallx2,amplitude_withWallAndInsulation},
    x_reference=fill(exp(-rate*time), 3))
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(boundary1.ports[1], pipe_withWall.port_a);
  connect(boundary2.ports[1], pipe_withWallx2.port_a);
  connect(boundary3.ports[1], pipe_withWallAndInsulation.port_a);
  annotation (experiment(StopTime=200, Tolerance=1e-09), Documentation(info="<html>
<p>The fluid conduction reaches the pipe inside the three wrappers. No heat passes to the walls, so the slowest mode of the fluid temperatures, over its start value, decays as <code>exp(-rate*time)</code>.</p>
</html>"));
end FluidConduction_Wrappers;
