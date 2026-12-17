within TRANSFORMTest.Fluid.TraceSubstances;
model Trace_SteadyMass
  "Trace substance held by a volume and a pipe with a steady mass balance while the density changes"
  extends TRANSFORM.Icons.Example;
  // With massDynamics = SteadyState as much fluid leaves as enters, but the mass held still follows the density.
  // Water that warms up is lighter, so less of it holds the trace substance. What is held stays what was held at
  // the start, plus what came in, less what left.
  package Medium = Modelica.Media.Water.StandardWater (extraPropertiesNames={"Tritium"}, C_nominal={C_in});
  import Modelica.Fluid.Types.Dynamics;
  constant Real C_in=1e-6 "Concentration of the water entering, per kg";
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  Modelica.Blocks.Sources.Ramp ramp(
    height=100,
    duration=20,
    offset=320,
    startTime=5) "Temperature of the water entering"
    annotation (Placement(transformation(extent={{-100,-10},{-80,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source1(
    redeclare package Medium = Medium,
    use_T_in=true,
    m_flow=1,
    C={C_in},
    nPorts=1) annotation (Placement(transformation(extent={{-60,20},{-40,40}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volume(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.01),
    energyDynamics=Dynamics.SteadyState,
    massDynamics=Dynamics.SteadyState,
    traceDynamics=Dynamics.FixedInitial,
    p_start=10e5,
    T_start=320,
    C_start={C_in}) annotation (Placement(transformation(extent={{-10,20},{10,40}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance1(redeclare package Medium = Medium, R=1000)
    annotation (Placement(transformation(extent={{30,20},{50,40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source2(
    redeclare package Medium = Medium,
    use_T_in=true,
    m_flow=1,
    C={C_in},
    nPorts=1) annotation (Placement(transformation(extent={{-60,-40},{-40,-20}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        nV=3, dimension=0.05, length=5),
    energyDynamics=Dynamics.SteadyState,
    massDynamics=Dynamics.SteadyState,
    traceDynamics=Dynamics.FixedInitial,
    p_a_start=10.2e5,
    p_b_start=10.1e5,
    T_a_start=320,
    m_flow_a_start=1,
    Cs_start=fill({C_in}, 3)) annotation (Placement(transformation(extent={{-10,-40},{10,-20}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance2(redeclare package Medium = Medium, R=1000)
    annotation (Placement(transformation(extent={{30,-40},{50,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(
    redeclare package Medium = Medium,
    p=10e5,
    T=320,
    nPorts=2) annotation (Placement(transformation(extent={{90,-10},{70,10}})));
  Real y_volume(nominal=10)
    "What the volume holds by its ports, over C_in";
  Real y_pipe(nominal=10) "What the pipe holds by its ports, over C_in";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={(volume.mC[1]/C_in - y_volume)/y_volume,
        (sum(pipe.mCs[:, 1])/C_in - y_pipe)/y_pipe,volume.C[1]/C_in,pipe.Cs[3, 1]/C_in})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
initial equation
  y_volume = volume.mC[1]/C_in;
  y_pipe = sum(pipe.mCs[:, 1])/C_in;
equation
  der(y_volume) = source1.m_flow - volume.C[1]/C_in*source1.m_flow;
  der(y_pipe) = source2.m_flow - pipe.Cs[3, 1]/C_in*source2.m_flow;
  connect(ramp.y, source1.T_in) annotation (Line(points={{-79,0},{-70,0},{-70,34},{-62,34}}, color={0,0,127}));
  connect(ramp.y, source2.T_in) annotation (Line(points={{-79,0},{-70,0},{-70,-26},{-62,-26}}, color={0,0,127}));
  connect(source1.ports[1], volume.port_a) annotation (Line(points={{-40,30},{-6,30}}, color={0,127,255}));
  connect(volume.port_b, resistance1.port_a) annotation (Line(points={{6,30},{33,30}}, color={0,127,255}));
  connect(resistance1.port_b, outlet.ports[1]) annotation (Line(points={{47,30},{60,30},{60,0},{70,0}}, color={0,127,255}));
  connect(source2.ports[1], pipe.port_a) annotation (Line(points={{-40,-30},{-10,-30}}, color={0,127,255}));
  connect(pipe.port_b, resistance2.port_a) annotation (Line(points={{10,-30},{33,-30}}, color={0,127,255}));
  connect(resistance2.port_b, outlet.ports[2]) annotation (Line(points={{47,-30},{60,-30},{60,0},{70,0}}, color={0,127,255}));
  annotation (experiment(StopTime=40, Interval=0.2, Tolerance=1e-06, __Dymola_Algorithm="Dassl"), __OpenModelica_simulationFlags(noHomotopyOnFirstTry="()"),
    Documentation(info="<html>
<p>Regression test: with <code>massDynamics = SteadyState</code> a <code>SimpleVolume</code> and a pipe keep their trace substance while the water in them warms up and gets lighter.</p>
</html>"));
end Trace_SteadyMass;
