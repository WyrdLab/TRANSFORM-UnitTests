within TRANSFORMTest.HeatExchangers;
model Simple_HX_ReversedStart
  "Simple heat exchangers with start flows from port_b to port_a and of zero"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_1[4](
    redeclare each package Medium = Medium,
    each m_flow=0.3,
    each T=360,
    each nPorts=1)
    annotation (Placement(transformation(extent={{80,20},{60,40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_1[4](
    redeclare each package Medium = Medium,
    each p=2e5,
    each T=360,
    each nPorts=1)
    annotation (Placement(transformation(extent={{-80,20},{-60,40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_2[4](
    redeclare each package Medium = Medium,
    each m_flow=0.4,
    each T=300,
    each nPorts=1)
    annotation (Placement(transformation(extent={{-80,-40},{-60,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_2[4](
    redeclare each package Medium = Medium,
    each p=2e5,
    each T=300,
    each nPorts=1)
    annotation (Placement(transformation(extent={{80,-40},{60,-20}})));
  TRANSFORM.HeatExchangers.Simple_HX hx_UA(
    redeclare package Medium_1 = Medium,
    redeclare package Medium_2 = Medium,
    nV=2,
    V_1=0.001,
    V_2=0.001,
    UA=800,
    p_a_start_1=2e5,
    p_a_start_2=2e5,
    T_a_start_1=360,
    T_a_start_2=300,
    m_flow_start_1=-0.2,
    m_flow_start_2=-0.5,
    energyDynamics_1=Modelica.Fluid.Types.Dynamics.FixedInitial)
    annotation (Placement(transformation(extent={{-10,40},{10,60}})));
  TRANSFORM.HeatExchangers.Simple_HX_A hx_A(
    redeclare package Medium_1 = Medium,
    redeclare package Medium_2 = Medium,
    nV=2,
    V_1=0.001,
    V_2=0.001,
    surfaceArea=2,
    alpha_1=1000,
    alpha_2=2000,
    p_a_start_1=2e5,
    p_a_start_2=2e5,
    T_a_start_1=360,
    T_a_start_2=300,
    m_flow_start_1=-0.2,
    m_flow_start_2=-0.5,
    energyDynamics_1=Modelica.Fluid.Types.Dynamics.FixedInitial)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.HeatExchangers.Simple_HX hx_zero(
    redeclare package Medium_1 = Medium,
    redeclare package Medium_2 = Medium,
    nV=2,
    V_1=0.001,
    V_2=0.001,
    UA=800,
    p_a_start_1=2e5,
    p_a_start_2=2e5,
    T_a_start_1=360,
    T_a_start_2=300,
    energyDynamics_1=Modelica.Fluid.Types.Dynamics.FixedInitial) "Start flows left at zero"
    annotation (Placement(transformation(extent={{-10,-60},{10,-40}})));
  TRANSFORM.HeatExchangers.Simple_HX_A hx_A_zero(
    redeclare package Medium_1 = Medium,
    redeclare package Medium_2 = Medium,
    nV=2,
    V_1=0.001,
    V_2=0.001,
    surfaceArea=2,
    alpha_1=1000,
    alpha_2=2000,
    p_a_start_1=2e5,
    p_a_start_2=2e5,
    T_a_start_1=360,
    T_a_start_2=300,
    energyDynamics_1=Modelica.Fluid.Types.Dynamics.FixedInitial) "Start flows left at zero"
    annotation (Placement(transformation(extent={{-10,-100},{10,-80}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={hx_UA.port_b1.p - hx_UA.port_a1.p,hx_UA.port_b2.p - hx_UA.port_a2.p,hx_UA.Q_flow,
        hx_A.port_b1.p - hx_A.port_a1.p,hx_A.port_b2.p - hx_A.port_a2.p,hx_A.Q_flow,hx_zero.port_b1.p - hx_zero.port_a1.p,hx_zero.port_b2.p - hx_zero.port_a2.p,
        hx_A_zero.port_b1.p - hx_A_zero.port_a1.p + hx_A_zero.port_b2.p - hx_A_zero.port_a2.p})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(sink_1[1].ports[1], hx_UA.port_a1);
  connect(source_1[1].ports[1], hx_UA.port_b1);
  connect(sink_2[1].ports[1], hx_UA.port_a2);
  connect(source_2[1].ports[1], hx_UA.port_b2);
  connect(sink_1[2].ports[1], hx_A.port_a1);
  connect(source_1[2].ports[1], hx_A.port_b1);
  connect(sink_2[2].ports[1], hx_A.port_a2);
  connect(source_2[2].ports[1], hx_A.port_b2);
  connect(sink_1[3].ports[1], hx_zero.port_a1);
  connect(source_1[3].ports[1], hx_zero.port_b1);
  connect(sink_2[3].ports[1], hx_zero.port_a2);
  connect(source_2[3].ports[1], hx_zero.port_b2);
  connect(sink_1[4].ports[1], hx_A_zero.port_a1);
  connect(source_1[4].ports[1], hx_A_zero.port_b1);
  connect(sink_2[4].ports[1], hx_A_zero.port_a2);
  connect(source_2[4].ports[1], hx_A_zero.port_b2);
  annotation (experiment(StopTime=100, Interval=1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the preset pressure drop of <code>Simple_HX</code> and <code>Simple_HX_A</code>. Water, 0.3 kg/s at 360 K and 0.4 kg/s at
300 K, both from the port b to the port a. The start flows are -0.2 and -0.5 kg/s; in one more of each class they are left at zero.</p>
<p>x[1], x[2]: pressure drop of the two fluids in <code>Simple_HX</code>. x[3]: heat flow from fluid 1 to fluid 2. x[4] to x[6]: the same in
<code>Simple_HX_A</code>. x[7], x[8]: pressure drops with start flows of zero in <code>Simple_HX</code>. x[9]: their sum in <code>Simple_HX_A</code>.</p>
<p>Status: validated (reference: the default start pressure drop over the start flow times the flow, and at the end the steady heat
balance of two well-mixed volumes per fluid, by hand).</p>
</html>"));
end Simple_HX_ReversedStart;
