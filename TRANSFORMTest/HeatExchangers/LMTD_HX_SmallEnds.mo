within TRANSFORMTest.HeatExchangers;
model LMTD_HX_SmallEnds
  "Log mean heat exchangers with almost equal temperatures at one end, also in reversed flow, from the default start values"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  parameter SI.ThermalConductance C_min=4184 "Heat capacity rate of the smaller stream, 1 kg/s";
  parameter SI.Time t_ref=1 "Unit of time";
  Real NTU=1 + 29*time/t_ref "Number of transfer units";
  model Streams "Two streams of water between boundaries"
    parameter SI.MassFlowRate m_flow_1 "Side 1, positive from port a to port b";
    parameter SI.MassFlowRate m_flow_2 "Side 2, positive from port a to port b";
    parameter SI.Temperature T_1 "Arriving fluid of side 1";
    parameter SI.Temperature T_2 "Arriving fluid of side 2";
    replaceable TRANSFORM.HeatExchangers.BaseClasses.Partial_LMTD_HX hx(
      redeclare package Medium_1 = Medium,
      redeclare package Medium_2 = Medium) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
    TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T a1(
      redeclare package Medium = Medium,
      m_flow=m_flow_1,
      T=T_1,
      nPorts=1) annotation (Placement(transformation(extent={{-60,20},{-40,40}})));
    TRANSFORM.Fluid.BoundaryConditions.Boundary_pT b1(
      redeclare package Medium = Medium,
      p=1e5,
      T=T_1,
      nPorts=1) annotation (Placement(transformation(extent={{60,20},{40,40}})));
    TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T a2(
      redeclare package Medium = Medium,
      m_flow=m_flow_2,
      T=T_2,
      nPorts=1) annotation (Placement(transformation(extent={{60,-40},{40,-20}})));
    TRANSFORM.Fluid.BoundaryConditions.Boundary_pT b2(
      redeclare package Medium = Medium,
      p=1e5,
      T=T_2,
      nPorts=1) annotation (Placement(transformation(extent={{-60,-40},{-40,-20}})));
  equation
    connect(a1.ports[1], hx.port_a1) annotation (Line(points={{-40,30},{-20,30},{-20,4},{-10,4}}, color={0,127,255}));
    connect(hx.port_b1, b1.ports[1]) annotation (Line(points={{10,4},{20,4},{20,30},{40,30}}, color={0,127,255}));
    connect(a2.ports[1], hx.port_a2) annotation (Line(points={{40,-30},{20,-30},{20,-4},{10,-4}}, color={0,127,255}));
    connect(hx.port_b2, b2.ports[1]) annotation (Line(points={{-10,-4},{-20,-4},{-20,-30},{-40,-30}}, color={0,127,255}));
  end Streams;
  Streams counter(
    m_flow_1=1,
    m_flow_2=2,
    T_1=360,
    T_2=290,
    redeclare TRANSFORM.HeatExchangers.LMTD_HX_Q hx(UA0=NTU*C_min)) "Counter flow in the design direction"
    annotation (Placement(transformation(extent={{-80,40},{-60,60}})));
  Streams reversed(
    m_flow_1=-1,
    m_flow_2=-3,
    T_1=290,
    T_2=350,
    redeclare TRANSFORM.HeatExchangers.LMTD_HX_Q hx(UA0=NTU*C_min)) "Both streams reversed, hot fluid on side 2"
    annotation (Placement(transformation(extent={{-40,40},{-20,60}})));
  Streams oneReversed(
    m_flow_1=1,
    m_flow_2=-4,
    T_1=370,
    T_2=300,
    redeclare TRANSFORM.HeatExchangers.LMTD_HX_Q hx(UA0=NTU*C_min)) "One stream reversed: parallel flow"
    annotation (Placement(transformation(extent={{0,40},{20,60}})));
  Streams givenHeat(
    m_flow_1=1,
    m_flow_2=2,
    T_1=360,
    T_2=290,
    redeclare TRANSFORM.HeatExchangers.LMTD_HX_UA hx(Q_flow0=effectiveness*C_min*(360 - 290))) "UA from the heat flow"
    annotation (Placement(transformation(extent={{-80,-20},{-60,0}})));
  Streams hardStart(
    m_flow_1=1,
    m_flow_2=-2,
    T_1=290,
    T_2=360,
    redeclare TRANSFORM.HeatExchangers.LMTD_HX_Q hx(UA0=(31 - NTU)*C_min)) "Parallel flow, many transfer units at the start, hot fluid on side 2"
    annotation (Placement(transformation(extent={{-40,-20},{-20,0}})));
  Real effectiveness=0.6 + 0.399*time/t_ref "Given heat flow over the largest possible one";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={counter.hx.Q_flow,reversed.hx.Q_flow,oneReversed.hx.Q_flow,givenHeat.hx.UA,counter.hx.sensor_T_b1.T,hardStart.hx.Q_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>TRANSFORM.HeatExchangers.LMTD_HX_Q</code> and <code>LMTD_HX_UA</code> where the two fluids have almost the same
temperature at one end. Water, the smaller stream 1 kg/s; the number of transfer units rises from 1 to 30. All start values are the defaults.</p>
<p>x[1]: heat flow in counter flow, 1 and 2 kg/s, 360 and 290 K. x[2]: both streams reversed, 1 and 3 kg/s, the hot fluid at 350 K on side 2.
x[3]: one of the streams reversed, so parallel flow, 1 and 4 kg/s, 370 and 300 K. x[4]: <code>UA</code> for a heat flow of 60 to 99.9 % of the largest
possible one, with the streams of x[1]. x[5]: outlet temperature of side 1 for x[1].
x[6]: parallel flow that starts with 30 transfer units and falls to 1, 1 and 2 kg/s, 290 and 360 K: the outlets are within 1 mK of each other
at the start, and the solver has to find that from its default start value.</p>
<p>Status: validated (reference: effectiveness of counter and parallel flow, calculated outside Modelica).</p>
</html>"));
end LMTD_HX_SmallEnds;
