within TRANSFORMTest.Fluid.Machines;
model Compressor_StartFromRest "Compressors with a given flow and pressure ratio, driven from rest by a constant torque"
  extends TRANSFORM.Icons.Example;
  package Medium "Air as an ideal gas with constant cp, valid to 600 K"
    extends Modelica.Media.Interfaces.PartialSimpleIdealGasMedium(
      mediumName="SimpleAir, 150-600 K", cp_const=1005.45, MM_const=0.0289651159,
      R_gas=Modelica.Constants.R/MM_const, eta_const=1.82e-5, lambda_const=0.026,
      T_min=150, T_max=600, fluidConstants=Modelica.Media.Air.SimpleAir.airConstants);
  end Medium;
  model Compressor "PartialCompressor with a constant isentropic efficiency and a given flow"
    extends TRANSFORM.Fluid.Machines.BaseClasses.PartialCompressor;
    parameter SI.Efficiency eta_is_fixed=0.8 "Isentropic efficiency";
    parameter SI.MassFlowRate m_flow_fixed=1 "Mass flow rate";
  equation
    eta_is = eta_is_fixed;
    m_flow = m_flow_fixed;
  end Compressor;
  parameter SI.Pressure p_in=1e5 "Inlet pressure";
  parameter SI.Pressure p_out=2.2e5 "Outlet pressure";
  parameter SI.Temperature T_in=290 "Inlet temperature";
  parameter SI.MassFlowRate m_flow=3 "Mass flow rate";
  parameter SI.AngularVelocity omega_nominal=400 "Rated speed";
  Compressor strong(redeclare package Medium = Medium, eta_mech=0.9, eta_is_fixed=0.8, m_flow_fixed=m_flow,
    p_a_start=p_in, p_b_start=p_out, T_a_start=T_in, m_flow_start=m_flow, omega_small=omega_nominal)
    "Drive stronger than the torque of the compressor at any speed";
  Compressor weak(redeclare package Medium = Medium, eta_mech=0.9, eta_is_fixed=0.8, m_flow_fixed=m_flow,
    p_a_start=p_in, p_b_start=p_out, T_a_start=T_in, m_flow_start=m_flow, omega_small=omega_nominal)
    "Drive too weak to start the compressor";
  Compressor back(redeclare package Medium = Medium, eta_mech=0.9, eta_is_fixed=0.8, m_flow_fixed=m_flow,
    p_a_start=p_in, p_b_start=p_out, T_a_start=T_in, m_flow_start=m_flow, omega_small=omega_nominal)
    "Without a drive, turning backward at the start";
  Modelica.Mechanics.Rotational.Components.Inertia rotor[3](each J=6, w(start={0,0,-500}, each fixed=true),
    phi(each start=0, each fixed=true));
  Modelica.Mechanics.Rotational.Sources.ConstantTorque drive[2](tau_constant={1500,500});
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet(redeclare package Medium = Medium, p=p_in, T=T_in, nPorts=3);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Medium, p=p_out, T=T_in, nPorts=3);
  SI.Temperature T_out=Medium.temperature_phX(strong.port_b.p, strong.port_b.h_outflow, Medium.X_default)
    "Outlet temperature, that of the inlet at rest";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={rotor[1].w,rotor[2].w,rotor[3].w,T_out,strong.Q_mech})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(inlet.ports[1], strong.port_a);
  connect(inlet.ports[2], weak.port_a);
  connect(inlet.ports[3], back.port_a);
  connect(strong.port_b, outlet.ports[1]);
  connect(weak.port_b, outlet.ports[2]);
  connect(back.port_b, outlet.ports[3]);
  connect(drive[1].flange, rotor[1].flange_a);
  connect(drive[2].flange, rotor[2].flange_a);
  connect(rotor[1].flange_b, strong.shaft_a);
  connect(rotor[2].flange_b, weak.shaft_a);
  connect(rotor[3].flange_b, back.shaft_a);
  annotation (experiment(StopTime=6, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>With <code>u = omega/omega_small</code> and <code>P</code> the shaft power at full speed, the compressor takes the torque <code>P/omega_small*u*(3 - 2*u)</code> below <code>omega_small</code> and <code>P/omega</code> above; the enthalpy rise is <code>u^2*(3 - 2*u)</code> times the full one.</p>
<ul>
<li>x[1]: speed with a drive of more than 1.125 times <code>P/omega_small</code>.</li>
<li>x[2]: speed with a weaker drive: it settles where both torques are the same.</li>
<li>x[3]: a rotor that turns backward slows down.</li>
<li>x[4], x[5]: outlet temperature and fluid power of the first compressor.</li>
</ul>
<p>Status: validated (reference: the equation of motion integrated in Python, ideal gas).</p>
</html>"));
end Compressor_StartFromRest;
