within TRANSFORMTest.Fluid.Pipes;
model nParallel_SourcesAndWalls "Pipes with nParallel above 1: generation in the fluid, insulated wall, contact between two walls"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater(extraPropertiesNames={"Trace"}, C_nominal={1});
  package Water = Modelica.Media.Water.StandardWater;
  package Pipe1D = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D;
  parameter Real N = 4 "Pipes in parallel";
  parameter Real q_ppp = 1e8 "Heat generation per unit volume [W/m3]";
  parameter Real mC_ppp = 1 "Trace generation per unit volume [1/(m3.s)]";
  parameter Real m_flow = 0.1 "Mass flow rate of one pipe with generation [kg/s]";
  final parameter Real V = Modelica.Constants.pi/4*0.01^2*1 "Volume of one pipe with generation [m3]";
  // Generation per unit volume in N pipes; the outlet must have h_in + q_ppp*V/m_flow and mC_ppp*V/m_flow.
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipeGen(redeclare package Medium = Medium, nParallel=N,
    m_flow_a_start=N*m_flow, energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    traceDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    redeclare model Geometry = Pipe1D.StraightPipe(nV=2, dimension=0.01, length=1),
    redeclare model InternalHeatGen =
      TRANSFORM.Fluid.ClosureRelations.InternalVolumeHeatGeneration.Models.DistributedVolume_1D.VolumetricHeatGeneration(q_ppp=q_ppp),
    redeclare model InternalTraceGen =
      TRANSFORM.Fluid.ClosureRelations.InternalTraceGeneration.Models.DistributedVolume_Trace_1D.VolumetricTraceGeneration(mC_ppp={mC_ppp}));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h sourceGen(redeclare package Medium = Medium, nPorts=1,
    m_flow=N*m_flow, h=1e5, C={0});
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph sinkGen(redeclare package Medium = Medium, nPorts=1, p=1e5, h=1e5);
  // Insulated pipe losing heat to the ambient: one pipe, and N pipes with N times the flow.
  TRANSFORM.Fluid.Pipes.GenericPipe_withWallAndInsulation insulated_1(redeclare package Medium = Water, nParallel=1,
    m_flow_a_start=0.01, energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    energyDynamics_wall=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    energyDynamics_insulation=Modelica.Fluid.Types.Dynamics.SteadyStateInitial, T_a_start=360, T_wall_start=340,
    redeclare model Geometry = Pipe1D.StraightPipe(nV=2, dimension=0.02, length=20),
    ths_wall=fill(0.002, 2), ths_insulation=fill(0.01, 2), alphas_ambient=fill(10, 2), Ts_ambient=fill(293.15, 2));
  TRANSFORM.Fluid.Pipes.GenericPipe_withWallAndInsulation insulated_N(redeclare package Medium = Water, nParallel=N,
    m_flow_a_start=N*0.01, energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    energyDynamics_wall=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    energyDynamics_insulation=Modelica.Fluid.Types.Dynamics.SteadyStateInitial, T_a_start=360, T_wall_start=340,
    redeclare model Geometry = Pipe1D.StraightPipe(nV=2, dimension=0.02, length=20),
    ths_wall=fill(0.002, 2), ths_insulation=fill(0.01, 2), alphas_ambient=fill(10, 2), Ts_ambient=fill(293.15, 2));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T sourceIns_1(redeclare package Medium = Water, nPorts=1, m_flow=0.01, T=360);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T sourceIns_N(redeclare package Medium = Water, nPorts=1, m_flow=N*0.01, T=360);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sinkIns_1(redeclare package Medium = Water, nPorts=1, p=1e5, T=360);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sinkIns_N(redeclare package Medium = Water, nPorts=1, p=1e5, T=360);
  // Two walls with a contact resistance, outer face at 400 K: one pipe, and N pipes with N times the flow.
  TRANSFORM.Fluid.Pipes.GenericPipe_withWallx2 walls_1(redeclare package Medium = Water, nParallel=1, m_flow_a_start=0.05,
    redeclare package Material = TRANSFORM.Media.Solids.SS316, redeclare package Material_2 = TRANSFORM.Media.Solids.SS316,
    use_HeatTransferOuter=true, energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    energyDynamics_wall=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    redeclare model HeatTransfer =
      TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Nus_SinglePhase_2Region,
    redeclare model Geometry = Pipe1D.Pipe_Wallx2.StraightPipe(dimension=0.1, nV=1, nR=3, nR_2=3),
    Rc_pps={1e-3}, p_a_start=1e5, T_a_start=323.15);
  TRANSFORM.Fluid.Pipes.GenericPipe_withWallx2 walls_N(redeclare package Medium = Water, nParallel=N, m_flow_a_start=N*0.05,
    redeclare package Material = TRANSFORM.Media.Solids.SS316, redeclare package Material_2 = TRANSFORM.Media.Solids.SS316,
    use_HeatTransferOuter=true, energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    energyDynamics_wall=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    redeclare model HeatTransfer =
      TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Nus_SinglePhase_2Region,
    redeclare model Geometry = Pipe1D.Pipe_Wallx2.StraightPipe(dimension=0.1, nV=1, nR=3, nR_2=3),
    Rc_pps={1e-3}, p_a_start=1e5, T_a_start=323.15);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T sourceWalls_1(redeclare package Medium = Water, nPorts=1, m_flow=0.05, T=313.15);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T sourceWalls_N(redeclare package Medium = Water, nPorts=1, m_flow=N*0.05, T=313.15);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sinkWalls_1(redeclare package Medium = Water, nPorts=1, p=1e5, T=323.15);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sinkWalls_N(redeclare package Medium = Water, nPorts=1, p=1e5, T=323.15);
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature outer_1[1](each T=400), outer_N[1](each T=400);
  inner TRANSFORM.Fluid.System system;
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={
    (pipeGen.mediums[2].h - 1e5)/(q_ppp*V/m_flow) - 1,
    pipeGen.Cs[2, 1]/(mC_ppp*V/m_flow) - 1,
    insulated_N.pipe.mediums[2].T - insulated_1.pipe.mediums[2].T,
    (walls_N.contact[1].port_b.T - walls_N.contact[1].port_a.T) - (walls_1.contact[1].port_b.T - walls_1.contact[1].port_a.T)});
