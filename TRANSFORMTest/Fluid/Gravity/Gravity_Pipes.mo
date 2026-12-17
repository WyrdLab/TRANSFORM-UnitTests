within TRANSFORMTest.Fluid.Gravity;
model Gravity_Pipes
  "Static head of closed vertical pipes under the gravity of systemTF"
  extends TRANSFORM.Icons.Example;
  // Six pipes, 10 m high, open at the bottom and closed at the top. The fluid is at rest but for the trickle that the changing pressure
  // pushes through its small compressibility, so the pressure difference between the two ends is
  // rho*g*dheight.
  package Medium = TRANSFORM.Media.Fluids.DOWTHERM.LinearDOWTHERM_A_95C;
  parameter SI.Acceleration g_start=1.62 "Gravity at the start, that of the moon";
  parameter SI.Time t_end=10 "End of the run";
  SI.Acceleration g=g_start*(1 + time/t_end) "Gravity during the run, doubled at the end";
  inner TRANSFORM.Fluid.SystemTF systemTF(g_n_start=g_start, g_n=g)
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  parameter SI.Length dheight=10 "Height of every pipe";
  parameter SI.Temperature T_start=368.15;
  TRANSFORM.Fluid.Pipes.GenericPipe pipe1(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        nV=2, dimension=0.1, length=dheight, dheight=dheight),
    exposeState_a=false,
    exposeState_b=true,
    p_a_start=2e5,
    p_b_start=2e5 - rho*g_start*dheight,
    T_a_start=T_start) annotation (Placement(transformation(extent={{-70,20},{-50,40}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe2(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        nV=2, dimension=0.1, length=dheight, dheight=dheight),
    exposeState_a=false,
    exposeState_b=true,
    p_a_start=2e5,
    p_b_start=2e5 - rho*g_start*dheight,
    T_a_start=T_start) annotation (Placement(transformation(extent={{-10,20},{10,40}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_withWall pipe3(
    redeclare package Medium = Medium,
    redeclare package Material = TRANSFORM.Media.Solids.SS316,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.Pipe_Wall.StraightPipe (
        nV=2, dimension=0.1, length=dheight, dheight=dheight),
    exposeState_a=false,
    exposeState_b=true,
    p_a_start=2e5,
    p_b_start=2e5 - rho*g_start*dheight,
    T_a1_start=T_start,
    T_a2_start=T_start,
    T_a_start=T_start) annotation (Placement(transformation(extent={{50,20},{70,40}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_withWallx2 pipe4(
    redeclare package Medium = Medium,
    redeclare package Material = TRANSFORM.Media.Solids.SS316,
    redeclare package Material_2 = TRANSFORM.Media.Solids.FiberGlassGeneric,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.Pipe_Wallx2.StraightPipe (
        nV=2, dimension=0.1, length=dheight, dheight=dheight),
    exposeState_a=false,
    exposeState_b=true,
    p_a_start=2e5,
    p_b_start=2e5 - rho*g_start*dheight,
    T_a1_start=T_start,
    T_a2_start=T_start,
    T_a_start=T_start) annotation (Placement(transformation(extent={{-70,-40},{-50,-20}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_withWallAndInsulation pipe5(
    redeclare package Medium = Medium,
    redeclare package Material_wall = TRANSFORM.Media.Solids.SS316,
    redeclare package Material_insulation = TRANSFORM.Media.Solids.FiberGlassGeneric,
    ths_wall=fill(0.003, 2),
    ths_insulation=fill(0.01, 2),
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        nV=2, dimension=0.1, length=dheight, dheight=dheight),
    exposeState_a=false,
    exposeState_b=true,
    p_a_start=2e5,
    p_b_start=2e5 - rho*g_start*dheight,
    T_wall_start=T_start,
    T_insulation_start=T_start,
    T_a_start=T_start) annotation (Placement(transformation(extent={{-10,-40},{10,-20}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_wWall_wTraceMass pipe6(
    redeclare package Medium = Medium,
    redeclare package Material = TRANSFORM.Media.Solids.SS316,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.Pipe_Wall.StraightPipe (
        nV=2, dimension=0.1, length=dheight, dheight=dheight),
    exposeState_a=false,
    exposeState_b=true,
    p_a_start=2e5,
    p_b_start=2e5 - rho*g_start*dheight,
    T_a1_start=T_start,
    T_a2_start=T_start,
    T_a_start=T_start) annotation (Placement(transformation(extent={{50,-40},{70,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT bottom(redeclare package Medium = Medium, p=2e5, T=T_start, nPorts=6)
    annotation (Placement(transformation(extent={{-100,-10},{-80,10}})));
  final parameter SI.Density rho=Medium.density(Medium.setState_pTX(2e5, T_start)) "Density of the fluid";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={(pipe1.port_a.p - pipe1.port_b.p)/(rho*g*dheight) - 1,
      (pipe2.port_a.p - pipe2.port_b.p)/(rho*g*dheight) - 1,
      (pipe3.port_a.p - pipe3.port_b.p)/(rho*g*dheight) - 1,
      (pipe4.port_a.p - pipe4.port_b.p)/(rho*g*dheight) - 1,
      (pipe5.port_a.p - pipe5.port_b.p)/(rho*g*dheight) - 1,
      (pipe6.port_a.p - pipe6.port_b.p)/(rho*g*dheight) - 1})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(bottom.ports[1], pipe1.port_a) annotation (Line(points={{-80,0},{-76,0},{-76,30},{-70,30}}, color={0,127,255}));
  connect(bottom.ports[2], pipe2.port_a) annotation (Line(points={{-80,0},{-76,0},{-76,10},{-20,10},{-20,30},{-10,30}}, color={0,127,255}));
  connect(bottom.ports[3], pipe3.port_a) annotation (Line(points={{-80,0},{-76,0},{-76,6},{40,6},{40,30},{50,30}}, color={0,127,255}));
  connect(bottom.ports[4], pipe4.port_a) annotation (Line(points={{-80,0},{-76,0},{-76,-30},{-70,-30}}, color={0,127,255}));
  connect(bottom.ports[5], pipe5.port_a) annotation (Line(points={{-80,0},{-76,0},{-76,-10},{-20,-10},{-20,-30},{-10,-30}}, color={0,127,255}));
  connect(bottom.ports[6], pipe6.port_a) annotation (Line(points={{-80,0},{-76,0},{-76,-6},{40,-6},{40,-30},{50,-30}}, color={0,127,255}));
  annotation (experiment(StopTime=10, Interval=0.1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: every <code>GenericPipe</code> model takes gravity from <code>TRANSFORM.Fluid.SystemTF</code>, also when it changes in time.</p>
</html>"));
end Gravity_Pipes;
