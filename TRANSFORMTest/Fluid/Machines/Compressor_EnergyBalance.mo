within TRANSFORMTest.Fluid.Machines;
model Compressor_EnergyBalance
  "Compressor built on PartialCompressor: air at a fixed flow, constant isentropic efficiency, outlet pressure ramped"
  extends TRANSFORM.Icons.Example;
  // A compressor that extends TRANSFORM.Fluid.Machines.BaseClasses.PartialCompressor and adds its two
  // missing equations: a constant isentropic efficiency eta_is = 0.8 and an imposed flow of 2 kg/s.
  // Air with constant cp (an ideal gas, so Medium.isentropicEnthalpy is exact) enters at 1 bar and
  // 300 K; the outlet pressure is 1.5 bar until 10 s, then ramps to 3 bar at 90 s. The shaft turns at
  // a fixed speed. With eta_is = (h_is - h_in)/(h_out - h_in) the outlet temperature is
  // T_in*(1 + (PR^(R/cp) - 1)/eta_is), PR = p_out/p_in: 346.0 K at PR = 1.5, 438.2 K at PR = 3.
  //   unitTests.x: T_out, the outlet temperature; compressor.dh = h_out - h_in, positive in
  //   compression; compressor.Q_mech, the shaft power, = m_flow*dh: 92.5 kW at PR = 1.5, 277.8 kW at
  //   PR = 3 (m_flow is not 1 kg/s, so a balance without the flow rate would not match). Compared
  //   with the baseline.
  // On TRANSFORM main before the compressor fix the outlet was colder than the inlet (270.5 K at
  // PR = 1.5, 211.6 K at PR = 3) and Q_mech was negative: dh was eta_is*(h_is - h_in), the turbine
  // form, and was subtracted from the inlet enthalpy.
  // Not checked: reverse flow, a medium whose cp varies, eta_mech other than 1.
  package Medium "Air as an ideal gas with constant cp (Modelica.Media.Air.SimpleAir), valid to 600 K"
    extends Modelica.Media.Interfaces.PartialSimpleIdealGasMedium(
      mediumName="SimpleAir, 150-600 K",
      cp_const=1005.45,
      MM_const=0.0289651159,
      R_gas=Modelica.Constants.R/MM_const,
      eta_const=1.82e-5,
      lambda_const=0.026,
      T_min=150,
      T_max=600,
      fluidConstants=Modelica.Media.Air.SimpleAir.airConstants);
  end Medium;

  model Compressor "PartialCompressor with a constant isentropic efficiency and an imposed flow"
    extends TRANSFORM.Fluid.Machines.BaseClasses.PartialCompressor;
    parameter SI.Efficiency eta_is_fixed = 0.8 "Isentropic efficiency";
    parameter SI.MassFlowRate m_flow_fixed = 1 "Mass flow rate";
  equation
    eta_is = eta_is_fixed;
    m_flow = m_flow_fixed;
  end Compressor;

  parameter SI.Pressure p_in = 1e5 "Inlet pressure";
  parameter SI.Temperature T_in = 300 "Inlet temperature";
  parameter SI.MassFlowRate m_flow = 2 "Mass flow rate";

  Compressor compressor(redeclare package Medium = Medium, eta_mech=1, m_flow_fixed=m_flow,
    p_a_start=p_in, p_b_start=1.5e5, T_a_start=T_in, m_flow_start=m_flow);
  TRANSFORM.Electrical.PowerConverters.Generator_Basic shaftSpeed
    "Fixed shaft speed; takes or gives any torque";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet(redeclare package Medium = Medium,
    p=p_in, T=T_in, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Medium,
    use_p_in=true, T=T_in, nPorts=1);
  Modelica.Blocks.Sources.Ramp out(height=1.5e5, duration=80, offset=1.5e5, startTime=10)
    "Outlet pressure: 1.5 bar, ramped to 3 bar from 10 to 90 s";
  SI.Temperature T_out = Medium.temperature(Medium.setState_phX(compressor.port_b.p,
    compressor.port_b.h_outflow)) "Outlet temperature";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={T_out, compressor.dh,
    compressor.Q_mech})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(inlet.ports[1], compressor.port_a);
  connect(compressor.port_b, outlet.ports[1]);
  connect(out.y, outlet.p_in);
  connect(compressor.shaft_b, shaftSpeed.shaft);
  annotation (experiment(StopTime=100, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: a compressor built on <code>TRANSFORM.Fluid.Machines.BaseClasses.PartialCompressor</code>
heats the gas it compresses and takes positive shaft power; its outlet temperature follows the
isentropic efficiency.</p>
</html>"));
end Compressor_EnergyBalance;
