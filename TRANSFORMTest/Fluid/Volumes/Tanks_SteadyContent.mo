within TRANSFORMTest.Fluid.Volumes;
model Tanks_SteadyContent "Mass fractions and trace substances of steady tanks, with and without flow"
  extends TRANSFORM.Icons.Example;
  import Modelica.Fluid.Types.Dynamics;
  package Gas = Modelica.Media.Air.SimpleAir (extraPropertiesNames={"Trace"});
  package Air = Modelica.Media.Air.MoistAir (extraPropertiesNames={"Trace"}) "Air with steam, one independent mass fraction";
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.ExpansionTank_1Port reservoir(
    redeclare package Medium = Gas,
    A=3,
    level_start=1,
    p_start=1.5e5,
    T_start=320,
    C_start={5},
    massDynamics=Dynamics.SteadyState) "Fills the cooled volume" annotation (Placement(transformation(extent={{-20,40},{0,60}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volume(
    redeclare package Medium = Gas,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=2),
    energyDynamics=Dynamics.FixedInitial,
    p_start=1.5e5,
    T_start=365,
    C_start={1},
    Q_gen=-5000) "Cooled at constant pressure" annotation (Placement(transformation(extent={{-80,30},{-60,50}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance(redeclare package Medium = Gas, R=100)
    annotation (Placement(transformation(extent={{-50,30},{-30,50}})));
  TRANSFORM.Fluid.Volumes.ExpansionTank_1Port emptied(
    redeclare package Medium = Air,
    A=2,
    V0=0.5,
    level_start=1,
    p_start=2e5,
    T_start=300,
    X_start={0.004,0.996},
    massDynamics=Dynamics.SteadyState) "A small flow out" annotation (Placement(transformation(extent={{60,40},{80,60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T emptied_out(redeclare package Medium = Air, m_flow=-0.001, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{30,20},{50,40}})));
  TRANSFORM.Fluid.Volumes.ExpansionTank tank[3](
    redeclare each package Medium = Air,
    each A=2,
    each V0=0.5,
    each level_start=1,
    each p_start=2e5,
    each T_start=300,
    each X_start={0.006,0.994},
    C_start={{0},{5},{7}},
    mC_gen={{0},{0.3*abs(m_flow[2])},{0}},
    each massDynamics=Dynamics.SteadyState) "Flow that stops and starts, flow that reverses, no flow" annotation (Placement(transformation(extent={{-10,-40},{10,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_a[3](
    redeclare each package Medium = Air,
    each use_m_flow_in=true,
    m_flow_in=m_flow,
    each T=300,
    each X={0.009,0.991},
    each C={2},
    each nPorts=1) annotation (Placement(transformation(extent={{-60,-50},{-40,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_b[3](
    redeclare each package Medium = Air,
    each use_m_flow_in=true,
    m_flow_in=-m_flow,
    each T=300,
    each X={0.009,0.991},
    each C={3},
    each nPorts=1) annotation (Placement(transformation(extent={{60,-50},{40,-30}})));
  SI.MassFlowRate m_flow[3]={max(0, 0.2 - 0.01*time) + max(0, 0.01*time - 0.4),0.3 - 0.01*time,0} "Flow from port_a to port_b";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={volume.C[1],1000*emptied.port.Xi_outflow[1],1000*tank[1].port_b.Xi_outflow[1],tank[2].C[1],tank[3].C[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(volume.port_b, resistance.port_a) annotation (Line(points={{-64,40},{-47,40}}, color={0,127,255}));
  connect(resistance.port_b, reservoir.port) annotation (Line(points={{-33,40},{-10,40},{-10,41.6}}, color={0,127,255}));
  connect(emptied_out.ports[1], emptied.port) annotation (Line(points={{50,30},{70,30},{70,41.6}}, color={0,127,255}));
  for i in 1:3 loop
    connect(source_a[i].ports[1], tank[i].port_a) annotation (Line(points={{-40,-40},{-7,-40},{-7,-36}}, color={0,127,255}));
    connect(source_b[i].ports[1], tank[i].port_b) annotation (Line(points={{40,-40},{7,-40},{7,-36}}, color={0,127,255}));
  end for;
  annotation (experiment(StopTime=60, Interval=0.5, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test of the mass fractions and trace substances of <code>ExpansionTank</code> and <code>ExpansionTank_1Port</code> with <code>massDynamics=SteadyState</code>.</p>
<p>x[1]: concentration in a volume of air that is cooled at constant pressure and takes in gas from a tank with one port, which keeps its concentration of 5.
x[2]: water (g/kg) that leaves a tank of humid air with one port, which starts with 4 g/kg.
x[3]: water in a tank with two ports that starts with 6 g/kg and gets 9 g/kg; the flow rests from 20 to 40 s.
x[4]: concentration in a tank whose flow reverses at 30 s, with 2 at one side, 3 at the other and a source of 0.3 per kg of flow.
x[5]: concentration in a tank without flow.</p>
<p>Status: validated (reference: mixing of the start mass by the ideal gas law with the inflow, 5 kW divided by cp and 320 K, a pressure of the volume above its start by the head of the tank, and a balance of the substances, by hand).</p>
</html>"));
end Tanks_SteadyContent;