equation
  connect(sourceGen.ports[1], pipeGen.port_a);
  connect(pipeGen.port_b, sinkGen.ports[1]);
  connect(sourceIns_1.ports[1], insulated_1.port_a);
  connect(insulated_1.port_b, sinkIns_1.ports[1]);
  connect(sourceIns_N.ports[1], insulated_N.port_a);
  connect(insulated_N.port_b, sinkIns_N.ports[1]);
  connect(sourceWalls_1.ports[1], walls_1.port_a);
  connect(walls_1.port_b, sinkWalls_1.ports[1]);
  connect(outer_1.port, walls_1.heatPorts);
  connect(sourceWalls_N.ports[1], walls_N.port_a);
  connect(walls_N.port_b, sinkWalls_N.ports[1]);
  connect(outer_N.port, walls_N.heatPorts);
  annotation (experiment(StopTime=10, Interval=0.1, Tolerance=1e-6, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Pipes with <code>nParallel</code> = N must behave as N identical pipes in parallel
(<code>TRANSFORM.UsersGuide.nParallel</code>). Each tracked value is zero when they do:</p>
<ul>
<li><code>x[1]</code>, <code>x[2]</code>: heat and trace substance generated per unit volume in N pipes; the outlet's rise over q_ppp*V/m_flow and mC_ppp*V/m_flow of one pipe, minus 1.</li>
<li><code>x[3]</code>: outlet temperature of N insulated pipes losing heat to the ambient, minus that of one pipe.</li>
<li><code>x[4]</code>: temperature step across the contact between the two walls of N pipes, minus that of one pipe.</li>
</ul>
</html>"));
end nParallel_SourcesAndWalls;
