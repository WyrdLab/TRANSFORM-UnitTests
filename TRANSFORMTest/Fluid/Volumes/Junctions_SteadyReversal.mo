within TRANSFORMTest.Fluid.Volumes;
model Junctions_SteadyReversal "Tees and a moisture separator that store nothing: the flow reverses while the side of the tees is closed"
  extends TRANSFORM.Icons.Example;
  import Modelica.Fluid.Types.Dynamics;
  package Water = Modelica.Media.Water.StandardWater;
  package Air = Modelica.Media.Air.MoistAir (extraPropertiesNames={"a"}, C_nominal={1e-3}) "Moist air with a trace substance";
  parameter Real R=1e4 "Flow resistance [Pa/(kg/s)]";
  model Resistance = TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance (R=R);
  model Tee = TRANSFORM.Fluid.FittingsAndResistances.TeeJunctionVolume (V=0.01, energyDynamics=Dynamics.SteadyState, massDynamics=Dynamics.SteadyState, p_start=1e5, T_start=315);
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  Modelica.Blocks.Sources.Cosine p_in(amplitude=100, f=1/8, phase=0.3, offset=1e5) annotation (Placement(transformation(extent={{-60,80},{-40,100}})));
  // Water
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT warm1(redeclare package Medium = Water, use_p_in=true, T=330, nPorts=1) annotation (Placement(transformation(extent={{-90,40},{-70,60}})));
  Resistance before1(redeclare package Medium = Water) annotation (Placement(transformation(extent={{-50,40},{-30,60}})));
  Tee tee1(redeclare package Medium = Water) annotation (Placement(transformation(extent={{-10,40},{10,60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T closed1(redeclare package Medium = Water, m_flow=0, nPorts=1) annotation (Placement(transformation(extent={{-40,66},{-20,86}})));
  Resistance after1(redeclare package Medium = Water) annotation (Placement(transformation(extent={{30,40},{50,60}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT cold1(redeclare package Medium = Water, p=1e5, T=300, nPorts=1) annotation (Placement(transformation(extent={{90,40},{70,60}})));
  // Moist air with a trace substance
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT warm2(redeclare package Medium = Air, use_p_in=true, T=330, X={0.02,0.98}, C={1e-3}, nPorts=1) annotation (Placement(transformation(extent={{-90,-20},{-70,0}})));
  Resistance before2(redeclare package Medium = Air) annotation (Placement(transformation(extent={{-50,-20},{-30,0}})));
  Tee tee2(redeclare package Medium = Air) annotation (Placement(transformation(extent={{-10,-20},{10,0}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T closed2(redeclare package Medium = Air, m_flow=0, nPorts=1) annotation (Placement(transformation(extent={{-40,6},{-20,26}})));
  Resistance after2(redeclare package Medium = Air) annotation (Placement(transformation(extent={{30,-20},{50,0}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT cold2(redeclare package Medium = Air, p=1e5, T=300, X={0.005,0.995}, C={2e-3}, nPorts=1) annotation (Placement(transformation(extent={{90,-20},{70,0}})));
  // Wet steam
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph wet3(redeclare package Medium = Water, use_p_in=true, h=2.4e6, nPorts=1) annotation (Placement(transformation(extent={{-90,-70},{-70,-50}})));
  Resistance before3(redeclare package Medium = Water) annotation (Placement(transformation(extent={{-50,-70},{-30,-50}})));
  TRANSFORM.Fluid.Volumes.MoistureSeparator separator3(redeclare package Medium = Water,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.01),
    energyDynamics=Dynamics.SteadyState, massDynamics=Dynamics.SteadyState, p_start=1e5, use_T_start=false, h_start=2.4e6) annotation (Placement(transformation(extent={{-10,-70},{10,-50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph liquid3(redeclare package Medium = Water, p=1e5, h=4e5, nPorts=1) annotation (Placement(transformation(extent={{-40,-100},{-20,-80}})));
  Resistance after3(redeclare package Medium = Water) annotation (Placement(transformation(extent={{30,-70},{50,-50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph steam3(redeclare package Medium = Water, p=1e5, h=2.5e6, nPorts=1) annotation (Placement(transformation(extent={{90,-70},{70,-50}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={tee1.medium.T,tee2.medium.T,tee2.medium.Xi[1]*1e3,tee2.C[1]*1e3,-separator3.port_Liquid.m_flow*1e3})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(p_in.y, warm1.p_in);
  connect(p_in.y, warm2.p_in);
  connect(p_in.y, wet3.p_in);
  connect(warm1.ports[1], before1.port_a);
  connect(before1.port_b, tee1.port_1);
  connect(tee1.port_2, after1.port_a);
  connect(after1.port_b, cold1.ports[1]);
  connect(closed1.ports[1], tee1.port_3);
  connect(warm2.ports[1], before2.port_a);
  connect(before2.port_b, tee2.port_1);
  connect(tee2.port_2, after2.port_a);
  connect(after2.port_b, cold2.ports[1]);
  connect(closed2.ports[1], tee2.port_3);
  connect(wet3.ports[1], before3.port_a);
  connect(before3.port_b, separator3.port_a);
  connect(separator3.port_b, after3.port_a);
  connect(after3.port_b, steam3.ports[1]);
  connect(liquid3.ports[1], separator3.port_Liquid);
  annotation (experiment(StopTime=16, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of junctions with <code>energyDynamics</code> and <code>massDynamics = SteadyState</code>. The pressure on the left swings by 100 Pa around that on the right, so that the flow reverses four times.</p>
<ul>
<li>x[1]: temperature in a <code>TeeJunctionVolume</code> with water and nothing flowing at its side: 330 K, or 300 K while the flow is reversed.</li>
<li>x[2], x[3], x[4]: temperature, 1000 times the water content and 1000 times the trace substance in one with moist air.</li>
<li>x[5]: liquid that a <code>MoistureSeparator</code> takes out of wet steam [g/s].</li>
</ul>
<p>Status: validated (reference: what flows in fixes the content of the tees; mass and energy balance of the separator with the steam properties of CoolProp, for x[5] while the steam flows forward).</p>
</html>"));
end Junctions_SteadyReversal;
