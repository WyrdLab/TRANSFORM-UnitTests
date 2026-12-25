within TRANSFORMTest.Fluid.Pipes;
model WallRadius_UnequalVolumes
  "Pipe walls around volumes of unequal length and with a thickness given per node"
  extends TRANSFORM.Icons.Example;
  import G = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  replaceable model HeatTransfer =
      TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas (alpha0=1e4);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source[2](
    redeclare each package Medium = Medium,
    each m_flow=1,
    each T=300,
    each nPorts=1)
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink[2](
    redeclare each package Medium = Medium,
    each p=2e5,
    each T=300,
    each nPorts=1)
    annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature outside[2,2](each T=350)
    annotation (Placement(transformation(extent={{-40,40},{-20,60}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_withWall oneWall(
    redeclare package Medium = Medium,
    redeclare package Material = TRANSFORM.Media.Solids.CustomSolids.Lambda_1_d_7990_cp_500,
    redeclare model Geometry = G.Pipe_Wall.GenericPipe (
        nV=2,
        nR=4,
        nSurfaces=2,
        dimensions={0.02,0.02},
        dlengths={1,3},
        surfaceAreas=[0.02*Modelica.Constants.pi,0.05; 0.06*Modelica.Constants.pi,0.15],
        ths_wall={0.002,0.002}),
    redeclare model HeatTransfer = HeatTransfer,
    use_HeatTransferOuter=true,
    p_a_start=2e5,
    p_b_start=2e5,
    T_a_start=300,
    T_a1_start=350,
    T_a2_start=350,
    m_flow_a_start=1,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    energyDynamics_wall=Modelica.Fluid.Types.Dynamics.FixedInitial)
    "Volumes of 1 and 3 m, bore of 20 mm, a second transfer surface inside"
    annotation (Placement(transformation(extent={{-10,20},{10,40}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_withWallx2 twoWalls(
    redeclare package Medium = Medium,
    redeclare package Material = TRANSFORM.Media.Solids.CustomSolids.Lambda_1_d_7990_cp_500,
    redeclare package Material_2 = TRANSFORM.Media.Solids.CustomSolids.Lambda_0_5_d_7990_cp_500,
    redeclare model Geometry = G.Pipe_Wallx2.StraightPipe (
        nV=2,
        nR=2,
        nR_2=4,
        dimension=0.02,
        length=2,
        dr={0.0005,0.0015},
        dr_2={0.001,0.001,0.001,0.002}),
    redeclare model HeatTransfer = HeatTransfer,
    use_HeatTransferOuter=true,
    p_a_start=2e5,
    p_b_start=2e5,
    T_a_start=300,
    T_a1_start=350,
    T_a2_start=350,
    m_flow_a_start=1,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    energyDynamics_wall=Modelica.Fluid.Types.Dynamics.FixedInitial)
    "Walls of 2 and 5 mm, given by the thickness of their nodes alone"
    annotation (Placement(transformation(extent={{-10,-40},{10,-20}})));
  G.Pipe_Wallx2.GenericPipe geometry(
    nV=3,
    nSurfaces=2,
    dimensions={0.02,0.02,0.02},
    dlengths={4,1,1},
    surfaceAreas=[0.04*Modelica.Constants.pi,0.04*Modelica.Constants.pi; 0.01*Modelica.Constants.pi,0.01*Modelica.Constants.pi;
        0.01*Modelica.Constants.pi,0.01*Modelica.Constants.pi])
    "Shape only, the first volume the longest, the circumference split over two transfer surfaces";
  G.Pipe_Wall.GenericPipe geometry_oneWall(
    nV=2,
    nSurfaces=2,
    dimensions={0.02,0.04},
    dlengths={2,2},
    surfaceAreas=[0.02*Modelica.Constants.pi,0.02*Modelica.Constants.pi; 0.04*Modelica.Constants.pi,0.04*Modelica.Constants.pi])
    "Shape only, bore of 20 and 40 mm, the circumference split over two transfer surfaces";
  G.Pipe_Wall.StraightPipe straight(
    nV=2,
    nR=2,
    dimension=0.02,
    dr={0.0005,0.0015}) "Shape only, wall given by the thickness of its nodes alone";
  SI.Volume V_oneWall=sum(oneWall.wall.geometry.Vs) "Volume of the wall";
  SI.Volume V_outerWall=sum(twoWalls.wall_2.geometry.Vs) "Volume of the outer wall";
  SI.HeatFlowRate Q_oneWall=sum(oneWall.heatPorts.Q_flow) "Heat from outside";
  SI.HeatFlowRate Q_twoWalls=sum(twoWalls.heatPorts.Q_flow) "Heat from outside";
  SI.Length th_total=straight.ths_wall[1] + twoWalls.geometry.ths_wall[1] + twoWalls.geometry.ths_wall_2[1]
    "Sum of the wall thicknesses that follow from the nodes";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={oneWall.geometry.r_inner,V_oneWall,Q_oneWall,V_outerWall,Q_twoWalls,geometry.r_inner,
        oneWall.wall.geometry.r_outer,geometry_oneWall.r_inner,th_total})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source[1].ports[1], oneWall.port_a);
  connect(oneWall.port_b, sink[1].ports[1]);
  connect(source[2].ports[1], twoWalls.port_a);
  connect(twoWalls.port_b, sink[2].ports[1]);
  connect(outside[1, :].port, oneWall.heatPorts);
  connect(outside[2, :].port, twoWalls.heatPorts);
  annotation (experiment(StopTime=2000, Interval=20, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the wall geometries <code>Pipe_Wall.GenericPipe</code>, <code>Pipe_Wallx2.GenericPipe</code> and
<code>StraightPipe</code> of both packages. Water at 300 K, 1 kg/s, in pipes of 20 mm; the outside is at 350 K.</p>
<p>x[1]: inner radius of the wall around volumes of 1 and 3 m, with a second transfer surface inside the pipe. x[2], x[3]: volume of this wall of 2 mm and
the heat through it. x[4], x[5]: volume of the outer of two walls, 5 mm around 2 mm, and the heat through both, their thickness given by
<code>dr</code> and <code>dr_2</code> alone. x[6]: inner radius around volumes of 4, 1 and 1 m whose circumference is split over two transfer
surfaces. x[7]: outer radius of the wall of x[1]. x[8]: inner radius around a bore of 20 and then 40 mm with a split circumference. x[9]: sum
of the thicknesses of three walls of 2, 2 and 5 mm that are given by their nodes.</p>
<p>Status: validated (reference: volumes of the rings, and at the end the steady heat through round walls, by hand).</p>
</html>"));
end WallRadius_UnequalVolumes;
