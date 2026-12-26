within TRANSFORMTest.Fluid.Machines;
model PumpEfficiency_LowSpeed "The default efficiency curves of both pump families follow the speed, down to rest"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater "Water";
  parameter Modelica.Units.NonSI.AngularVelocity_rpm N_nominal=1200 "Nominal speed";
  parameter SI.Length diameter_nominal=0.25 "Nominal impeller diameter";
  parameter SI.VolumeFlowRate V_flow_nominal=0.02 "Nominal volume flow rate";
  parameter Real eta_curve[3]={0.3,0.9,0.7} "Efficiency at 0, 1 and 1.5 times the nominal flow";
  Real n=max(0, 1 - 1.25*time) "Speed over its nominal value, 0 from 0.8 s on";
  Real n_back=0.5 + 0.5*time "Relative speed of the pumps that turn backwards";
  SI.VolumeFlowRate V_flow=0.8*V_flow_nominal*n "Similar operating points";
  Medium.ThermodynamicState state=Medium.setState_pT(2e5, 320) "Water state";
  TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Efficiency.QuadraticCurve etaA(
    redeclare package Medium = Medium, state=state, V_flow=V_flow, N=n*N_nominal, diameter=diameter_nominal, N_nominal=N_nominal,
    diameter_nominal=diameter_nominal, V_flow_nominal=V_flow_nominal, V_flow_start=V_flow_nominal, eta_curve=eta_curve) "Of Pump and Pump_wShaft";
  TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency.QuadraticCurve etaB(
    redeclare package Medium = Medium, state=state, V_flow=V_flow, N=n*N_nominal, diameter=diameter_nominal, N_nominal=N_nominal,
    diameter_nominal=diameter_nominal, V_flow_nominal=V_flow_nominal, V_flow_start=V_flow_nominal, eta_curve=eta_curve) "Of Pump_Controlled and Pump_Mechanical";
  TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency.QuadraticCurve_table etaB_table(
    redeclare package Medium = Medium, state=state, V_flow=V_flow, N=n*N_nominal, diameter=diameter_nominal, N_nominal=N_nominal,
    diameter_nominal=diameter_nominal, V_flow_nominal=V_flow_nominal, V_flow_start=V_flow_nominal,
    table=[0,eta_curve[1]; V_flow_nominal,eta_curve[2]; 1.5*V_flow_nominal,eta_curve[3]]) "The same with a table";
  TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Efficiency.QuadraticCurve etaDriven(
    redeclare package Medium = Medium, state=state, V_flow=1.2*V_flow_nominal, N=n*N_nominal, diameter=diameter_nominal, N_nominal=N_nominal,
    diameter_nominal=diameter_nominal, V_flow_nominal=V_flow_nominal, V_flow_start=V_flow_nominal, eta_curve=eta_curve) "Constant flow driven through the pump";
  TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Efficiency.QuadraticCurve etaA_back(
    redeclare package Medium = Medium, state=state, V_flow=-0.8*V_flow_nominal*n_back, N=-n_back*N_nominal, diameter=diameter_nominal, N_nominal=N_nominal,
    diameter_nominal=diameter_nominal, V_flow_nominal=V_flow_nominal, V_flow_start=V_flow_nominal, eta_curve=eta_curve) "Turning backwards";
  TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency.QuadraticCurve etaB_back(
    redeclare package Medium = Medium, state=state, V_flow=-0.8*V_flow_nominal*n_back, N=-n_back*N_nominal, diameter=diameter_nominal, N_nominal=N_nominal,
    diameter_nominal=diameter_nominal, V_flow_nominal=V_flow_nominal, V_flow_start=V_flow_nominal, eta_curve=eta_curve) "Turning backwards";
  TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency.QuadraticCurve_table etaB_table_back(
    redeclare package Medium = Medium, state=state, V_flow=-0.8*V_flow_nominal*n_back, N=-n_back*N_nominal, diameter=diameter_nominal, N_nominal=N_nominal,
    diameter_nominal=diameter_nominal, V_flow_nominal=V_flow_nominal, V_flow_start=V_flow_nominal,
    table=[0,eta_curve[1]; V_flow_nominal,eta_curve[2]; 1.5*V_flow_nominal,eta_curve[3]]) "Turning backwards";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={etaA.eta,etaB.eta,etaB_table.eta,etaDriven.eta,etaA_back.eta,etaB_back.eta,etaB_table_back.eta})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test of the default efficiency curves of the pumps while the speed falls to zero.</p>
<p>x[1]: curve of <code>Pump</code>, x[2] and x[3]: curves of <code>Pump_Controlled</code>, with a flow of 0.8 of the nominal one times the relative speed: the efficiency is the same at every speed. At rest there is no flow and the efficiency is that of the first point.
x[4]: curve of <code>Pump</code> with a constant flow, 1.2 times the nominal one; it stays at the last point where the relative speed is below 0.8.</p>
<p>x[5], x[6], x[7]: the three curves with speed and flow both backwards; the efficiency is that of the similar point forwards.</p>
<p>Status: validated (reference: affinity laws, and the parabola through the three points, by hand).</p>
</html>"));
end PumpEfficiency_LowSpeed;
