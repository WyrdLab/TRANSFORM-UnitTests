within TRANSFORMTest.Fluid.TraceSubstances;
model Trace_SteadyBalance
  "Concentration of a volume and a pipe that do not store the trace substance"
  extends TRANSFORM.Icons.Example;
  // With traceDynamics = SteadyState the trace substance is not stored, so at constant mass every
  // concentration equals the one that enters, at any time. The pump without fluid is in Trace_PumpNoVolume.
  constant Real C_in=1e-6 "Highest concentration of the water entering, per kg";
  package Medium = Modelica.Media.Water.StandardWater (extraPropertiesNames={"Tritium"}, C_nominal={C_in});
  import Modelica.Fluid.Types.Dynamics;
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  Modelica.Blocks.Sources.Ramp ramp(
    height=0.75e-6,
    duration=10,
    offset=0.25e-6,
    startTime=5) "Concentration entering"
    annotation (Placement(transformation(extent={{-100,-18},{-80,2}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(
    redeclare package Medium = Medium,
    use_C_in=true,
    m_flow=1,
    T=320,
    nPorts=1) annotation (Placement(transformation(extent={{-70,-10},{-50,10}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volume(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.01),
    energyDynamics=Dynamics.SteadyState,
    massDynamics=Dynamics.SteadyState,
    traceDynamics=Dynamics.SteadyState,
    p_start=1.03e5,
    T_start=320) annotation (Placement(transformation(extent={{-40,-10},{-20,10}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        nV=3, dimension=0.05, length=10),
    energyDynamics=Dynamics.SteadyState,
    massDynamics=Dynamics.SteadyState,
    traceDynamics=Dynamics.SteadyState,
    p_a_start=1.02e5,
    p_b_start=1.01e5,
    T_a_start=320,
    m_flow_a_start=1) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance(redeclare package Medium = Medium, R=1000)
    annotation (Placement(transformation(extent={{20,-10},{40,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(
    redeclare package Medium = Medium,
    p=1e5,
    T=320,
    nPorts=1) annotation (Placement(transformation(extent={{70,-10},{50,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={(volume.C[1] - ramp.y)/C_in,(pipe.Cs[3, 1] -
        ramp.y)/C_in,pipe.Cs[3, 1]/C_in})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(ramp.y, source.C_in[1]) annotation (Line(points={{-79,-8},{-70,-8}}, color={0,0,127}));
  connect(source.ports[1], volume.port_a) annotation (Line(points={{-50,0},{-36,0}}, color={0,127,255}));
  connect(volume.port_b, pipe.port_a) annotation (Line(points={{-24,0},{-10,0}}, color={0,127,255}));
  connect(pipe.port_b, resistance.port_a) annotation (Line(points={{10,0},{23,0}}, color={0,127,255}));
  connect(resistance.port_b, outlet.ports[1]) annotation (Line(points={{37,0},{50,0}}, color={0,127,255}));
  annotation (experiment(StopTime=20, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"), __OpenModelica_simulationFlags(noHomotopyOnFirstTry="()"),
    Documentation(info="<html>
<p>Regression test: with <code>traceDynamics = SteadyState</code> the concentrations in a <code>SimpleVolume</code> and a pipe equal the one that enters while it ramps up.</p>
</html>"));
end Trace_SteadyBalance;
