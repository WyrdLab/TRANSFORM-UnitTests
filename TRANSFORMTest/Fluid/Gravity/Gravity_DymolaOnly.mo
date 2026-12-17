within TRANSFORMTest.Fluid.Gravity;
model Gravity_DymolaOnly
  "Transport delay pipe and Condenser2 under the gravity of systemTF"
  extends TRANSFORM.Icons.Example;
  // Apart from the other components because OpenModelica neither translates TransportDelayPipe nor finds a
  // start for Condenser2. One second is enough: the coolant of Condenser2 leaves the range of the medium after a
  // few seconds.
  import Modelica.Fluid.Types.Dynamics;
  package Water = Modelica.Media.Water.StandardWater;
  package Medium = TRANSFORM.Media.Fluids.DOWTHERM.LinearDOWTHERM_A_95C;
  parameter SI.Acceleration g_start=1.62 "Gravity at the start, that of the moon";
  parameter SI.Time t_end=1 "End of the run";
  SI.Acceleration g=g_start*(1 + time/t_end) "Gravity during the run, doubled at the end";
  inner TRANSFORM.Fluid.SystemTF systemTF(g_n_start=g_start, g_n=g)
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  parameter SI.Length h=2 "Height of the pipe";
  parameter SI.Temperature T=368.15;
  parameter SI.Pressure p=1e5;
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(redeclare package Medium = Medium, m_flow=0.1, T=T, nPorts=1)
    annotation (Placement(transformation(extent={{-60,30},{-40,50}})));
  TRANSFORM.Fluid.Pipes.TransportDelayPipe pipe(redeclare package Medium = Medium, crossArea=0.01, length=h, dheight=h)
    annotation (Placement(transformation(extent={{-10,30},{10,50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(redeclare package Medium = Medium, p=p, T=T, nPorts=1)
    annotation (Placement(transformation(extent={{60,30},{40,50}})));
  TRANSFORM.Fluid.Volumes.Condenser2 condenser2(
    redeclare package Medium = Water,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.withInternals.Cylinder_wInternalPipe (
        orientation="Horizontal", length=5, r_inner=1.5, nTubes=1800, r_tube_inner=0.008, th_tube=0.002, th_wall=0.001),
    energyDynamics=Dynamics.FixedInitial,
    use_T_start=false,
    level_start=0.5,
    alphaInt_WExt=1000,
    p_start=1e4,
    p_start_coolant=101325,
    T_start_wall=300,
    T_start_coolant=290) annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h steam(redeclare package Medium = Water, m_flow=3, h=2.5e6, nPorts=1)
    "Keeps the shell warmer than the coolant"
    annotation (Placement(transformation(extent={{-60,-30},{-40,-10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h coolant(redeclare package Medium = Water, m_flow=30, h=5e4, nPorts=1)
    annotation (Placement(transformation(extent={{60,-50},{40,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph coolantSink(redeclare package Medium = Water, p=101325, h=1e5, nPorts=1)
    annotation (Placement(transformation(extent={{60,-90},{40,-70}})));
  final parameter SI.Density rho=Medium.density(Medium.setState_pTX(p, T)) "Density of the liquid";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={(pipe.port_a.p - pipe.port_b.p - pipe.dp_f)/(rho*g*h) - 1,
      (condenser2.portFluidDrain.p - condenser2.medium.p)/(Water.bubbleDensity(Water.setSat_p(condenser2.medium.p))*g*condenser2.level) - 1})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source.ports[1], pipe.port_a) annotation (Line(points={{-40,40},{-10,40}}, color={0,127,255}));
  connect(pipe.port_b, sink.ports[1]) annotation (Line(points={{10,40},{40,40}}, color={0,127,255}));
  connect(steam.ports[1], condenser2.portSteamFeed) annotation (Line(points={{-40,-20},{-7,-20},{-7,-33}}, color={0,127,255}));
  connect(coolant.ports[1], condenser2.portCoolant_a) annotation (Line(points={{40,-40},{26,-40},{26,-38},{10,-38}}, color={0,127,255}));
  connect(condenser2.portCoolant_b, coolantSink.ports[1]) annotation (Line(points={{10,-44},{26,-44},{26,-80},{40,-80}}, color={0,127,255}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: <code>TRANSFORM.Fluid.Pipes.TransportDelayPipe</code> and <code>TRANSFORM.Fluid.Volumes.Condenser2</code> take gravity from <code>TRANSFORM.Fluid.SystemTF</code>, also when it changes in time.</p>
</html>"));
end Gravity_DymolaOnly;
