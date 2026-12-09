within TRANSFORMTest.Fluid.Pipes;
model SideFluidPorts_Wrappers "Warm water injected into volume 2 of pipes with a wall and insulation and with two walls"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.WaterIF97_pT;
  package Wall = TRANSFORM.Media.Solids.SS316;
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T main1(redeclare package Medium = Medium,m_flow=1,T=300,nPorts=1), main2(redeclare package Medium = Medium,m_flow=1,T=300,nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T side1(redeclare package Medium = Medium,use_m_flow_in=true,T=350,nPorts=1), side2(redeclare package Medium = Medium,use_m_flow_in=true,T=350,nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT out1(redeclare package Medium = Medium,p=1e5,T=300,nPorts=1), out2(redeclare package Medium = Medium,p=1e5,T=300,nPorts=1);
  Modelica.Blocks.Sources.Ramp ramp(height=0.5,duration=10,startTime=10);
  TRANSFORM.Fluid.Pipes.GenericPipe_withWallx2 pipe1(
    iVs={2},
    redeclare package Medium = Medium,
    redeclare package Material = Wall,
    redeclare package Material_2 = TRANSFORM.Media.Solids.FiberGlassGeneric,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.Pipe_Wallx2.StraightPipe(dimension=0.05,length=5,nV=5,nR=2,nR_2=2,th_wall=0.003,th_wall_2=0.01),
    p_a_start=1.01e5,
    p_b_start=1e5,
    T_a_start=300,
    m_flow_a_start=1,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    energyDynamics_wall=Modelica.Fluid.Types.Dynamics.FixedInitial,
    T_a1_start=300);
  TRANSFORM.Fluid.Pipes.GenericPipe_withWallAndInsulation pipe2(
    iVs={2},
    redeclare package Medium = Medium,
    redeclare package Material_wall = Wall,
    redeclare package Material_insulation = TRANSFORM.Media.Solids.FiberGlassGeneric,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe(dimension=0.05,length=5,nV=5),
    ths_wall=fill(0.003, 5),
    ths_insulation=fill(0.01, 5),
    p_a_start=1.01e5,
    p_b_start=1e5,
    T_a_start=300,
    m_flow_a_start=1,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    energyDynamics_wall=Modelica.Fluid.Types.Dynamics.FixedInitial,
    energyDynamics_insulation=Modelica.Fluid.Types.Dynamics.FixedInitial,
    T_wall_start=300);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=4,
    x={pipe1.pipe.mediums[5].T,pipe1.pipe.m_flows[6],pipe2.pipe.mediums[5].T,pipe2.pipe.m_flows[6]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(main1.ports[1], pipe1.port_a);
  connect(main2.ports[1], pipe2.port_a);
  connect(pipe1.port_b, out1.ports[1]);
  connect(pipe2.port_b, out2.ports[1]);
  connect(ramp.y, side1.m_flow_in);
  connect(ramp.y, side2.m_flow_in);
  connect(side1.ports[1], pipe1.fluidPorts[1]);
  connect(side2.ports[1], pipe2.fluidPorts[1]);
  annotation (experiment(StopTime=100, Tolerance=1e-08), Documentation(info="<html>
<p>Side ports reach the pipe inside the two wrappers.</p>
</html>"));
end SideFluidPorts_Wrappers;
