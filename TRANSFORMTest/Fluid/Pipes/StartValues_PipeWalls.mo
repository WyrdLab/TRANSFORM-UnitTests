within TRANSFORMTest.Fluid.Pipes;
model StartValues_PipeWalls "Heated pipe walls with start values given for the radial direction only"
  extends TRANSFORM.Icons.Example;
  import Modelica.Fluid.Types.Dynamics;
  package Medium = TRANSFORM.Media.Fluids.Sodium.ConstantPropertyLiquidSodium (extraPropertiesNames={"Tritium"}, C_nominal={1e-3});
  package Mat = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_8000_cp_500;
  package DM = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_2;
  package Geo = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D;
  parameter Real q(unit="W/m3")=2e6 "Heat source of the walls, 0.5 K/s";
  TRANSFORM.Fluid.Pipes.GenericPipe_wWall_wTraceMass pipe(
    redeclare package Medium = Medium,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Pipe_Wall.StraightPipe (dimension=0.1, length=0.6, nV=3, nR=2, th_wall=0.01),
    redeclare model HeatTransfer = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas (alpha0=0),
    redeclare model InternalHeatModel_wall = DM.VolumetricHeatGeneration (q_ppp=q),
    redeclare model InternalMassModel_wall = DM.VolumetricMassGeneration (n_ppp={0.02}),
    p_a_start=1e5,
    T_a_start=500,
    energyDynamics=Dynamics.FixedInitial,
    energyDynamics_wall=Dynamics.FixedInitial,
    T_a1_start=600,
    C_a1_start_wall={3});
  TRANSFORM.Fluid.Pipes.GenericPipe_withWall pipe1(
    redeclare package Medium = Medium,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Pipe_Wall.StraightPipe (dimension=0.1, length=0.6, nV=3, nR=2, th_wall=0.01),
    redeclare model HeatTransfer = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas (alpha0=0),
    redeclare model InternalHeatModel_wall = DM.VolumetricHeatGeneration (q_ppp=1.5*q),
    p_a_start=1e5,
    T_a_start=500,
    energyDynamics=Dynamics.FixedInitial,
    energyDynamics_wall=Dynamics.FixedInitial,
    T_a1_start=700);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT boundary(redeclare package Medium = Medium, p=1e5, T=500, nPorts=2);
  inner TRANSFORM.Fluid.SystemTF systemTF;
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={sum(pipe.wall.materials.T)/6,sum(pipe.wall.Cs)/6,sum(pipe1.wall.materials.T)/6})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(boundary.ports[1], pipe.port_a);
  connect(boundary.ports[2], pipe1.port_a);
  annotation (experiment(StopTime=100, Interval=1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the start values of the walls of <code>GenericPipe_wWall_wTraceMass</code> and <code>GenericPipe_withWall</code> when only those of the inner face are given: the
whole wall starts there. Nothing passes from the wall to the fluid, and the sources in the wall are the same everywhere, so it rises at a constant rate.</p>
<p>x[1], x[2]: mean temperature and mean concentration of the wall of a pipe with a trace substance. x[3]: mean temperature of the wall of a pipe without one.</p>
<p>Status: validated (reference: the given values and constant rates, by hand).</p>
</html>"));
end StartValues_PipeWalls;
