within TRANSFORMTest.HeatExchangers;
model LMTD_HX_VaryingInputs "LMTD_HX_Q in parallel flow with flows and UA that change with time, from the default start values"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  parameter SI.Time t_ref=1 "Unit of time";
  parameter SI.MassFlowRate m_flows_1[3]={9,12,-2.4} "Side 1 at the start, positive from port a to port b";
  parameter SI.MassFlowRate m_flows_2[3]={2.3,7,-7} "Side 2 at the start, positive from port a to port b";
  parameter SI.Temperature Ts_1[3]={362,360,310} "Arriving fluid of side 1";
  parameter SI.Temperature Ts_2[3]={356,290,356} "Arriving fluid of side 2";
  parameter SI.ThermalConductance UAs[3]=4184*{32*2.3,190*7,180*2.4} "At the start";
  TRANSFORM.HeatExchangers.LMTD_HX_Q hx[3](
    redeclare each package Medium_1 = Medium,
    redeclare each package Medium_2 = Medium,
    each counterCurrent=false,
    UA0=UAs*(1 - 0.2*time/t_ref)^0.8) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T a1[3](
    redeclare each package Medium = Medium,
    each use_m_flow_in=true,
    m_flow_in=m_flows_1*(1 - 0.2*time/t_ref),
    T=Ts_1,
    each nPorts=1) annotation (Placement(transformation(extent={{-60,20},{-40,40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT b1[3](
    redeclare each package Medium = Medium,
    each p=1e5,
    T=Ts_1,
    each nPorts=1) annotation (Placement(transformation(extent={{60,20},{40,40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T a2[3](
    redeclare each package Medium = Medium,
    each use_m_flow_in=true,
    m_flow_in=m_flows_2*(1 - 0.1*time/t_ref),
    T=Ts_2,
    each nPorts=1) annotation (Placement(transformation(extent={{60,-40},{40,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT b2[3](
    redeclare each package Medium = Medium,
    each p=1e5,
    T=Ts_2,
    each nPorts=1) annotation (Placement(transformation(extent={{-60,-40},{-40,-20}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x=hx.Q_flow)
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(a1.ports[1], hx.port_a1) annotation (Line(points={{-40,30},{-20,30},{-20,4},{-10,4}}, color={0,127,255}));
  connect(hx.port_b1, b1.ports[1]) annotation (Line(points={{10,4},{20,4},{20,30},{40,30}}, color={0,127,255}));
  connect(a2.ports[1], hx.port_a2) annotation (Line(points={{40,-30},{20,-30},{20,-4},{10,-4}}, color={0,127,255}));
  connect(hx.port_b2, b2.ports[1]) annotation (Line(points={{-10,-4},{-20,-4},{-20,-30},{-40,-30}}, color={0,127,255}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>TRANSFORM.HeatExchangers.LMTD_HX_Q</code> in parallel flow with many transfer units, where the flows and <code>UA0</code>
change with time. The solver then has to find the start itself, from the default start values. Water; the flow of side 1 falls by 20 %, that of side 2 by 10 %
and <code>UA0</code> with the flow of side 1 to the power 0.8.</p>
<p>x[1]: heat flow for 9 and 2.3 kg/s, 362 and 356 K and 32 transfer units at the start. x[2]: 12 and 7 kg/s, 360 and 290 K, 190 transfer units.
x[3]: 2.4 and 7 kg/s, both reversed, 310 and 356 K, 180 transfer units.</p>
<p>Status: validated (reference: effectiveness of parallel flow, calculated outside Modelica).</p>
</html>"));
end LMTD_HX_VaryingInputs;
