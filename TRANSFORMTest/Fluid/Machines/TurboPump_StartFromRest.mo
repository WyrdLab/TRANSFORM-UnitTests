within TRANSFORMTest.Fluid.Machines;
model TurboPump_StartFromRest "The two turbo pumps at rest in a circuit without fluid inertia, then driven to their rated speed"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  parameter SI.AngularVelocity omega_nominal=120 "Rated speed";
  parameter SI.MassFlowRate m_flow_nominal=14 "Rated mass flow rate";
  parameter SI.PressureDifference dp_nominal=1.5e5 "Rated pressure rise";
  parameter SI.Length D=0.06 "Diameter of the orifices";
  parameter Real h_v2=0.125*(1 + 0.642661^2) "Head over flow squared, both relative, at alpha/v = 0.642661 of the set Radial";
  parameter Real zeta=h_v2*dp_nominal*Modelica.Constants.pi^2*D^4*Medium.d_const/(8*m_flow_nominal^2)
    "Loss coefficient that keeps the pumps at that point";
  inner Modelica.Fluid.System system;
  TRANSFORM.Fluid.Machines.TurboPump pumpS(redeclare package Medium = Medium,
    omega_nominal=omega_nominal, m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal, d_nominal=Medium.d_const,
    eta_nominal=0.75, p_a_start=3e5, p_b_start=3e5, m_flow_start=10) "Suter curves";
  TRANSFORM.Fluid.Machines.TurboPump_homologouscurves pumpH(redeclare package Medium = Medium,
    omega_nominal=omega_nominal, m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal, d_nominal=Medium.d_const,
    eta_nominal=0.75, p_a_start=3e5, p_b_start=3e5, m_flow_start=10) "Homologous curves";
  Modelica.Fluid.Fittings.SimpleGenericOrifice orifice[2](redeclare each package Medium = Medium,
    each diameter=D, each zeta=zeta, each m_flow_nominal=m_flow_nominal, each dp_nominal=dp_nominal);
  Modelica.Blocks.Sources.Ramp omega[2](each height=omega_nominal, each duration=5, startTime={4,1})
    "Shaft speeds, one after the other: an event of one pump would also update the other";
  Modelica.Mechanics.Rotational.Sources.Speed drive[2](each exact=true);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT tank(redeclare package Medium = Medium, p=3e5, T=300, nPorts=4);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={pumpS.m_flow,pumpH.m_flow,pumpS.tau,pumpH.tau})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(omega[1].y, drive[1].w_ref);
  connect(omega[2].y, drive[2].w_ref);
  connect(drive[1].flange, pumpS.shaft);
  connect(drive[2].flange, pumpH.shaft);
  connect(tank.ports[1], pumpS.port_a);
  connect(tank.ports[2], pumpH.port_a);
  connect(pumpS.port_b, orifice[1].port_a);
  connect(pumpH.port_b, orifice[2].port_a);
  connect(orifice[1].port_b, tank.ports[3]);
  connect(orifice[2].port_b, tank.ports[4]);
  annotation (experiment(StopTime=10, Interval=0.02, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Each pump works in a loop with an orifice whose pressure drop grows with the square of the flow. By the affinity laws the pump then stays at one point of its four-quadrant set, here <code>alpha/v = 0.642661</code>, a point of the published table: the flow is <code>alpha/0.642661</code> times the rated flow and the torque 0.40695 times the rated torque and the square of the relative flow, with <code>alpha</code> the relative speed. Shaft and water are at rest, then the speed rises to the rated speed in 5 s, of <code>TurboPump_homologouscurves</code> from 1 s and of <code>TurboPump</code> from 4 s.</p>
<ul>
<li>x[1], x[2]: mass flow rates of <code>TurboPump</code> and <code>TurboPump_homologouscurves</code>.</li>
<li>x[3], x[4]: their shaft torques.</li>
</ul>
<p>Status: validated (reference: affinity laws and the point of the published set by hand).</p>
</html>"));
end TurboPump_StartFromRest;
