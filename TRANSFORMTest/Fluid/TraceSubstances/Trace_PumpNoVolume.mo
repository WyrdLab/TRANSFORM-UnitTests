within TRANSFORMTest.Fluid.TraceSubstances;
model Trace_PumpNoVolume
  "Concentration of a pump that holds no fluid"
  extends TRANSFORM.Icons.Example;
  // A pump that holds no fluid (V = 0, the default) does not store the trace substance, so its concentration
  // equals the one that enters, at any time. On its own, not next to steady volumes or pipes: OpenModelica 1.27
  // does not find the states of that combination (a pump with V > 0 works).
  constant Real C_in=1e-6 "Highest concentration of the water entering, per kg";
  package Medium = Modelica.Media.Water.StandardWater (extraPropertiesNames={"Tritium"}, C_nominal={C_in});
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  Modelica.Blocks.Sources.Ramp ramp(
    height=0.75e-6,
    duration=10,
    offset=0.25e-6,
    startTime=5) "Concentration entering"
    annotation (Placement(transformation(extent={{-100,-18},{-80,2}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT source_pump(
    redeclare package Medium = Medium,
    use_C_in=true,
    p=1e5,
    T=320,
    nPorts=1) annotation (Placement(transformation(extent={{-70,-60},{-50,-40}})));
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
    use_port=false) annotation (Placement(transformation(extent={{-10,-60},{10,-40}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance_pump(redeclare package Medium = Medium, R=1e5)
    annotation (Placement(transformation(extent={{20,-60},{40,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet_pump(
    redeclare package Medium = Medium,
    p=1e5,
    T=320,
    nPorts=1) annotation (Placement(transformation(extent={{70,-60},{50,-40}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={(pump.C[1] - ramp.y)/C_in,pump.C[1]/C_in})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(ramp.y, source_pump.C_in[1]) annotation (Line(points={{-79,-8},{-76,-8},{-76,-58},{-70,-58}}, color={0,0,127}));
  connect(source_pump.ports[1], pump.port_a) annotation (Line(points={{-50,-50},{-10,-50}}, color={0,127,255}));
  connect(pump.port_b, resistance_pump.port_a) annotation (Line(points={{10,-50},{23,-50}}, color={0,127,255}));
  connect(resistance_pump.port_b, outlet_pump.ports[1]) annotation (Line(points={{37,-50},{50,-50}}, color={0,127,255}));
  annotation (experiment(StopTime=20, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"), __OpenModelica_simulationFlags(noHomotopyOnFirstTry="()"),
    Documentation(info="<html>
<p>Regression test: the concentration in a <code>Pump</code> that holds no fluid (<code>V = 0</code>) equals the one that enters while it ramps up.</p>
</html>"));
end Trace_PumpNoVolume;
