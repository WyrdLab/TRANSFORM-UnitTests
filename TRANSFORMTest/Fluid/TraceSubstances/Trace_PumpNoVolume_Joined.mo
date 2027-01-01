within TRANSFORMTest.Fluid.TraceSubstances;
model Trace_PumpNoVolume_Joined
  "Pumps that hold no fluid, joined to a volume and to a pipe that store the trace substance"
  extends TRANSFORM.Icons.Example;
  // Without fluid the balances are steady by themselves. With dynamic balances neither
  // tool starts these circuits. pump_shaft takes its volume of 0 from a parameter of this model.
  constant Real C_in=1e-6 "Highest concentration of the water entering, per kg";
  package Medium = Modelica.Media.Water.StandardWater (extraPropertiesNames={"Tritium"}, C_nominal={C_in});
  parameter SI.Volume V=0 "Fluid volume of pump_shaft";
  constant SI.MolarFlowRate n_flow=1e-4 "Trace substance into pump_shaft through its port";
  constant Real MM=0.003 "Molar mass of the trace substance [kg/mol]";
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  Modelica.Blocks.Sources.Ramp ramp(
    height=0.75e-6,
    duration=10,
    offset=0.25e-6,
    startTime=5) "Concentration entering"
    annotation (Placement(transformation(extent={{-100,-18},{-80,2}})));
  Modelica.Blocks.Sources.Ramp T_in(
    height=10,
    duration=10,
    offset=320,
    startTime=10) "Temperature entering"
    annotation (Placement(transformation(extent={{-100,20},{-80,40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT source(
    redeclare package Medium = Medium,
    use_C_in=true,
    use_T_in=true,
    p=1e5,
    T=320,
    nPorts=2) annotation (Placement(transformation(extent={{-70,-10},{-50,10}})));
  TRANSFORM.Fluid.Machines.Pump pump(
    redeclare package Medium = Medium,
    p_a_start=1e5,
    p_b_start=2e5,
    T_start=320,
    m_flow_start=1,
    C_start={0.25e-6},
    N_nominal=1500,
    dp_nominal=1e5,
    m_flow_nominal=1,
    d_nominal=990,
    controlType="RPM",
    use_port=false) annotation (Placement(transformation(extent={{-40,20},{-20,40}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volume(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.01),
    p_start=2e5,
    T_start=320,
    C_start={0.25e-6}) annotation (Placement(transformation(extent={{-10,20},{10,40}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance_volume(redeclare package Medium = Medium, R=1e5)
    annotation (Placement(transformation(extent={{20,20},{40,40}})));
  Modelica.Mechanics.Rotational.Sources.ConstantSpeed speed(w_fixed=Modelica.Units.Conversions.from_rpm(1500))
    annotation (Placement(transformation(extent={{-60,-26},{-40,-6}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Mass.MassFlow traceFlow(n_flow={n_flow})
    annotation (Placement(transformation(extent={{-60,-70},{-40,-50}})));
  TRANSFORM.Fluid.Machines.Pump_wShaft pump_shaft(
    redeclare package Medium = Medium,
    V=V,
    use_TraceMassPort=true,
    MMs={MM},
    p_a_start=1e5,
    p_b_start=2e5,
    T_start=320,
    m_flow_start=1,
    C_start={0.25e-6},
    N_nominal=1500,
    dp_nominal=1e5,
    m_flow_nominal=1,
    d_nominal=990) annotation (Placement(transformation(extent={{-40,-50},{-20,-30}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        nV=3, dimension=0.05, length=10),
    p_a_start=2e5,
    p_b_start=1.9e5,
    T_a_start=320,
    m_flow_a_start=1,
    C_a_start={0.25e-6}) annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance_pipe(redeclare package Medium = Medium, R=1e5)
    annotation (Placement(transformation(extent={{20,-50},{40,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(
    redeclare package Medium = Medium,
    p=1e5,
    T=320,
    nPorts=2) annotation (Placement(transformation(extent={{80,-10},{60,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={(pump.C[1] - ramp.y)/C_in,(pump_shaft.C[1] - ramp.y - n_flow*MM/pump_shaft.m_flow)/C_in,
        volume.C[1]/C_in,pipe.Cs[3, 1]/C_in,pump.m_flow,pump_shaft.medium.T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(T_in.y, source.T_in) annotation (Line(points={{-79,30},{-74,30},{-74,4},{-72,4}}, color={0,0,127}));
  connect(traceFlow.port, pump_shaft.traceMassPort)
    annotation (Line(points={{-40,-60},{-26,-60},{-26,-44}}, color={0,140,72}));
  connect(ramp.y, source.C_in[1]) annotation (Line(points={{-79,-8},{-70,-8}}, color={0,0,127}));
  connect(source.ports[1], pump.port_a) annotation (Line(points={{-50,0},{-46,0},{-46,30},{-40,30}}, color={0,127,255}));
  connect(pump.port_b, volume.port_a) annotation (Line(points={{-20,30},{-6,30}}, color={0,127,255}));
  connect(volume.port_b, resistance_volume.port_a) annotation (Line(points={{6,30},{23,30}}, color={0,127,255}));
  connect(resistance_volume.port_b, outlet.ports[1]) annotation (Line(points={{37,30},{50,30},{50,0},{60,0}}, color={0,127,255}));
  connect(speed.flange, pump_shaft.shaft) annotation (Line(points={{-40,-16},{-30,-16},{-30,-32}}, color={0,0,0}));
  connect(source.ports[2], pump_shaft.port_a)
    annotation (Line(points={{-50,0},{-46,0},{-46,-4},{-66,-4},{-66,-40},{-40,-40}}, color={0,127,255}));
  connect(pump_shaft.port_b, pipe.port_a) annotation (Line(points={{-20,-40},{-10,-40}}, color={0,127,255}));
  connect(pipe.port_b, resistance_pipe.port_a) annotation (Line(points={{10,-40},{23,-40}}, color={0,127,255}));
  connect(resistance_pipe.port_b, outlet.ports[2]) annotation (Line(points={{37,-40},{50,-40},{50,0},{60,0}}, color={0,127,255}));
  annotation (experiment(StopTime=40, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    __OpenModelica_simulationFlags(noHomotopyOnFirstTry="()"),
    Documentation(info="<html>
<p>Regression test of pumps that hold no fluid (<code>V = 0</code>) and carry a trace substance: a <code>Pump</code>
into a volume, and a <code>Pump_wShaft</code> into a pipe. The concentration entering ramps up from 0.25 to 1 C_in between 5
and 15 s, the temperature from 320 to 330 K between 10 and 20 s. <code>pump_shaft</code> takes up more of the substance
through its port.</p>
<p>x[1]: concentration in <code>pump</code> less the one entering, over C_in; a pump that stores nothing passes on what enters.
x[2]: the same for <code>pump_shaft</code>, less the flow through its port over the flow of water. x[3], x[4]: concentration in
the volume and in the last part of the pipe, over C_in. x[5]: flow through <code>pump</code>, kg/s. x[6]: temperature in
<code>pump_shaft</code>, K.</p>
<p>Status: validated (reference: with no storage the concentration equals the one entering, plus what the port adds).</p>
</html>"));
end Trace_PumpNoVolume_Joined;
