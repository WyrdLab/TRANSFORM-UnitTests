within TRANSFORMTest.Fluid.Machines;
model TurboPump_Octants
  "The two turbo pumps with the same Radial pump data in all four quadrants of speed and flow"
  extends TRANSFORM.Icons.Example;
  // TurboPump (Suter curves h/(alpha^2+v^2) and beta/(alpha^2+v^2) against
  // theta = pi + atan2(v, alpha)) and TurboPump_homologouscurves (eight homologous tables,
  // h/alpha^2 or h/v^2 against v/alpha or alpha/v) describe the same pump in two forms. Each
  // cell runs both with their default Radial data and the same imposed speed and flow,
  // alpha = cos(phi) and v = sin(phi), with phi = atan2(v, alpha) ramped from phi_start to
  // phi_end, so alpha^2 + v^2 = 1. The water has a constant density d, and the pumps' nominal
  // density is 0.8*d, so the density ratio gamma = d/d_nominal is exactly 1.25 everywhere and
  // the flow imposed is V_flow_nominal*d*sin(phi). Cells 1, 2, 4 and 5 cross a diagonal
  // |v| = |alpha|, where the homologous pump switches between its alpha and v tables, so the
  // cells together use all eight homologous tables.
  //   unitTests.x: head ratio h and torque ratio beta of the homologous pump in each cell,
  //   compared with the baseline. Both pumps agree at the grid points of both tables (every
  //   360/88 deg of the angle) and are close between them; beta is gamma times the table value.
  // Not checked: zero speed (90, 270 deg), zero flow (0, 180 deg) and the two bands where the
  // Radial torque is zero (about 69.5-73.6 and 208.6-212.7 deg), where the pumps' energy
  // balance is singular; efficiency, the outlet temperature, other pump data sets.
  model Cell "Both pump models with speed and flow imposed along alpha^2 + v^2 = 1"
    package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
    parameter SI.Angle phi_start "Angle atan2(v, alpha) at the start";
    parameter SI.Angle phi_end "Angle atan2(v, alpha) at the end";
    parameter SI.Time duration = 100 "Time of the ramp from phi_start to phi_end";
    parameter SI.AngularVelocity omega_nominal = 157 "Design speed (1500 rpm)";
    parameter SI.MassFlowRate m_flow_nominal = 10 "Design mass flow rate";
    parameter SI.PressureDifference dp_nominal = 2e5 "Design pressure rise";
    parameter SI.Pressure p_out = 20e5
      "Outlet pressure, high enough to keep the inlet pressure positive at every head";
    parameter SI.Temperature T = 293.15 "Water temperature";
    parameter SI.Density d_nominal = 0.8*Medium.d_const
      "Pumps' nominal density; the density ratio is d_const/d_nominal = 1.25";
    SI.Angle phi = phi_start + (phi_end - phi_start)*time/duration "Angle atan2(v, alpha)";
    TRANSFORM.Fluid.Machines.TurboPump pumpS(redeclare package Medium = Medium,
      omega_nominal=omega_nominal, m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
      d_nominal=d_nominal, p_a_start=p_out - dp_nominal, p_b_start=p_out, T_a_start=T,
      m_flow_start=m_flow_nominal*sin(phi_start)) "Suter curves";
    TRANSFORM.Fluid.Machines.TurboPump_homologouscurves pumpH(redeclare package Medium = Medium,
      omega_nominal=omega_nominal, m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
      d_nominal=d_nominal, p_a_start=p_out - dp_nominal, p_b_start=p_out, T_a_start=T,
      m_flow_start=m_flow_nominal*sin(phi_start)) "Homologous curves";
    Modelica.Blocks.Sources.RealExpression omega(y=omega_nominal*cos(phi)) "Imposed speed";
    Modelica.Blocks.Sources.RealExpression m_flow(y=pumpS.V_flow_nominal*Medium.d_const*sin(phi))
      "Imposed mass flow rate";
    Modelica.Mechanics.Rotational.Sources.Speed speedS(exact=true);
    Modelica.Mechanics.Rotational.Sources.Speed speedH(exact=true);
    TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T inS(redeclare package Medium = Medium,
      use_m_flow_in=true, T=T, nPorts=1);
    TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T inH(redeclare package Medium = Medium,
      use_m_flow_in=true, T=T, nPorts=1);
    TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Medium,
      p=p_out, T=T, nPorts=2);
  equation
    connect(omega.y, speedS.w_ref);
    connect(omega.y, speedH.w_ref);
    connect(speedS.flange, pumpS.shaft);
    connect(speedH.flange, pumpH.shaft);
    connect(m_flow.y, inS.m_flow_in);
    connect(m_flow.y, inH.m_flow_in);
    connect(inS.ports[1], pumpS.port_a);
    connect(inH.ports[1], pumpH.port_a);
    connect(pumpS.port_b, outlet.ports[1]);
    connect(pumpH.port_b, outlet.ports[2]);
  end Cell;
  import Modelica.Units.Conversions.from_deg;
  Cell cell1(phi_start=from_deg(1), phi_end=from_deg(69)) "alpha > 0, v > 0";
  Cell cell2(phi_start=from_deg(91), phi_end=from_deg(179)) "alpha < 0, v > 0";
  Cell cell3(phi_start=from_deg(181), phi_end=from_deg(208)) "alpha < 0, v < 0";
  Cell cell4(phi_start=from_deg(214), phi_end=from_deg(269)) "alpha < 0, v < 0";
  Cell cell5(phi_start=from_deg(271), phi_end=from_deg(359)) "alpha > 0, v < 0";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=10, x={cell1.pumpH.h,
    cell1.pumpH.beta, cell2.pumpH.h, cell2.pumpH.beta, cell3.pumpH.h, cell3.pumpH.beta,
    cell4.pumpH.h, cell4.pumpH.beta, cell5.pumpH.h, cell5.pumpH.beta})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=100, Interval=0.1, __Dymola_Algorithm="Dassl"));
end TurboPump_Octants;
