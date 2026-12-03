within TRANSFORMTest.Fluid.Machines;
model PumpEfficiency_CurveEnds
  "The five quadratic efficiency characteristics, read from below their first to past their last flow point"
  extends TRANSFORM.Icons.Example;
  // The five quadratic efficiency characteristics of TRANSFORM, all with eta_curve = {0.1, 0.8, 0.5}
  // at V_flow_curve = {0, 1, 1.5}*V_flow_nominal (the tables hold the same points), at nominal speed
  // and impeller diameter. One volume flow ramp drives all five, from -0.2*V_flow_nominal at 0 s
  // (reverse flow) through zero (10 s), V_flow_nominal (60 s) and 1.5*V_flow_nominal (85 s) to
  // 2*V_flow_nominal at 110 s. Inside the data each gives the quadratic through the three points;
  // outside it each holds its end value: 0.1 in reverse flow, 0.5 past 1.5*V_flow_nominal.
  //   etaA: Fluid.ClosureRelations.PumpCharacteristics.Models.Efficiency.QuadraticCurve (Pump,
  //   Pump_wShaft). etaB, etaB_table: Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency
  //   QuadraticCurve and QuadraticCurve_table (Pump_Controlled, Pump_Mechanical). etaT, etaT_table:
  //   Fluid.Machines.BaseClasses.TurbineCharacteristics.Efficiency QuadraticCurve and
  //   QuadraticCurve_table. unitTests.x: the five efficiencies, compared with the baseline.
  // The data are not the classes' defaults on purpose: eta_curve[1] = 0.1 is not 0, so a value held
  // at the first point differs from one clamped at 0.
  // On TRANSFORM main before the curve-end fix, below zero flow all five jumped to 0.8 (the
  // highest point) and rose along the slope at zero flow; past 1.5*V_flow_nominal they dropped
  // from 0.5 to 0.1 (the lowest point) and fell along the slope at 1.5*V_flow_nominal: etaA went
  // negative there, the other four stopped at 0.
  // Not checked: speed and impeller diameter other than nominal, data whose curve is convex.
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;

  parameter SI.VolumeFlowRate V_flow_nominal = 0.1 "Nominal volume flow rate";
  parameter Real eta_curve[3](each unit="1") = {0.1, 0.8, 0.5}
    "Efficiency at 0, 1 and 1.5 times V_flow_nominal";
  parameter Modelica.Units.NonSI.AngularVelocity_rpm N_nominal = 1500 "Nominal speed";
  parameter SI.Length diameter_nominal = 0.3 "Nominal impeller diameter";
  parameter SI.Pressure p = 1e5 "Pressure";
  parameter SI.Temperature T = 300 "Temperature";
  final parameter Medium.ThermodynamicState state = Medium.setState_pT(p, T);

  Modelica.Blocks.Sources.Ramp V_flow(height=2.2*V_flow_nominal, duration=110,
    offset=-0.2*V_flow_nominal, startTime=0)
    "Volume flow: -0.2*V_flow_nominal at 0 s, ramped to 2*V_flow_nominal at 110 s";

  TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Efficiency.QuadraticCurve etaA(
    redeclare package Medium = Medium, state=state, V_flow=V_flow.y, N=N_nominal,
    diameter=diameter_nominal, N_nominal=N_nominal, diameter_nominal=diameter_nominal,
    V_flow_nominal=V_flow_nominal, V_flow_start=V_flow_nominal, eta_curve=eta_curve);
  TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency.QuadraticCurve etaB(
    redeclare package Medium = Medium, state=state, V_flow=V_flow.y, N=N_nominal,
    diameter=diameter_nominal, N_nominal=N_nominal, diameter_nominal=diameter_nominal,
    V_flow_nominal=V_flow_nominal, V_flow_start=V_flow_nominal, eta_curve=eta_curve);
  TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency.QuadraticCurve_table etaB_table(
    redeclare package Medium = Medium, state=state, V_flow=V_flow.y, N=N_nominal,
    diameter=diameter_nominal, N_nominal=N_nominal, diameter_nominal=diameter_nominal,
    V_flow_nominal=V_flow_nominal, V_flow_start=V_flow_nominal,
    table=[0, eta_curve[1]; V_flow_nominal, eta_curve[2]; 1.5*V_flow_nominal, eta_curve[3]]);
  TRANSFORM.Fluid.Machines.BaseClasses.TurbineCharacteristics.Efficiency.QuadraticCurve etaT(
    redeclare package Medium = Medium, state=state, V_flow=V_flow.y, N=N_nominal,
    diameter=diameter_nominal, N_nominal=N_nominal, diameter_nominal=diameter_nominal,
    V_flow_nominal=V_flow_nominal, V_flow_start=V_flow_nominal, eta_curve=eta_curve);
  TRANSFORM.Fluid.Machines.BaseClasses.TurbineCharacteristics.Efficiency.QuadraticCurve_table etaT_table(
    redeclare package Medium = Medium, state=state, V_flow=V_flow.y, N=N_nominal,
    diameter=diameter_nominal, N_nominal=N_nominal, diameter_nominal=diameter_nominal,
    V_flow_nominal=V_flow_nominal, V_flow_start=V_flow_nominal,
    table=[0, eta_curve[1]; V_flow_nominal, eta_curve[2]; 1.5*V_flow_nominal, eta_curve[3]]);

  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={etaA.eta, etaB.eta,
    etaB_table.eta, etaT.eta, etaT_table.eta})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=110, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: the quadratic efficiency characteristics of pumps and turbines hold their end
value where the flow leaves the curve's data, in reverse flow and past the last flow point.</p>
</html>"));
end PumpEfficiency_CurveEnds;
