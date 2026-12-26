within TRANSFORMTest.HeatExchangers;
model LMTD_HX_SizeSmallEnds "UA and area from LMTD_HX_UA and LMTD_HX_A with less than 0.01 K left at one end"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  parameter SI.SpecificHeatCapacity cp=4184 "Of both streams";
  parameter SI.Time t_ref=1 "Unit of time";
  parameter SI.MassFlowRate m_flows_1[3]={1.2,3,2} "Side 1";
  parameter SI.MassFlowRate m_flows_2[3]={2.5,0.8,5} "Side 2";
  parameter SI.Temperature Ts_1[3]={360,300,355} "Arriving fluid of side 1";
  parameter SI.Temperature Ts_2[3]={290,345,305} "Arriving fluid of side 2";
  Real effectiveness[3]={0.99992 + 0.00007*time/t_ref,0.99991 + 0.00008*time/t_ref,(1 - 1e-4 + 9e-5*time/t_ref)/(1 + 2/5)}
    "Given heat flow over the largest possible one";
  TRANSFORM.HeatExchangers.LMTD_HX_UA hx_UA(
    redeclare package Medium_1 = Medium,
    redeclare package Medium_2 = Medium,
    Q_flow0=effectiveness[1]*m_flows_1[1]*cp*(Ts_1[1] - Ts_2[1])) "Counter flow" annotation (Placement(transformation(extent={{-10,40},{10,60}})));
  TRANSFORM.HeatExchangers.LMTD_HX_A hx_A(
    redeclare package Medium_1 = Medium,
    redeclare package Medium_2 = Medium,
    alpha_1=900,
    alpha_2=2500,
    Q_flow0=effectiveness[2]*m_flows_2[2]*cp*(Ts_1[2] - Ts_2[2])) "Counter flow, hot fluid on side 2" annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.HeatExchangers.LMTD_HX_UA hx_parallel(
    redeclare package Medium_1 = Medium,
    redeclare package Medium_2 = Medium,
    counterCurrent=false,
    Q_flow0=effectiveness[3]*m_flows_1[3]*cp*(Ts_1[3] - Ts_2[3])) "Parallel flow" annotation (Placement(transformation(extent={{-10,-60},{10,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T a1[3](
    redeclare each package Medium = Medium,
    m_flow=m_flows_1,
    T=Ts_1,
    each nPorts=1) annotation (Placement(transformation(extent={{-60,20},{-40,40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT b1[3](
    redeclare each package Medium = Medium,
    each p=1e5,
    T=Ts_1,
    each nPorts=1) annotation (Placement(transformation(extent={{60,20},{40,40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T a2[3](
    redeclare each package Medium = Medium,
    m_flow=m_flows_2,
    T=Ts_2,
    each nPorts=1) annotation (Placement(transformation(extent={{60,-40},{40,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT b2[3](
    redeclare each package Medium = Medium,
    each p=1e5,
    T=Ts_2,
    each nPorts=1) annotation (Placement(transformation(extent={{-60,-40},{-40,-20}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={hx_UA.UA,hx_A.surfaceArea,hx_parallel.UA})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(a1[1].ports[1], hx_UA.port_a1);
  connect(hx_UA.port_b1, b1[1].ports[1]);
  connect(a2[1].ports[1], hx_UA.port_a2);
  connect(hx_UA.port_b2, b2[1].ports[1]);
  connect(a1[2].ports[1], hx_A.port_a1);
  connect(hx_A.port_b1, b1[2].ports[1]);
  connect(a2[2].ports[1], hx_A.port_a2);
  connect(hx_A.port_b2, b2[2].ports[1]);
  connect(a1[3].ports[1], hx_parallel.port_a1);
  connect(hx_parallel.port_b1, b1[3].ports[1]);
  connect(a2[3].ports[1], hx_parallel.port_a2);
  connect(hx_parallel.port_b2, b2[3].ports[1]);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>TRANSFORM.HeatExchangers.LMTD_HX_UA</code> and <code>LMTD_HX_A</code> with a heat flow so close to the largest possible one that the
fluids at one end differ by less than 0.01 K. Water with a constant heat capacity.</p>
<p>x[1]: <code>UA</code> in counter flow, 1.2 and 2.5 kg/s, 360 and 290 K, for 99.992 to 99.999 % of the largest possible heat flow. x[2]: area in counter flow, 3 and
0.8 kg/s, 300 and 345 K, 900 and 2500 W/(m2.K), for 99.991 to 99.999 %. x[3]: <code>UA</code> in parallel flow, 2 and 5 kg/s, 355 and 305 K, for 99.99 to 99.999 % of the largest
heat flow of parallel flow.</p>
<p>Status: validated (reference: the number of transfer units of counter and parallel flow, calculated outside Modelica).</p>
</html>"));
end LMTD_HX_SizeSmallEnds;
