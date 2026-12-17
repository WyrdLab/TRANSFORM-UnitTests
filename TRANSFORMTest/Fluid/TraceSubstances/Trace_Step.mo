within TRANSFORMTest.Fluid.TraceSubstances;
model Trace_Step
  "A step of a small concentration through three volumes against the exact answer"
  extends TRANSFORM.Icons.Example;
  // Water at constant temperature and flow. Every volume is perfectly mixed, so its concentration after
  // the step is known exactly: an exponential. The concentration starts at C_start; the dynamics settings keep their defaults
  // (free initial conditions), so this also checks that C_start reaches the run.
  package Medium = Modelica.Media.Water.StandardWater (extraPropertiesNames={"Tritium"}, C_nominal={C_in});
  constant Real C_in=1e-6 "Concentration of the water entering, per kg";
  parameter Real C_start=0.25e-6 "Concentration in the volumes at the start, per kg";
  parameter SI.MassFlowRate m_flow=1 "Flow through each volume";
  // Constants, not parameters: with parameters OpenModelica 1.27 starts the enthalpies at zero.
  constant SI.Temperature T=320 "Temperature of the water";
  constant SI.Pressure p=1e5 "Pressure at the outlets";
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source1(
    redeclare package Medium = Medium,
    m_flow=m_flow,
    T=T,
    C={C_in},
    nPorts=1) annotation (Placement(transformation(extent={{-80,10},{-60,30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source2(
    redeclare package Medium = Medium,
    m_flow=m_flow,
    T=T,
    C={C_in},
    nPorts=1) annotation (Placement(transformation(extent={{-80,-30},{-60,-10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source3(
    redeclare package Medium = Medium,
    m_flow=m_flow,
    T=T,
    C={C_in},
    nPorts=1) annotation (Placement(transformation(extent={{-80,-70},{-60,-50}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volume(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.01),
    p_start=p,
    T_start=T,
    C_start={C_start}) annotation (Placement(transformation(extent={{-10,10},{10,30}})));
  TRANSFORM.Fluid.Volumes.MixingVolume mixingVolume(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.01),
    p_start=p,
    T_start=T,
    C_start={C_start},
    nPorts_a=1,
    nPorts_b=1) annotation (Placement(transformation(extent={{-10,-30},{10,-10}})));
  TRANSFORM.Fluid.FittingsAndResistances.TeeJunctionVolume tee(
    redeclare package Medium = Medium,
    V=0.01,
    p_start=p,
    T_start=T,
    C_start={C_start}) annotation (Placement(transformation(extent={{-10,-70},{10,-50}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance1(redeclare package Medium = Medium, R=1e3)
    annotation (Placement(transformation(extent={{30,10},{50,30}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance2(redeclare package Medium = Medium, R=1e3)
    annotation (Placement(transformation(extent={{30,-30},{50,-10}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance3(redeclare package Medium = Medium, R=1e3)
    annotation (Placement(transformation(extent={{30,-70},{50,-50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(
    redeclare package Medium = Medium,
    p=p,
    T=T,
    nPorts=3) annotation (Placement(transformation(extent={{90,-10},{70,10}})));
  Real y=1 + (C_start/C_in - 1)*exp(-m_flow*time/volume.m)
    "Exact concentration in the three volumes, over C_in";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={volume.C[1]/C_in - y,mixingVolume.C[1]/C_in - y,tee.C[1]/C_in - y,volume.C[1]/C_in})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source1.ports[1], volume.port_a) annotation (Line(points={{-60,20},{-6,20}}, color={0,127,255}));
  connect(volume.port_b, resistance1.port_a) annotation (Line(points={{6,20},{33,20}}, color={0,127,255}));
  connect(resistance1.port_b, outlet.ports[1]) annotation (Line(points={{47,20},{60,20},{60,0},{70,0}}, color={0,127,255}));
  connect(source2.ports[1], mixingVolume.port_a[1]) annotation (Line(points={{-60,-20},{-6,-20}}, color={0,127,255}));
  connect(mixingVolume.port_b[1], resistance2.port_a) annotation (Line(points={{6,-20},{33,-20}}, color={0,127,255}));
  connect(resistance2.port_b, outlet.ports[2]) annotation (Line(points={{47,-20},{60,-20},{60,0},{70,0}}, color={0,127,255}));
  connect(source3.ports[1], tee.port_1) annotation (Line(points={{-60,-60},{-10,-60}}, color={0,127,255}));
  connect(tee.port_2, resistance3.port_a) annotation (Line(points={{10,-60},{33,-60}}, color={0,127,255}));
  connect(resistance3.port_b, outlet.ports[3]) annotation (Line(points={{47,-60},{60,-60},{60,0},{70,0}}, color={0,127,255}));
  annotation (experiment(StopTime=60, Interval=0.2, Tolerance=1e-06, __Dymola_Algorithm="Dassl"), __OpenModelica_simulationFlags(noHomotopyOnFirstTry="()"),
    Documentation(info="<html>
<p>Regression test: a step of a concentration of 1e-6 per kg through a <code>SimpleVolume</code>, a <code>MixingVolume</code> and a <code>TeeJunctionVolume</code> follows the exact answer from the start concentration.</p>
</html>"));
end Trace_Step;
