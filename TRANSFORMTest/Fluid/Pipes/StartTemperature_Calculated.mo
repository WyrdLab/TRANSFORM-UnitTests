within TRANSFORMTest.Fluid.Pipes;
model StartTemperature_Calculated
  "Pipes and a volume that start at a temperature calculated from the saturation temperature"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  inner TRANSFORM.Fluid.SystemTF systemTF(energyDynamics=TRANSFORM.Types.Dynamics.FixedInitial) annotation (Placement(transformation(extent={{70,70},{90,90}})));
  parameter SI.Pressure p[2]={3.01e6,1.2e6} "Pressures of the two lines";
  parameter SI.Temperature T_start[2]={Medium.saturationTemperature(p[1]) - 62.2,Medium.saturationTemperature(p[2]) - 35.5} "Start temperatures";
  parameter SI.MassFlowRate m_flow[2]={0.4,0.3*T_start[2]/400} "Mass flow rates";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source[2](redeclare each package Medium = Medium, m_flow=m_flow, T=T_start + {15,-10}, each nPorts=1)
    annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_withWall pipe_wall(
    redeclare package Medium = Medium,
    redeclare package Material = TRANSFORM.Media.Solids.SS316,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.Pipe_Wall.StraightPipe (
        dimension=0.05, length=2, nV=4, nR=3, th_wall=0.004),
    p_a_start=p[1],
    T_a_start=T_start[1],
    T_a1_start=T_start[1] - 6,
    T_a2_start=T_start[1] - 6,
    m_flow_a_start=m_flow[1]) annotation (Placement(transformation(extent={{-10,20},{10,40}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volume(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.01),
    p_start=p[2],
    T_start=T_start[2]) annotation (Placement(transformation(extent={{-40,-40},{-20,-20}})));
  TRANSFORM.Fluid.Pipes.GenericPipe pipe(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        dimension=0.05, length=2, nV=3),
    p_a_start=p[2],
    T_a_start=T_start[2],
    m_flow_a_start=m_flow[2]) annotation (Placement(transformation(extent={{0,-40},{20,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink[2](redeclare each package Medium = Medium, p=p, T=T_start, each nPorts=1)
    annotation (Placement(transformation(extent={{80,-10},{60,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={pipe_wall.pipe.mediums[4].T,sum(pipe_wall.wall.materials.T)/12,volume.medium.T,pipe.mediums[3].T})
    annotation (Placement(transformation(extent={{80,-90},{100,-70}})));
equation
  connect(source[1].ports[1], pipe_wall.port_a);
  connect(pipe_wall.port_b, sink[1].ports[1]);
  connect(source[2].ports[1], volume.port_a);
  connect(volume.port_b, pipe.port_a);
  connect(pipe.port_b, sink[2].ports[1]);
  annotation (experiment(StopTime=600, Interval=2, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of start temperatures that a function calculates, with the boundaries of this library: a pipe with a wall at 30.1 bar starts 62.2 K below the saturation temperature and receives water that is 15 K warmer;
a volume and a pipe at 12 bar start 35.5 K below it and receive water that is 10 K colder.
The wall starts 6 K colder than the water in it.</p>
<p>x[1]: water at the outlet of the pipe with a wall. x[2]: mean temperature of its wall. x[3]: water in the volume. x[4]: water at the outlet of the second pipe.</p>
<p>Status: validated (reference: IAPWS-IF97 saturation temperature less 62.2 and 35.5 K at the start, the temperature of the arriving water at the end; the volume in between by hand as a stirred tank).</p>
</html>"));
end StartTemperature_Calculated;
