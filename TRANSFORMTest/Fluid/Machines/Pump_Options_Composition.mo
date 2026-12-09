within TRANSFORMTest.Fluid.Machines;
model Pump_Options_Composition
  "Pump_Controlled with a fluid volume in a two-substance gas: the held composition lags the inlet as a mixing volume's does"
  extends TRANSFORM.Icons.Example;
  // Two lines with the same flow, imposed by the pumps (controlType = "m_flow"), from an inlet
  // at p_in to an outlet at p_out, in air as a mixture of nitrogen and oxygen. Line V: a
  // Pump_Controlled with a fluid volume V (pumpV). Line 0: a Pump_Controlled without one (pump0)
  // followed by a SimpleVolume of the same volume (vol) and a small resistance. From 5 s to 6 s
  // the nitrogen fraction of the gas entering both lines falls from X_N2_a to X_N2_b. The held
  // gas of pumpV mixes as vol's does, so their compositions follow the same lag; the two lines
  // differ only by the resistance's 10 Pa.
  //   unitTests.x[1]: the nitrogen fraction of the gas held in pumpV, compared with the
  //   baseline.
  //   unitTests.x[2]: its difference from vol's; must stay within +-dX_tol.
  //   unitTests.x[3]: the nitrogen mass held in pumpV, compared with the baseline.
  //   unitTests.x[4]: the nitrogen balance error of pumpV, mXi - mXi(0) minus the time integral
  //   of the nitrogen flows in; must stay within +-mXi_tol.
  // Not checked: flow reversal, extra fluid ports, a steady-state mass balance.
  package Medium = Modelica.Media.IdealGases.MixtureGases.CombustionAir;
  parameter SI.Pressure p_in = 10e5 "Inlet pressure";
  parameter SI.PressureDifference dp = 1e4 "Pressure rise";
  parameter SI.MassFlowRate m_flow = 1 "Mass flow rate of each line";
  parameter SI.Temperature T = 300 "Gas temperature at the boundaries";
  parameter SI.Volume V = 0.1 "Fluid volume of pumpV and vol";
  parameter SI.MassFraction X_N2_a = 0.768 "Nitrogen fraction entering before 5 s";
  parameter SI.MassFraction X_N2_b = 0.5 "Nitrogen fraction entering after 6 s";
  parameter SI.MassFraction dX_tol = 1e-4 "Bound of unitTests.x[2]";
  parameter SI.Mass mXi_tol = 1e-5 "Bound of unitTests.x[4]";
  final parameter SI.Density d_nominal = Medium.density_pTX(p_in, T, {X_N2_a, 1 - X_N2_a})
    "Density at the inlet before 5 s";
  TRANSFORM.Fluid.Machines.Pump_Controlled pumpV(redeclare package Medium = Medium,
    controlType="m_flow", m_flow_input=m_flow, m_flow_nominal=m_flow, dp_nominal=dp,
    d_nominal=d_nominal, V=V, p_a_start=p_in, p_b_start=p_in + dp, T_a_start=T, T_b_start=T,
    X_start={X_N2_a, 1 - X_N2_a}, m_flow_start=m_flow,
    redeclare model EfficiencyChar =
      TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency.Constant (
      eta_constant=0.7)) "With a volume";
  TRANSFORM.Fluid.Machines.Pump_Controlled pump0(redeclare package Medium = Medium,
    controlType="m_flow", m_flow_input=m_flow, m_flow_nominal=m_flow, dp_nominal=dp,
    d_nominal=d_nominal, p_a_start=p_in, p_b_start=p_in + dp, T_a_start=T,
    X_start={X_N2_a, 1 - X_N2_a}, m_flow_start=m_flow,
    redeclare model EfficiencyChar =
      TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency.Constant (
      eta_constant=0.7)) "Without a volume";
  TRANSFORM.Fluid.Volumes.SimpleVolume vol(redeclare package Medium = Medium,
    redeclare model Geometry =
      TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=V),
    p_start=p_in + dp, T_start=T, X_start={X_N2_a, 1 - X_N2_a}) "Mixing volume after pump0";
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance res(redeclare package Medium =
        Medium, R=10) "Between vol and the outlet";
  Modelica.Blocks.Sources.Ramp X_N2(height=X_N2_b - X_N2_a, offset=X_N2_a, duration=1,
    startTime=5) "Nitrogen fraction entering";
  Modelica.Blocks.Sources.RealExpression X_in[2](y={X_N2.y, 1 - X_N2.y}) "Composition entering";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet(redeclare package Medium = Medium,
    use_X_in=true, p=p_in, T=T, nPorts=2);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Medium,
    p=p_in + dp, T=T, nPorts=2);
  // Nitrogen balance of pumpV. The flow never reverses at port_a; at port_b it could, when the
  // held gas contracts, so the nitrogen entering there is the outlet's.
  SI.MassFlowRate mXi_flow = pumpV.port_a.m_flow*inlet.ports[1].Xi_outflow[1]
    + pumpV.port_b.m_flow*noEvent(if pumpV.port_b.m_flow > 0 then outlet.ports[1].Xi_outflow[1]
    else pumpV.port_b.Xi_outflow[1]) "Nitrogen into pumpV";
  Real mXi_in(unit="kg", start=0, fixed=true) "Nitrogen into pumpV since the start";
  parameter SI.Mass mXi0(fixed=false) "Nitrogen held in pumpV at the start";
  Real dmXi(unit="kg") = pumpV.mXi[1] - mXi0 - mXi_in "Nitrogen balance error";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={pumpV.medium.Xi[1],
    pumpV.medium.Xi[1] - vol.medium.Xi[1], pumpV.mXi[1], dmXi})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
initial equation
  mXi0 = pumpV.mXi[1];
equation
  der(mXi_in) = mXi_flow;
  connect(X_in.y, inlet.X_in);
  connect(inlet.ports[1], pumpV.port_a);
  connect(pumpV.port_b, outlet.ports[1]);
  connect(inlet.ports[2], pump0.port_a);
  connect(pump0.port_b, vol.port_a);
  connect(vol.port_b, res.port_a);
  connect(res.port_b, outlet.ports[2]);
  annotation (experiment(StopTime=20, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: the composition held by <code>TRANSFORM.Fluid.Machines.Pump_Controlled</code>
with a fluid volume, against a <code>SimpleVolume</code> of the same size.</p>
</html>"));
end Pump_Options_Composition;
