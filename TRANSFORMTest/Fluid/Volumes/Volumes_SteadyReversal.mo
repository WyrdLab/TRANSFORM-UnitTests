within TRANSFORMTest.Fluid.Volumes;
model Volumes_SteadyReversal "Volumes, a pipe and a tank with steady balances beside a volume that stores: reversing flow, stored trace substance"
  extends TRANSFORM.Icons.Example;
  import Modelica.Fluid.Types.Dynamics;
  package Medium = Modelica.Media.Water.StandardWater;
  package MediumC = Modelica.Media.Air.DryAirNasa (extraPropertiesNames={"a","b"}, C_nominal={1e-3,1}) "Air with two trace substances";
  parameter Real R=1e4 "Flow resistance [Pa/(kg/s)]";
  model Volume = TRANSFORM.Fluid.Volumes.SimpleVolume (redeclare package Medium = Medium,
      redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.01), T_start=330);
  model Resistance = TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance (redeclare package Medium = Medium, R=R);
  model Source = TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T (redeclare package Medium = Medium, use_T_in=true, m_flow=1, nPorts=1);
  model Sink = TRANSFORM.Fluid.BoundaryConditions.Boundary_pT (redeclare package Medium = Medium, p=1e5, T=330, nPorts=1);
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  Modelica.Blocks.Sources.Step T_in(height=20, offset=330, startTime=5) annotation (Placement(transformation(extent={{-60,80},{-40,100}})));
  Modelica.Blocks.Sources.Cosine m_flow(amplitude=1, f=1/41) annotation (Placement(transformation(extent={{-30,80},{-10,100}})));
  // Reversing flow
  Source source1(use_m_flow_in=true) annotation (Placement(transformation(extent={{-90,50},{-70,70}})));
  Volume steady1(energyDynamics=Dynamics.SteadyState, p_start=1.2e5) "In front of the volume that stores" annotation (Placement(transformation(extent={{-60,50},{-40,70}})));
  Resistance resistance1 annotation (Placement(transformation(extent={{-30,50},{-10,70}})));
  Volume dynamic1(p_start=1.1e5) annotation (Placement(transformation(extent={{0,50},{20,70}})));
  Resistance resistance1b annotation (Placement(transformation(extent={{30,50},{50,70}})));
  Sink sink1 annotation (Placement(transformation(extent={{80,50},{60,70}})));
  // Trace substance stored in a volume with steady mass and energy
  Source source2(redeclare package Medium = MediumC, m_flow=0.002, C={1e-3,1}) annotation (Placement(transformation(extent={{-90,10},{-70,30}})));
  Volume steady2(redeclare package Medium = MediumC, energyDynamics=Dynamics.SteadyState, traceDynamics=Dynamics.FixedInitial, p_start=1.2e5) annotation (Placement(transformation(extent={{-60,10},{-40,30}})));
  Resistance resistance2(redeclare package Medium = MediumC, R=5e6) annotation (Placement(transformation(extent={{-30,10},{-10,30}})));
  Volume dynamic2(redeclare package Medium = MediumC, p_start=1.1e5) annotation (Placement(transformation(extent={{0,10},{20,30}})));
  Resistance resistance2b(redeclare package Medium = MediumC, R=5e6) annotation (Placement(transformation(extent={{30,10},{50,30}})));
  Sink sink2(redeclare package Medium = MediumC) annotation (Placement(transformation(extent={{80,10},{60,30}})));
  // Pipe joined directly to a volume that stores
  Source source3 annotation (Placement(transformation(extent={{-90,-30},{-70,-10}})));
  Volume dynamic3(p_start=1.02e5) annotation (Placement(transformation(extent={{-60,-30},{-40,-10}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe3(redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (nV=3, dimension=0.05, length=3),
    redeclare model InternalHeatGen = TRANSFORM.Fluid.ClosureRelations.InternalVolumeHeatGeneration.Models.DistributedVolume_1D.GenericHeatGeneration (Q_gen=2e4),
    energyDynamics=Dynamics.SteadyState, momentumDynamics=Dynamics.SteadyState,
    p_a_start=1.02e5, p_b_start=1.01e5, T_a_start=330, m_flow_a_start=1) annotation (Placement(transformation(extent={{-30,-30},{-10,-10}})));
  Sink sink3 annotation (Placement(transformation(extent={{80,-30},{60,-10}})));
  // Tank
  Source source4 annotation (Placement(transformation(extent={{-90,-70},{-70,-50}})));
  Volume dynamic4(p_start=1.2e5) annotation (Placement(transformation(extent={{-60,-70},{-40,-50}})));
  Resistance resistance4 annotation (Placement(transformation(extent={{-30,-70},{-10,-50}})));
  TRANSFORM.Fluid.Volumes.DumpTank tank4(redeclare package Medium = Medium, A=0.01, level_start=1, T_start=330, p_start=1e5, p_surface=1.05e5,
    energyDynamics=Dynamics.SteadyState) annotation (Placement(transformation(extent={{0,-70},{20,-50}})));
  Resistance resistance4b annotation (Placement(transformation(extent={{30,-70},{50,-50}})));
  Sink sink4 annotation (Placement(transformation(extent={{80,-70},{60,-50}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={steady1.medium.T,dynamic1.medium.T,steady2.C[1]*1e3,pipe3.mediums[3].T,tank4.T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(T_in.y, source1.T_in);
  connect(T_in.y, source3.T_in);
  connect(T_in.y, source4.T_in);
  connect(T_in.y, source2.T_in);
  connect(m_flow.y, source1.m_flow_in);
  connect(source1.ports[1], steady1.port_a);
  connect(steady1.port_b, resistance1.port_a);
  connect(resistance1.port_b, dynamic1.port_a);
  connect(dynamic1.port_b, resistance1b.port_a);
  connect(resistance1b.port_b, sink1.ports[1]);
  connect(source2.ports[1], steady2.port_a);
  connect(steady2.port_b, resistance2.port_a);
  connect(resistance2.port_b, dynamic2.port_a);
  connect(dynamic2.port_b, resistance2b.port_a);
  connect(resistance2b.port_b, sink2.ports[1]);
  connect(source3.ports[1], dynamic3.port_a);
  connect(dynamic3.port_b, pipe3.port_a);
  connect(pipe3.port_b, sink3.ports[1]);
  connect(source4.ports[1], dynamic4.port_a);
  connect(dynamic4.port_b, resistance4.port_a);
  connect(resistance4.port_b, tank4.port_a);
  connect(tank4.port_b, resistance4b.port_a);
  connect(resistance4b.port_b, sink4.ports[1]);
  annotation (experiment(StopTime=60, Interval=0.5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of components with <code>energyDynamics</code> and <code>massDynamics = SteadyState</code> beside a volume of 10 liters that stores mass and energy. What flows in is 20 K warmer from 5 s on.</p>
<ul>
<li>x[1], x[2]: temperature in a steady volume and in the storing one behind it. The flow of 1 kg/s reverses at 10 s and 31 s; the steady volume then has the temperature of the storing one.</li>
<li>x[3]: 1000 times the concentration in a steady volume with <code>traceDynamics = FixedInitial</code>, which fills with a trace substance: air at 2 g/s with two of them. It is compared up to 5 s, before the temperature jumps.</li>
<li>x[4]: temperature at the end of a steady pipe with 60 kW, joined directly to a storing volume.</li>
<li>x[5]: temperature in a steady <code>DumpTank</code> behind a storing volume.</li>
</ul>
<p>Status: validated (reference: mass, energy and trace balances of the volumes, integrated outside Modelica, and the heat per kilogram in the pipe).</p>
</html>"));
end Volumes_SteadyReversal;
