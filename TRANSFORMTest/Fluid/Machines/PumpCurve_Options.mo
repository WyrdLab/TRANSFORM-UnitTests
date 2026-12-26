within TRANSFORMTest.Fluid.Machines;
model PumpCurve_Options
  "The opt-in choices of the pump curves: family A with them on gives family B's numbers"
  extends TRANSFORM.Icons.Example;
  // The same inputs go into the curves of both pump families (A: ClosureRelations.PumpCharacteristics,
  // used by Pump and Pump_wShaft; B: Machines.BaseClasses.PumpCharacteristics, used by Pump_Controlled
  // and Pump_Mechanical). Over one second the speed rises from 0.3 to 1.2 of nominal, the flow from
  // 0 to 1.6 of nominal and the water from 20 to 90 degC (density 998 to 965 kg/m3); the impeller
  // is 0.9 of nominal.
  //   effA: A's Efficiency.QuadraticCurve with useSpeedScaling = true. The eta_curve
  //         {0, 1, 0.5} rises above 1 between its points, so the bound at 1 is crossed.
  //   powA: A's Power.PerformanceCurve with useDensityScaling = true.
  //   powBh: B's Power.PerformanceCurve with useHomotopy = true.
  //   gapEta, gapW, gapWh: differences from B's classes with their defaults, 0 when right.
  //   effA0: A's Efficiency.QuadraticCurve with useSpeedScaling = false: the curve at the
  //          flow itself.
  replaceable package Medium = Modelica.Media.Water.StandardWater;
  parameter Modelica.Units.NonSI.AngularVelocity_rpm N_nominal=1500 "Nominal speed";
  parameter SI.Length diameter_nominal=0.3 "Nominal impeller diameter";
  parameter SI.VolumeFlowRate V_flow_nominal=0.01 "Nominal volume flow rate";
  parameter SI.Power W_nominal=1000 "Nominal power";
  parameter SI.Density d_nominal=998 "Nominal density";
  parameter Real eta_curve[3]={0, 1, 0.5} "Efficiency at 0, 1 and 1.5 of the nominal flow";
  parameter SI.Power W_curve[3]={0, 1, 2}*W_nominal "Power at 0, 1 and 1.5 of the nominal flow";
  Modelica.Units.NonSI.AngularVelocity_rpm N=N_nominal*(0.3 + 0.9*time) "Speed";
  SI.Length diameter=0.9*diameter_nominal "Impeller diameter";
  SI.VolumeFlowRate V_flow=1.6*V_flow_nominal*time "Volume flow rate";
  Medium.ThermodynamicState state=Medium.setState_pT(1e5, 293.15 + 70*time) "Water state";
  TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Efficiency.QuadraticCurve effA(
    redeclare package Medium = Medium, useSpeedScaling=true, state=state, V_flow=V_flow, N=N,
    diameter=diameter, N_nominal=N_nominal, diameter_nominal=diameter_nominal,
    V_flow_nominal=V_flow_nominal, V_flow_start=V_flow_nominal, eta_curve=eta_curve) "Family A, speed scaling on";
  TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Efficiency.QuadraticCurve effA0(
    redeclare package Medium = Medium, useSpeedScaling=false, state=state, V_flow=V_flow, N=N, diameter=diameter,
    N_nominal=N_nominal, diameter_nominal=diameter_nominal, V_flow_nominal=V_flow_nominal,
    V_flow_start=V_flow_nominal, eta_curve=eta_curve) "Family A, speed scaling off";
  TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency.QuadraticCurve effB(
    redeclare package Medium = Medium, state=state, V_flow=V_flow, N=N, diameter=diameter,
    N_nominal=N_nominal, diameter_nominal=diameter_nominal, V_flow_nominal=V_flow_nominal,
    V_flow_start=V_flow_nominal, eta_curve=eta_curve) "Family B";
  TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Power.PerformanceCurve powA(
    redeclare package Medium = Medium, useDensityScaling=true, state=state, V_flow=V_flow, N=N,
    diameter=diameter, N_nominal=N_nominal, diameter_nominal=diameter_nominal,
    V_flow_nominal=V_flow_nominal, V_flow_start=V_flow_nominal, W_nominal=W_nominal,
    d_nominal=d_nominal, m_flow=V_flow*d_nominal, W_curve=W_curve) "Family A, density scaling on";
  TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Power.PerformanceCurve powB(
    redeclare package Medium = Medium, state=state, V_flow=V_flow, N=N, diameter=diameter,
    N_nominal=N_nominal, diameter_nominal=diameter_nominal, V_flow_nominal=V_flow_nominal,
    V_flow_start=V_flow_nominal, W_nominal=W_nominal, d_nominal=d_nominal, W_curve=W_curve) "Family B";
  TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Power.PerformanceCurve powBh(
    redeclare package Medium = Medium, useHomotopy=true, state=state, V_flow=V_flow, N=N,
    diameter=diameter, N_nominal=N_nominal, diameter_nominal=diameter_nominal,
    V_flow_nominal=V_flow_nominal, V_flow_start=V_flow_nominal, W_nominal=W_nominal,
    d_nominal=d_nominal, W_curve=W_curve) "Family B, start-up form on";
  Real gapEta=effA.eta - effB.eta "Efficiency, A with speed scaling minus B";
  Real gapW=(powA.W - powB.W)/W_nominal "Power, A with density scaling minus B, over W_nominal";
  Real gapWh=(powBh.W - powB.W)/W_nominal "Power, B with the start-up form minus without";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={effA.eta, powA.W, gapEta, gapW, gapWh, effA0.eta})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.001, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: with their opt-in choices on, the efficiency and power curves of
<code>Pump</code> give the same numbers as those of <code>Pump_Controlled</code>.</p>
</html>"));
end PumpCurve_Options;
