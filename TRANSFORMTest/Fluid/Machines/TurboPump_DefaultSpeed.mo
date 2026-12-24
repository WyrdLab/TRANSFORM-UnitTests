within TRANSFORMTest.Fluid.Machines;
model TurboPump_DefaultSpeed "The two turbo pumps with their default rated speed"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  parameter SI.Pressure p_in=2e5 "Inlet pressure";
  parameter SI.Temperature T_in=320 "Inlet temperature";
  parameter SI.PressureDifference dp_nominal=3e5 "Rated pressure rise";
  parameter SI.MassFlowRate m_flow_nominal=50 "Rated mass flow rate";
  parameter SI.Efficiency eta_nominal=0.75 "Rated efficiency";
  Real r=0.7 + 0.5*time "Speed and flow relative to the rated point";
  // omega_nominal is left at its default, 1500 rpm
  TRANSFORM.Fluid.Machines.TurboPump pumpS(redeclare package Medium = Medium,
    m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal, eta_nominal=eta_nominal,
    p_a_start=p_in, p_b_start=p_in + dp_nominal, T_a_start=T_in, m_flow_start=m_flow_nominal) "Suter curves";
  TRANSFORM.Fluid.Machines.TurboPump_homologouscurves pumpH(redeclare package Medium = Medium,
    m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal, eta_nominal=eta_nominal,
    p_a_start=p_in, p_b_start=p_in + dp_nominal, T_a_start=T_in, m_flow_start=m_flow_nominal) "Homologous curves";
  Modelica.Blocks.Sources.RealExpression omega(y=r*50*Modelica.Constants.pi) "25 revolutions per second at r = 1";
  Modelica.Mechanics.Rotational.Sources.Speed speedS(exact=true);
  Modelica.Mechanics.Rotational.Sources.Speed speedH(exact=true);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet(redeclare package Medium = Medium,
    p=p_in, T=T_in, nPorts=2);
  // The flow is 1e-6 above r, which keeps pumpH off the border of two of its curves
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T outS(redeclare package Medium = Medium,
    use_m_flow_in=true, T=T_in, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T outH(redeclare package Medium = Medium,
    use_m_flow_in=true, T=T_in, nPorts=1);
  Modelica.Blocks.Sources.RealExpression m_flow(y=-(1 + 1e-6)*r*m_flow_nominal) "Drawn from each pump";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={pumpS.port_b.p - pumpS.port_a.p,
    pumpH.port_b.p - pumpH.port_a.p,pumpS.shaft.tau,pumpH.shaft.tau})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(omega.y, speedS.w_ref);
  connect(omega.y, speedH.w_ref);
  connect(speedS.flange, pumpS.shaft);
  connect(speedH.flange, pumpH.shaft);
  connect(inlet.ports[1], pumpS.port_a);
  connect(inlet.ports[2], pumpH.port_a);
  connect(m_flow.y, outS.m_flow_in);
  connect(m_flow.y, outH.m_flow_in);
  connect(pumpS.port_b, outS.ports[1]);
  connect(pumpH.port_b, outH.ports[1]);
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the default <code>omega_nominal</code>, 1500 rpm. Speed and flow rise together from 0.7 to 1.2 times the rated values, so the affinity laws give the pressure rise and the torque: both follow the square of the speed.</p>
<p>x[1], x[2]: pressure rise with the Suter and with the homologous curves. x[3], x[4]: shaft torque of the same pumps.</p>
<p>Status: validated (reference: affinity laws, by hand).</p>
</html>"));
end TurboPump_DefaultSpeed;
