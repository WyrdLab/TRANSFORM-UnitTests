within TRANSFORMTest.Fluid.FittingsAndResistances;
model Tee_SteadyStart "Tees with losses that store nothing start with water: one divides the flow, one combines two flows"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  // R is a number here on purpose: with a parameter of this model Dymola solves in another order, which never needs the guess under test
  model Resistance = TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance (redeclare package Medium = Medium, R=1e4);
  model Tee = TRANSFORM.Fluid.FittingsAndResistances.TeeJunctionVolumeLoss (redeclare package Medium = Medium, V=1e-4, d_run=0.025, d_branch=0.025,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState, massDynamics=Modelica.Fluid.Types.Dynamics.SteadyState, p_start=1e5, T_start=300);
  Modelica.Blocks.Sources.Ramp p_in(height=4e4, duration=10, offset=1.2e5) annotation (Placement(transformation(extent={{-100,70},{-80,90}})));
  // Dividing: port_1 is fed, 0.3 kg/s leave through the branch
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT supply1(redeclare package Medium = Medium, use_p_in=true, T=330, nPorts=1) annotation (Placement(transformation(extent={{-90,20},{-70,40}})));
  Resistance before1 annotation (Placement(transformation(extent={{-50,20},{-30,40}})));
  Tee divide annotation (Placement(transformation(extent={{-10,20},{10,40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T drawn1(redeclare package Medium = Medium, m_flow=-0.3, T=300, nPorts=1) annotation (Placement(transformation(extent={{-40,54},{-20,74}})));
  Resistance after1 annotation (Placement(transformation(extent={{30,20},{50,40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink1(redeclare package Medium = Medium, p=1e5, T=300, nPorts=1) annotation (Placement(transformation(extent={{90,20},{70,40}})));
  // Combining: port_2 is fed, 0.4 kg/s enter through the branch
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT supply2(redeclare package Medium = Medium, use_p_in=true, T=330, nPorts=1) annotation (Placement(transformation(extent={{-90,-60},{-70,-40}})));
  Resistance before2 annotation (Placement(transformation(extent={{-50,-60},{-30,-40}})));
  Tee combine annotation (Placement(transformation(extent={{10,-60},{-10,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T added2(redeclare package Medium = Medium, m_flow=0.4, T=300, nPorts=1) annotation (Placement(transformation(extent={{-40,-26},{-20,-6}})));
  Resistance after2 annotation (Placement(transformation(extent={{30,-60},{50,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink2(redeclare package Medium = Medium, p=1e5, T=300, nPorts=1) annotation (Placement(transformation(extent={{90,-60},{70,-40}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={before1.m_flow,before2.m_flow,combine.medium.T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(p_in.y, supply1.p_in) annotation (Line(points={{-79,80},{-76,80},{-76,60},{-96,60},{-96,38},{-92,38}}, color={0,0,127}));
  connect(p_in.y, supply2.p_in) annotation (Line(points={{-79,80},{-76,80},{-76,60},{-96,60},{-96,-42},{-92,-42}}, color={0,0,127}));
  connect(supply1.ports[1], before1.port_a) annotation (Line(points={{-70,30},{-47,30}}, color={0,127,255}));
  connect(before1.port_b, divide.port_1) annotation (Line(points={{-33,30},{-10,30}}, color={0,127,255}));
  connect(divide.port_2, after1.port_a) annotation (Line(points={{10,30},{33,30}}, color={0,127,255}));
  connect(after1.port_b, sink1.ports[1]) annotation (Line(points={{47,30},{70,30}}, color={0,127,255}));
  connect(drawn1.ports[1], divide.port_3) annotation (Line(points={{-20,64},{0,64},{0,40}}, color={0,127,255}));
  connect(supply2.ports[1], before2.port_a) annotation (Line(points={{-70,-50},{-47,-50}}, color={0,127,255}));
  connect(before2.port_b, combine.port_2) annotation (Line(points={{-33,-50},{-10,-50}}, color={0,127,255}));
  connect(combine.port_1, after2.port_a) annotation (Line(points={{10,-50},{33,-50}}, color={0,127,255}));
  connect(after2.port_b, sink2.ports[1]) annotation (Line(points={{47,-50},{70,-50}}, color={0,127,255}));
  connect(added2.ports[1], combine.port_3) annotation (Line(points={{-20,-16},{0,-16},{0,-40}}, color={0,127,255}));
  annotation (experiment(StopTime=10, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of the start with steady balances: the pressures of the legs are guessed from <code>p_start</code>.</p>
<p>x[1]: flow into the dividing tee, which gives 0.3 kg/s to its branch. x[2]: flow into the straight leg of the combining tee, which takes 0.4 kg/s from its branch. x[3]: temperature of the mixture there.</p>
<p>Status: validated (reference: equations of Crane for tees of 90 degrees, resistances and energy balance, by hand with the water properties of CoolProp).</p>
</html>"));
end Tee_SteadyStart;
