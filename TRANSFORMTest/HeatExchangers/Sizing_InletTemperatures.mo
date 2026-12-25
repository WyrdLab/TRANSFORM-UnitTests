within TRANSFORMTest.HeatExchangers;
model Sizing_InletTemperatures "Effectiveness-NTU sizing with a large effectiveness, with stream 2 as the hot one and with outlets given"
  extends TRANSFORM.Icons.Example;
  package Sizing = TRANSFORM.HeatExchangers.Sizing;
  package Relations = TRANSFORM.HeatExchangers.ClosureRelations.Models.EffectivenessNTU_Relations;
  parameter SI.Time t_end=1 "Length of the run";
  Sizing.Sizing_EffectivenessNTU crossing(
    redeclare record CalcType = Sizing.Records.EffectivenessNTU_CalcType.Option1 (
      T_1_hot=450, m_flow_1=2, cp_1=2300, T_2_cold=290, m_flow_2=0.8, cp_2=4180, U=350, surfaceArea=12),
    redeclare model EffectivenessNTU = Relations.ConcentricTube (counterflow=true)) "Known area, stream 1 leaves colder than stream 2 leaves";
  record Inlets2 "Given: inlet temperatures if stream 2 is the hotter one"
    extends Sizing.Records.EffectivenessNTU_CalcType.PartialCalcType;
    SI.Temperature T_1_hot;
    parameter SI.Temperature T_1_cold;
    parameter SI.MassFlowRate m_flow_1;
    parameter SI.SpecificHeatCapacity cp_1;
    parameter SI.Temperature T_2_hot;
    SI.Temperature T_2_cold;
    parameter SI.MassFlowRate m_flow_2;
    parameter SI.SpecificHeatCapacity cp_2;
    SI.HeatFlowRate Q_flow;
    parameter SI.CoefficientOfHeatTransfer U;
    parameter SI.Area surfaceArea;
    Real epsilon;
    Real NTU;
  end Inlets2;
  Sizing.Sizing_EffectivenessNTU inlets(
    hotStream1=false,
    redeclare record CalcType = Inlets2 (
      T_1_cold=295, m_flow_1=1.5, cp_1=2100, T_2_hot=420, m_flow_2=0.9, cp_2=4200, U=280, surfaceArea=5),
    redeclare model EffectivenessNTU = Relations.ConcentricTube (counterflow=false)) "Known area and inlet temperatures, stream 2 is the hot one";
  Sizing.Sizing_EffectivenessNTU hot2(
    hotStream1=false,
    redeclare record CalcType = Sizing.Records.EffectivenessNTU_CalcType.Option2 (
      T_1_hot=375, T_1_cold=285, cp_1=4180, T_2_hot=430, T_2_cold=350, m_flow_2=0.7, cp_2=2300, U=410),
    redeclare model EffectivenessNTU = Relations.ConcentricTube (counterflow=true, epsilonMethod=false),
    inputNTU=false) "Known temperatures, stream 2 is the hot one";
  Sizing.Sizing_EffectivenessNTU outlets(
    hotStream1=false,
    redeclare record CalcType = Sizing.Records.EffectivenessNTU_CalcType.Option1 (
      T_1_hot=340, m_flow_1=1.1, cp_1=4180, T_2_cold=360, m_flow_2=1.7, cp_2=2000, U=330, surfaceArea=4),
    redeclare model EffectivenessNTU = Relations.ConcentricTube (counterflow=false)) "Known area and outlet temperatures, stream 2 is the hot one";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={crossing.calcType.T_1_cold,crossing.calcType.Q_flow,inlets.calcType.T_1_hot,inlets.calcType.Q_flow,
        hot2.calcType.surfaceArea,hot2.calcType.m_flow_1,outlets.calcType.T_1_cold,outlets.calcType.T_2_hot})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.02, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Sizing_EffectivenessNTU</code> and its parameter <code>hotStream1</code>.</p>
<p>x[1], x[2]: outlet temperature of stream 1 and heat flow rate of a counter flow exchanger of known area whose effectiveness times one plus the ratio of the heat capacity rates is above 1, so
that the hot stream leaves colder than the cold one leaves. x[3], x[4]: the same in parallel flow with stream 2 as the hot one, whose record gives <code>T_2_hot</code> and <code>T_1_cold</code>.
x[5], x[6]: area and mass flow rate of stream 1 of a counter flow exchanger with four given temperatures, stream 2 is the hot one. x[7], x[8]: inlet temperatures of a parallel flow
exchanger of known area whose outlet temperatures are given, stream 2 is the hot one. No value changes in time.</p>
<p>Status: validated (reference: the temperature equations of both streams along the exchanger, solved outside Modelica).</p>
</html>"));
end Sizing_InletTemperatures;
