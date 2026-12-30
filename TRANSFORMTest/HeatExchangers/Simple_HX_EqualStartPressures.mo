within TRANSFORMTest.HeatExchangers;
model Simple_HX_EqualStartPressures
  "Simple heat exchangers with equal start pressures at inlet and outlet"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_1[2](
    redeclare each package Medium = Medium,
    each m_flow=0.3,
    each T=360,
    each nPorts=1)
    annotation (Placement(transformation(extent={{-80,20},{-60,40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_1[2](
    redeclare each package Medium = Medium,
    p={2e5,1.1e5},
    each T=360,
    each nPorts=1)
    annotation (Placement(transformation(extent={{80,20},{60,40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_2[2](
    redeclare each package Medium = Medium,
    each m_flow=0.4,
    each T=300,
    each nPorts=1)
    annotation (Placement(transformation(extent={{80,-40},{60,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink_2[2](
    redeclare each package Medium = Medium,
    each p=3e5,
    each T=300,
    each nPorts=1)
    annotation (Placement(transformation(extent={{-80,-40},{-60,-20}})));
  TRANSFORM.HeatExchangers.Simple_HX hx_UA(
    redeclare package Medium_1 = Medium,
    redeclare package Medium_2 = Medium,
    nV=2,
    V_1=0.001,
    V_2=0.001,
    UA=800,
    p_a_start_1=2e5,
    p_b_start_1=2e5,
    p_a_start_2=3e5,
    p_b_start_2=3e5,
    T_a_start_1=360,
    T_a_start_2=300,
    m_flow_start_1=0.2,
    m_flow_start_2=0.5)
    annotation (Placement(transformation(extent={{-10,30},{10,50}})));
  TRANSFORM.HeatExchangers.Simple_HX_A hx_A(
    redeclare package Medium_1 = Medium,
    redeclare package Medium_2 = Medium,
    nV=2,
    V_1=0.001,
    V_2=0.001,
    surfaceArea=2,
    alpha_1=1000,
    alpha_2=2000,
    p_a_start_1=TRANSFORM.Units.Conversions.Functions.Pressure_Pa.from_bar(1.1),
    p_b_start_1=1.1e5,
    p_a_start_2=3e5,
    p_b_start_2=3e5,
    T_a_start_1=360,
    T_a_start_2=300,
    m_flow_start_1=0.2,
    m_flow_start_2=2)
    annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={hx_UA.port_a1.p - hx_UA.port_b1.p,hx_UA.port_a2.p - hx_UA.port_b2.p,hx_UA.Q_flow,
        hx_A.port_a1.p - hx_A.port_b1.p,hx_A.port_a2.p - hx_A.port_b2.p,hx_A.Q_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source_1[1].ports[1], hx_UA.port_a1);
  connect(hx_UA.port_b1, sink_1[1].ports[1]);
  connect(source_2[1].ports[1], hx_UA.port_a2);
  connect(hx_UA.port_b2, sink_2[1].ports[1]);
  connect(source_1[2].ports[1], hx_A.port_a1);
  connect(hx_A.port_b1, sink_1[2].ports[1]);
  connect(source_2[2].ports[1], hx_A.port_a2);
  connect(hx_A.port_b2, sink_2[2].ports[1]);
  annotation (experiment(StopTime=100, Interval=1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the preset pressure drop of <code>Simple_HX</code> and <code>Simple_HX_A</code> with equal start pressures and a start
flow. Water, 0.3 kg/s at 360 K and 0.4 kg/s at 300 K in counter flow; the start flows are 0.2 and 0.5 kg/s in <code>Simple_HX</code>, 0.2 and
2 kg/s in <code>Simple_HX_A</code>. There the start pressures of fluid 1 are equal only up to rounding.</p>
<p>x[1], x[2]: pressure drop of the two fluids in <code>Simple_HX</code>. x[3]: heat flow from fluid 1 to fluid 2. x[4] to x[6]: the same in
<code>Simple_HX_A</code>.</p>
<p>Status: validated (reference: 1 Pa/(kg/s), or 1 Pa over the start flow if that is above 1 kg/s, times the flow, and at the end the steady heat balance of two well-mixed
volumes per fluid with the steam tables, by hand).</p>
</html>"));
end Simple_HX_EqualStartPressures;
