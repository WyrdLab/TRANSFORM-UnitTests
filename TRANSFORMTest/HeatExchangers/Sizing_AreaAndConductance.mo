within TRANSFORMTest.HeatExchangers;
model Sizing_AreaAndConductance "Area, conductance, flow rate and outlet temperatures of exchangers whose heat or area is given"
  extends TRANSFORM.Icons.Example;
  package Oil = Modelica.Media.Water.ConstantPropertyLiquidWater (mediumName="Engine oil, constant cp", cp_const=2100, cv_const=2100);
  package Water = Modelica.Media.Water.ConstantPropertyLiquidWater (mediumName="Water, constant cp", cp_const=4200, cv_const=4200);
  package Sizing = TRANSFORM.HeatExchangers.Sizing;
  package Relations = TRANSFORM.HeatExchangers.ClosureRelations.Models.EffectivenessNTU_Relations;
  parameter SI.Time t_end=1 "Length of the run";
  model Pair "Two streams between their inlet temperatures and an outlet pressure"
    parameter Boolean counterCurrent;
    parameter SI.Temperature T_1 "Inlet of the oil";
    parameter SI.Temperature T_2 "Inlet of the water";
    replaceable model Exchanger = TRANSFORM.HeatExchangers.LMTD_HX_UA constrainedby TRANSFORM.HeatExchangers.BaseClasses.Partial_LMTD_HX;
    Exchanger hx(
      redeclare package Medium_1 = Oil,
      redeclare package Medium_2 = Water,
      counterCurrent=counterCurrent,
      m_flow_start_1=0.2,
      m_flow_start_2=0.15);
    TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T in_1(redeclare package Medium = Oil, m_flow=0.2, T=T_1, nPorts=1);
    TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T in_2(redeclare package Medium = Water, m_flow=0.15, T=T_2, nPorts=1);
    TRANSFORM.Fluid.BoundaryConditions.Boundary_pT out_1(redeclare package Medium = Oil, p=1e5, T=T_1, nPorts=1);
    TRANSFORM.Fluid.BoundaryConditions.Boundary_pT out_2(redeclare package Medium = Water, p=1e5, T=T_2, nPorts=1);
  equation
    connect(in_1.ports[1], hx.port_a1);
    connect(hx.port_b1, out_1.ports[1]);
    connect(in_2.ports[1], hx.port_a2);
    connect(hx.port_b2, out_2.ports[1]);
  end Pair;
  Pair area(
    counterCurrent=true,
    T_1=380,
    T_2=300,
    redeclare model Exchanger = TRANSFORM.HeatExchangers.LMTD_HX_A (
      Q_flow0=8000 + 9000*time/t_end, alpha_1=300, alpha_2=1500)) "Counter flow, oil is the hot side";
  Pair conductance(
    counterCurrent=false,
    T_1=300,
    T_2=370,
    redeclare model Exchanger = TRANSFORM.HeatExchangers.LMTD_HX_UA (
      Q_flow0=-5000 - 8000*time/t_end)) "Parallel flow, oil is the cold side";
  Sizing.Sizing_EffectivenessNTU rating(
    redeclare record CalcType = Sizing.Records.EffectivenessNTU_CalcType.Option1 (
      T_1_hot=450, m_flow_1=2, cp_1=2300, T_2_cold=290, m_flow_2=0.8, cp_2=4180, U=350, surfaceArea=7),
    redeclare model EffectivenessNTU = Relations.ConcentricTube (counterflow=true)) "Known area, counter flow, smaller rate in stream 2";
  Sizing.Sizing_EffectivenessNTU sizing(
    redeclare record CalcType = Sizing.Records.EffectivenessNTU_CalcType.Option2 (
      T_1_hot=430, T_1_cold=370, cp_1=2300, T_2_hot=340, T_2_cold=290, m_flow_2=0.8, cp_2=4180, U=350),
    redeclare model EffectivenessNTU = Relations.ConcentricTube (counterflow=false, epsilonMethod=false),
    inputNTU=false) "Known temperatures, parallel flow, smaller rate in stream 1";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={area.hx.surfaceArea,area.hx.sensor_T_b2.T,conductance.hx.UA,conductance.hx.sensor_T_b1.T,rating.calcType.T_1_cold,
        rating.calcType.Q_flow,sizing.calcType.surfaceArea,sizing.calcType.m_flow_1})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.02, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>LMTD_HX_A</code>, <code>LMTD_HX_UA</code> and <code>Sizing_EffectivenessNTU</code>.</p>
<p>x[1], x[2]: area and outlet temperature of side 2 of a counter flow exchanger of oil and water with unequal heat transfer coefficients that has to pass 8 to 17 kW. x[3], x[4]: conductance and outlet
temperature of side 1 in parallel flow, where the heat goes from side 2 to side 1. x[5], x[6]: outlet temperature of stream 1 and heat flow rate of a counter flow exchanger of known area.
x[7], x[8]: area and mass flow rate of stream 1 of a parallel flow exchanger with four given temperatures. The last four values do not change in time.</p>
<p>Status: validated (reference: the temperature equations of both streams along the exchanger, solved outside Modelica).</p>
</html>"));
end Sizing_AreaAndConductance;
