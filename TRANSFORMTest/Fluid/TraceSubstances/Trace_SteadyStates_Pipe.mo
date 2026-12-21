within TRANSFORMTest.Fluid.TraceSubstances;
model Trace_SteadyStates_Pipe
  "A pipe that does not store the trace substance, before a volume that does"
  extends TRANSFORM.Icons.Example;
  // The pipe's balances are steady, so its concentrations are not states: the tool takes the states of the
  // volume after it, which starts from its own start values.
  constant Real C_in=1e-6 "Concentration of the water entering at the start, per kg";
  package Medium = Modelica.Media.Water.StandardWater (extraPropertiesNames={"A"}, C_nominal={C_in});
  import Modelica.Fluid.Types.Dynamics;
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  Modelica.Blocks.Sources.Sine T_in(
    amplitude=20,
    f=0.05,
    offset=330) "Temperature of the water entering"
    annotation (Placement(transformation(extent={{-100,20},{-80,40}})));
  Modelica.Blocks.Sources.Sine C_A(
    amplitude=0.5*C_in,
    f=0.1,
    offset=C_in) "Concentration entering"
    annotation (Placement(transformation(extent={{-100,-20},{-80,0}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(
    redeclare package Medium = Medium,
    use_C_in=true,
    use_T_in=true,
    m_flow=1,
    nPorts=1) annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        nV=5, dimension=0.05, length=5),
    energyDynamics=Dynamics.SteadyState,
    massDynamics=Dynamics.SteadyState,
    traceDynamics=Dynamics.SteadyState,
    p_a_start=1.21e5,
    p_b_start=1.2e5,
    T_a_start=330,
    m_flow_a_start=1,
    Cs_start=fill({C_in}, 5)) annotation (Placement(transformation(extent={{-30,-10},{-10,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance res1(redeclare package Medium = Medium, R=1e4)
    annotation (Placement(transformation(extent={{0,-10},{20,10}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volume(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.01),
    p_start=1.1e5,
    T_start=330,
    C_start={C_in}) annotation (Placement(transformation(extent={{30,-10},{50,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance res2(redeclare package Medium = Medium, R=1e4)
    annotation (Placement(transformation(extent={{60,-10},{80,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(
    redeclare package Medium = Medium,
    p=1e5,
    T=330,
    nPorts=1) annotation (Placement(transformation(extent={{110,-10},{90,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={volume.medium.p,volume.C[1]/C_in,pipe.Cs[5, 1]/C_in})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(T_in.y, source.T_in) annotation (Line(points={{-79,30},{-70,30},{-70,4},{-62,4}}, color={0,0,127}));
  connect(C_A.y, source.C_in[1]) annotation (Line(points={{-79,-10},{-70,-10},{-70,-8},{-60,-8}}, color={0,0,127}));
  connect(source.ports[1], pipe.port_a) annotation (Line(points={{-40,0},{-30,0}}, color={0,127,255}));
  connect(pipe.port_b, res1.port_a) annotation (Line(points={{-10,0},{3,0}}, color={0,127,255}));
  connect(res1.port_b, volume.port_a) annotation (Line(points={{17,0},{34,0}}, color={0,127,255}));
  connect(volume.port_b, res2.port_a) annotation (Line(points={{46,0},{63,0}}, color={0,127,255}));
  connect(res2.port_b, sink.ports[1]) annotation (Line(points={{77,0},{90,0}}, color={0,127,255}));
  annotation (experiment(StopTime=60, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    __OpenModelica_simulationFlags(noHomotopyOnFirstTry="()"),
    Documentation(info="<html>
<p>Regression test for the state choice of a pipe with a steady trace balance
(<code>traceDynamics = SteadyState</code>) before a volume that stores the trace substance. The pipe's
concentrations have no derivative, so they are not states; the tool takes the states of the fluid in the volume.
Water enters at 1 kg/s; its temperature swings 330 &plusmn; 20 K and its concentration 1 &plusmn; 0.5 C_in, both smoothly.
The pipe's mass and energy balances are steady too.</p>
<p>x[1]: pressure of the volume; at t = 0 it is its start value, 1.1 bar. x[2]: its concentration over C_in; at t = 0
its start value, 1. x[3]: concentration leaving the pipe over C_in; a steady pipe passes on what enters it, 1 at t = 0, 1.5 at
2.5 s and 0.5 at 7.5 s.</p>
<p>Status: validated (reference: the start values at t = 0; the concentration entering for x[3]).</p>
</html>"));
end Trace_SteadyStates_Pipe;
