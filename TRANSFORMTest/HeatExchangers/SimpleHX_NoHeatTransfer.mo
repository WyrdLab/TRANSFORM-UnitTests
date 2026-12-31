within TRANSFORMTest.HeatExchangers;
model SimpleHX_NoHeatTransfer "Simple heat exchangers without heat transfer at the start"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  Real running=min(1, max(0, (time - 20)/20)) "Heat transfer over its final value";
  TRANSFORM.HeatExchangers.Simple_HX hx(
    redeclare package Medium_1 = Medium,
    redeclare package Medium_2 = Medium,
    nV=3,
    V_1=0.005,
    V_2=0.005,
    UA=6000*running,
    p_a_start_1=2e5,
    T_a_start_1=370,
    m_flow_start_1=1,
    p_a_start_2=2e5,
    T_a_start_2=300,
    m_flow_start_2=1.5) "Conductance given" annotation (Placement(transformation(extent={{-20,20},{20,60}})));
  TRANSFORM.HeatExchangers.Simple_HX_A hxA(
    redeclare package Medium_1 = Medium,
    redeclare package Medium_2 = Medium,
    nV=3,
    V_1=0.005,
    V_2=0.005,
    surfaceArea=2.5,
    alpha_1=4000*running,
    alpha_2=6000*running,
    p_a_start_1=2e5,
    T_a_start_1=370,
    m_flow_start_1=1,
    p_a_start_2=2e5,
    T_a_start_2=300,
    m_flow_start_2=1.5) "Area and coefficients given" annotation (Placement(transformation(extent={{-20,-60},{20,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T in_1[2](
    redeclare package Medium = Medium,
    each m_flow=1,
    each T=370,
    each nPorts=1) annotation (Placement(transformation(extent={{-80,0},{-60,20}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT out_1[2](
    redeclare package Medium = Medium,
    each p=2e5,
    each T=370,
    each nPorts=1) annotation (Placement(transformation(extent={{80,0},{60,20}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T in_2[2](
    redeclare package Medium = Medium,
    each m_flow=1.5,
    each T=300,
    each nPorts=1) annotation (Placement(transformation(extent={{80,-30},{60,-10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT out_2[2](
    redeclare package Medium = Medium,
    each p=2e5,
    each T=300,
    each nPorts=1) annotation (Placement(transformation(extent={{-80,-30},{-60,-10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={hx.Q_flow,hxA.Q_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(in_1[1].ports[1], hx.port_a1);
  connect(hx.port_b1, out_1[1].ports[1]);
  connect(in_2[1].ports[1], hx.port_a2);
  connect(hx.port_b2, out_2[1].ports[1]);
  connect(in_1[2].ports[1], hxA.port_a1);
  connect(hxA.port_b1, out_1[2].ports[1]);
  connect(in_2[2].ports[1], hxA.port_a2);
  connect(hxA.port_b2, out_2[2].ports[1]);
  annotation (experiment(StopTime=500, Interval=1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Simple_HX</code> and <code>Simple_HX_A</code>: two streams of water in counter flow, three volumes each. The conductance of the
first and the heat transfer coefficients of the second are zero until 20 s, so no heat is exchanged, and constant from 40 s. The area and the coefficients of the second
give the conductance of the first.</p>
<p>x[1], x[2]: heat flow from fluid 1 to fluid 2 of the two.</p>
<p>Status: validated (reference: balances of the volumes, solved outside Modelica).</p>
</html>"));
end SimpleHX_NoHeatTransfer;
