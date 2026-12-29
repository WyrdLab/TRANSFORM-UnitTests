within TRANSFORMTest.Fluid.Pipes;
model StartTemperature_WallBesidePipe "A pipe does not change the start temperature of the solid at its heat port"
  extends TRANSFORM.Icons.Example;
  package Water = Modelica.Media.Water.StandardWater;
  model Body "A solid inside another component"
    TRANSFORM.HeatAndMassTransfer.Interfaces.HeatPort_State port "Surface";
    TRANSFORM.HeatAndMassTransfer.Volumes.UnitVolume solid(V=0.01, d=8000, cp=500, T_start=500) "Solid, its start value is a guess";
  equation
    connect(solid.port, port);
  end Body;
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T inlet[3](redeclare each package Medium = Water, each m_flow=1, each T=350, each nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet[3](redeclare each package Medium = Water, each p=1e5, each T=350, each nPorts=1);
  TRANSFORM.Fluid.Pipes.GenericPipe pipe(
    redeclare package Medium = Water, p_a_start=2e5, T_a_start=360, m_flow_a_start=1, use_HeatTransfer=true,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (dimension=0.05, length=5, nV=1),
    redeclare model HeatTransfer = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D.Alphas (alpha0=1000)) "Pipe with one heat port for each volume";
  Body body "Solid at the first pipe";
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe_surfaces(
    redeclare package Medium = Water, p_a_start=2e5, T_a_start=360, m_flow_a_start=1, use_HeatTransfer=true,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (dimension=0.05, length=5, nV=1),
    redeclare model HeatTransfer = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas (alpha0=1000)) "Pipe with several heat ports for each volume";
  Body body_surfaces "Solid at the second pipe";
  TRANSFORM.Fluid.Pipes.GenericPipe_withWall pipe_wall(
    redeclare package Medium = Water, redeclare package Material = TRANSFORM.Media.Solids.SS304,
    p_a_start=2e5, T_a_start=360, m_flow_a_start=1, T_a1_start=500, T_b1_start=500,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.Pipe_Wall.StraightPipe (dimension=0.05, length=5, nV=2, nR=3, th_wall=0.01),
    redeclare model HeatTransfer = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas (alpha0=1000)) "Pipe with a wall of three layers";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={body.solid.T,body_surfaces.solid.T,pipe_wall.wall.materials[1, 1].T,pipe.mediums[1].T}) "Temperatures of the solids and of the water"
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(inlet[1].ports[1], pipe.port_a);
  connect(pipe.port_b, outlet[1].ports[1]);
  connect(inlet[2].ports[1], pipe_surfaces.port_a);
  connect(pipe_surfaces.port_b, outlet[2].ports[1]);
  connect(inlet[3].ports[1], pipe_wall.port_a);
  connect(pipe_wall.port_b, outlet[3].ports[1]);
  connect(body.port, pipe.heatPorts[1]);
  connect(body_surfaces.port, pipe_surfaces.heatPorts[1, 1]);
  annotation (
    experiment(StopTime=20, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Solids of 500 K at pipes with water of 360 K. The surface of each solid has the temperature of the solid, so that a start value of the pipe for its wall would replace that of the solid.</p>
<ul>
<li>x[1]: solid at the heat port of <code>GenericPipe</code>, 500 K at the start.</li>
<li>x[2]: solid at the heat port of <code>GenericPipe_MultiTransferSurface</code>, 500 K at the start.</li>
<li>x[3]: inner layer of the wall in <code>GenericPipe_withWall</code>, 500 K at the start.</li>
<li>x[4]: water in the first pipe, 360 K at the start.</li>
</ul>
<p>Status: validated (reference: the start temperatures at time 0; regression-locked afterwards).</p>
</html>"));
end StartTemperature_WallBesidePipe;
