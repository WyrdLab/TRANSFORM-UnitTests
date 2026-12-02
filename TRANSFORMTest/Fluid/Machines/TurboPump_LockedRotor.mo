within TRANSFORMTest.Fluid.Machines;
model TurboPump_LockedRotor
  "The two turbo pumps held at zero speed with the flow forced through them"
  extends TRANSFORM.Icons.Example;
  // TurboPump (Suter curves) and TurboPump_homologouscurves, default Radial data and no volume,
  // each with its shaft held at zero speed (a locked rotor). The flow is imposed at port_a:
  // 0.2*m_flow_nominal until 5 s, then a ramp to -0.5*m_flow_nominal at 10 s, so it passes zero
  // at about 6.4 s; the outlet is a fixed pressure. The pumps start at zero speed with flow
  // through them, and the curves give the pressure change and the torque on the held shaft.
  //   unitTests.x: the pressure change dp and the shaft torque tau of each pump, compared with
  //   the baseline.
  // Not checked: the efficiencies (reported as 0 at zero speed), the outlet temperature (no
  // shaft power at zero speed).
  package Medium = Modelica.Media.Water.StandardWater;
  parameter SI.Pressure p_out = 10e5 "Outlet pressure";
  parameter SI.PressureDifference dp_nominal = 3e5 "Design pressure rise";
  parameter SI.MassFlowRate m_flow_nominal = 50 "Design mass flow rate";
  parameter SI.AngularVelocity omega_nominal = 157 "Design speed (1500 rpm)";
  parameter SI.Temperature T = 300 "Water temperature at both boundaries";
  TRANSFORM.Fluid.Machines.TurboPump pumpS(redeclare package Medium = Medium,
    omega_nominal=omega_nominal, m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    p_a_start=p_out, p_b_start=p_out, T_a_start=T, m_flow_start=0.2*m_flow_nominal)
    "Suter curves";
  TRANSFORM.Fluid.Machines.TurboPump_homologouscurves pumpH(redeclare package Medium = Medium,
    omega_nominal=omega_nominal, m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    p_a_start=p_out, p_b_start=p_out, T_a_start=T, m_flow_start=0.2*m_flow_nominal)
    "Homologous curves";
  Modelica.Blocks.Sources.Ramp m_flow(offset=0.2*m_flow_nominal, height=-0.7*m_flow_nominal,
    startTime=5, duration=5) "From 0.2*m_flow_nominal through 0 to -0.5*m_flow_nominal";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T srcS(redeclare package Medium = Medium,
    use_m_flow_in=true, T=T, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T srcH(redeclare package Medium = Medium,
    use_m_flow_in=true, T=T, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Medium,
    p=p_out, T=T, nPorts=2);
  Modelica.Mechanics.Rotational.Components.Fixed lockS "Holds the shaft of pumpS";
  Modelica.Mechanics.Rotational.Components.Fixed lockH "Holds the shaft of pumpH";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={pumpS.dp, pumpH.dp, pumpS.tau,
    pumpH.tau})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(m_flow.y, srcS.m_flow_in);
  connect(m_flow.y, srcH.m_flow_in);
  connect(srcS.ports[1], pumpS.port_a);
  connect(pumpS.port_b, outlet.ports[1]);
  connect(srcH.ports[1], pumpH.port_a);
  connect(pumpH.port_b, outlet.ports[2]);
  connect(lockS.flange, pumpS.shaft);
  connect(lockH.flange, pumpH.shaft);
  annotation (experiment(StopTime=20, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: <code>TRANSFORM.Fluid.Machines.TurboPump</code> and
<code>TurboPump_homologouscurves</code> run with a locked rotor (zero speed) and the flow forced
through zero.</p>
</html>"));
end TurboPump_LockedRotor;
