within TRANSFORMTest.Fluid.Machines;
model TurboPump_Density
  "The two turbo pumps at design speed and design volume flow with a gas lighter than at design"
  extends TRANSFORM.Icons.Example;
  // Both pump models run helium at their design speed and design volume flow
  // (m_flow = V_flow_nominal*d_in), so the speed ratio alpha and the flow ratio v are 1 and the
  // head ratio h is 1. The nominal density comes from the start values (400 K) while the inlet
  // is at 573.15 K and the same pressure, so the density ratio gamma = d_a/d_nominal is about
  // 400/573.15 = 0.70. At a similar operating point the efficiency is the design efficiency
  // (0.8) and the torque, like the pressure rise d_a*g*head, scales with gamma.
  //   unitTests.x: eta_actual and the shaft torque tau of each pump, compared with the baseline:
  //   eta_actual = 0.8 and tau = gamma*tau_nominal in both.
  // Not checked: any point away from the design point, the outlet temperature.
  package Medium = Modelica.Media.IdealGases.SingleGases.He;
  parameter SI.Pressure p_in = 4.8e6 "Inlet pressure";
  parameter SI.Temperature T_in = 573.15 "Inlet temperature";
  parameter SI.Temperature T_nominal = 400 "Temperature of the pumps' nominal density";
  parameter SI.AngularVelocity omega_nominal = 2200 "Design speed";
  parameter SI.MassFlowRate m_flow_nominal = 3.2 "Design mass flow rate";
  parameter SI.PressureDifference dp_nominal = 2e5 "Design pressure rise";
  parameter SI.Density d_in = Medium.density_pTX(p_in, T_in, Medium.reference_X)
    "Inlet density";
  TRANSFORM.Fluid.Machines.TurboPump pumpS(redeclare package Medium = Medium,
    omega_nominal=omega_nominal, m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    p_a_start=p_in, p_b_start=p_in + dp_nominal, T_a_start=T_nominal,
    m_flow_start=m_flow_nominal) "Suter curves";
  TRANSFORM.Fluid.Machines.TurboPump_homologouscurves pumpH(redeclare package Medium = Medium,
    omega_nominal=omega_nominal, m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    p_a_start=p_in, p_b_start=p_in + dp_nominal, T_a_start=T_nominal,
    m_flow_start=m_flow_nominal) "Homologous curves";
  Modelica.Blocks.Sources.RealExpression omega(y=omega_nominal) "Imposed speed";
  Modelica.Mechanics.Rotational.Sources.Speed speedS(exact=true);
  Modelica.Mechanics.Rotational.Sources.Speed speedH(exact=true);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet(redeclare package Medium = Medium,
    p=p_in, T=T_in, nPorts=2);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T outS(redeclare package Medium = Medium,
    m_flow=-pumpS.V_flow_nominal*d_in, T=T_in, nPorts=1) "Draws the design volume flow";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T outH(redeclare package Medium = Medium,
    m_flow=-pumpH.V_flow_nominal*d_in, T=T_in, nPorts=1) "Draws the design volume flow";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={pumpS.eta_actual,
    pumpH.eta_actual, pumpS.tau, pumpH.tau})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(omega.y, speedS.w_ref);
  connect(omega.y, speedH.w_ref);
  connect(speedS.flange, pumpS.shaft);
  connect(speedH.flange, pumpH.shaft);
  connect(inlet.ports[1], pumpS.port_a);
  connect(inlet.ports[2], pumpH.port_a);
  connect(pumpS.port_b, outS.ports[1]);
  connect(pumpH.port_b, outH.ports[1]);
  annotation (experiment(StopTime=1, __Dymola_Algorithm="Dassl"));
end TurboPump_Density;
