within TRANSFORMTest.Fluid.Machines;
model Pump_FourQuadrant_Wylie
  "Pump_FourQuadrant through the pump power failure of Wylie & Streeter (1978), Appendix E"
  extends TRANSFORM.Icons.Example;
  // The published case: Wylie, E.B. and Streeter, V.L., Fluid Transients, McGraw-Hill, 1978,
  // Appendix E, the program run of Figs. E-2 (input) and E-3 (printed results). A 720 rpm, 10 cfs,
  // 72 ft pump (Ns = 7600, US units) loses its motor at t = 0 and coasts down on its inertia while
  // its discharge valve closes on a printed schedule and a check-valved bypass from the suction to
  // the discharge side opens as the pump head falls. The flow falls to nearly zero by 6.6 s; there
  // is no reverse flow and no reverse rotation. Inputs from the input cards, English units
  // converted: QR 10 cfs, HR 72 ft, NR 720 rpm, TR 800 lb.ft, WR2 1000 lb.ft2, pipes 1.5 ft
  // (discharge) and 1.75 ft (suction) in diameter, Darcy f = 0.02, reservoirs at 100 ft and 50 ft,
  // valve loss KDV = 0.25 and bypass loss KCV = 2 velocity heads; pipe lengths 2000 ft and 1800 ft
  // follow from the program's reach length (wave speed times time step) and reproduce its printed
  // heads at t = 0. The pump has the rated point only, with the book's own Ns = 7600 Suter data
  // (NondimensionalCurves.Mixed, equal to the book's table), and no shaft friction (c0 = c1 = c2 =
  // 0, the default), as in the book.
  // The model differs from the book's in one way: both pipes form one rigid water column (their
  // inertia and friction, LineInertia), where the book's pipes are elastic (wave travel 0.5 s
  // against an 8-s event); this leaves the book's +-2-3 ft ripple out of the heads. The comparison
  // stops at 7.0 s: from 7.2 s the valve is shut and the book stops computing the pump.
  //   unitTests.x: the shaft speed, the volume flow and the head of the pump.
  // Not checked: reverse flow and reverse rotation (not in the published case).
  model LineInertia
    "Fluid line with inertia L/A and a quadratic loss (linear below m_flow_small), no storage"
    replaceable package Medium = Modelica.Media.Interfaces.PartialMedium;
    parameter Real LoA(unit="1/m") "Length over flow area";
    parameter Real K(unit="1/(kg.m)")
      "Loss coefficient: dp = K*m_flow*sqrt(m_flow^2 + m_flow_small^2)";
    parameter SI.MassFlowRate m_flow_small "Below this flow the loss turns linear (smoothly)";
    parameter SI.MassFlowRate m_flow_start = 0 "Mass flow rate at the start (steady)";
    TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_a(redeclare package Medium = Medium);
    TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_b(redeclare package Medium = Medium);
    SI.MassFlowRate m_flow(start=m_flow_start, stateSelect=StateSelect.prefer);
  initial equation
    der(m_flow) = 0;
  equation
    port_a.m_flow = m_flow;
    port_a.m_flow + port_b.m_flow = 0;
    LoA*der(m_flow) = port_a.p - port_b.p - K*m_flow*sqrt(m_flow^2 + m_flow_small^2);
    port_a.h_outflow = inStream(port_b.h_outflow);
    port_b.h_outflow = inStream(port_a.h_outflow);
    port_a.Xi_outflow = inStream(port_b.Xi_outflow);
    port_b.Xi_outflow = inStream(port_a.Xi_outflow);
    port_a.C_outflow = inStream(port_b.C_outflow);
    port_b.C_outflow = inStream(port_a.C_outflow);
  end LineInertia;
  model TauValve
    "Valve with loss tau^2*dp = K*m_flow*sqrt(m_flow^2 + m_flow_small^2), no storage"
    replaceable package Medium = Modelica.Media.Interfaces.PartialMedium;
    parameter Real K(unit="1/(kg.m)") "Loss coefficient at full opening";
    parameter SI.MassFlowRate m_flow_small "Regularization flow";
    Modelica.Blocks.Interfaces.RealInput tau "Relative opening, 1 open, 0 shut";
    TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_a(redeclare package Medium = Medium);
    TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_b(redeclare package Medium = Medium);
    SI.MassFlowRate m_flow = port_a.m_flow;
  equation
    port_a.m_flow + port_b.m_flow = 0;
    tau^2*(port_a.p - port_b.p) = K*m_flow*sqrt(m_flow^2 + m_flow_small^2);
    port_a.h_outflow = inStream(port_b.h_outflow);
    port_b.h_outflow = inStream(port_a.h_outflow);
    port_a.Xi_outflow = inStream(port_b.Xi_outflow);
    port_b.Xi_outflow = inStream(port_a.Xi_outflow);
    port_a.C_outflow = inStream(port_b.C_outflow);
    port_b.C_outflow = inStream(port_a.C_outflow);
  end TauValve;
  model CheckValveQuad
    "Check valve: dp = K*m_flow^2 for port_a.p > port_b.p, shut otherwise (smooth)"
    replaceable package Medium = Modelica.Media.Interfaces.PartialMedium;
    parameter Real K(unit="1/(kg.m)") "Loss coefficient when open";
    parameter SI.PressureDifference dp_small "Smoothing of the opening";
    TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_a(redeclare package Medium = Medium);
    TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_b(redeclare package Medium = Medium);
    SI.MassFlowRate m_flow = port_a.m_flow;
    SI.PressureDifference dp = port_a.p - port_b.p;
    SI.PressureDifference dp_pos = 0.5*(dp + sqrt(dp^2 + dp_small^2)) "Smooth max(dp, 0)";
  equation
    port_a.m_flow + port_b.m_flow = 0;
    m_flow = sqrt(dp_pos/K);
    port_a.h_outflow = inStream(port_b.h_outflow);
    port_b.h_outflow = inStream(port_a.h_outflow);
    port_a.Xi_outflow = inStream(port_b.Xi_outflow);
    port_b.Xi_outflow = inStream(port_a.Xi_outflow);
    port_a.C_outflow = inStream(port_b.C_outflow);
    port_b.C_outflow = inStream(port_a.C_outflow);
  end CheckValveQuad;
  package Medium = Modelica.Media.Water.StandardWater;
  inner TRANSFORM.Fluid.System system(p_start=p0, T_start=T);
  constant Real ft = 0.3048 "Foot, m";
  parameter SI.Temperature T = 288.15 "Water temperature";
  parameter SI.Pressure p0 = 1e5 "Absolute pressure added to the book's heads";
  final parameter SI.Density d_R = Medium.density_pTX(p0 + 2e5, T, Medium.X_default)
    "Rated density";
  parameter SI.VolumeFlowRate V_R = 10*ft^3 "QR = 10 cfs";
  parameter SI.Height H_R = 72*ft "HR = 72 ft";
  parameter Modelica.Units.NonSI.AngularVelocity_rpm N_R = 720 "NR = 720 rpm";
  final parameter SI.AngularVelocity omega_R = Modelica.Units.Conversions.from_rpm(N_R);
  parameter SI.Torque tau_R = 800*4.4482216*ft "TR = 800 lb.ft";
  parameter SI.MomentOfInertia J = 1000/32.2*14.593903*ft^2 "WR2 = 1000 lb.ft2, I = WR2/g";
  final parameter SI.MassFlowRate m_R = d_R*V_R;
  final parameter SI.PressureDifference dp_R = d_R*Modelica.Constants.g_n*H_R;
  final parameter SI.Efficiency eta_R = dp_R*V_R/(tau_R*omega_R)
    "Rated efficiency, from QR, HR, NR, TR";
  parameter SI.Length L_d = 2000*ft "Discharge pipe";
  parameter SI.Length D_d = 1.5*ft;
  parameter SI.Length L_s = 1800*ft "Suction pipe";
  parameter SI.Length D_s = 1.75*ft;
  parameter Real f = 0.02 "Darcy friction factor, both pipes";
  parameter SI.Length EL = 100*ft "Discharge reservoir";
  parameter SI.Length ELS = 50*ft "Suction reservoir";
  parameter Real KDV = 0.25 "Discharge valve loss at full opening, in velocity heads at QR";
  parameter Real KCV = 2 "Bypass check valve loss, in velocity heads at QR";
  final parameter SI.Area A_d = Modelica.Constants.pi/4*D_d^2;
  final parameter SI.Area A_s = Modelica.Constants.pi/4*D_s^2;
  final parameter Real K_s = f*L_s/(2*D_s*d_R*A_s^2);
  final parameter Real K_d = f*L_d/(2*D_d*d_R*A_d^2);
  final parameter SI.Pressure p_S0 = p0 + d_R*Modelica.Constants.g_n*ELS - (K_s + K_d)*m_R^2
    "Start value only: the suction pressure at the rated flow (the line before the pump holds both pipes' loss)";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT suction(redeclare package Medium = Medium,
    p=p0 + d_R*Modelica.Constants.g_n*ELS, T=T, nPorts=1) "Suction reservoir";
  LineInertia line(redeclare package Medium = Medium, LoA=L_s/A_s + L_d/A_d, K=K_s + K_d,
    m_flow_small=1e-3*m_R, m_flow_start=m_R) "Suction and discharge pipes as one rigid column";
  TRANSFORM.Fluid.Machines.Pump_FourQuadrant pump(redeclare package Medium = Medium,
    m_flow_nominal=m_R, dp_nominal=dp_R, d_nominal=d_R, omega_nominal=omega_R,
    eta_nominal=eta_R, p_a_start=p_S0, p_b_start=p_S0 + dp_R, m_flow_start=m_R, T_a_start=T,
    redeclare model NonDimCurve =
      TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.NondimensionalCurves.Mixed)
    "Rated point and the book's Ns = 7600 data; no shaft friction";
  TauValve valve(redeclare package Medium = Medium, K=KDV/(2*d_R*A_d^2), m_flow_small=1e-4*m_R)
    "Discharge valve";
  CheckValveQuad bypass(redeclare package Medium = Medium, K=KCV/(2*d_R*A_d^2),
    dp_small=0.01*ft*d_R*Modelica.Constants.g_n)
    "Bypass from the suction to the discharge side, opens forward only";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT discharge(redeclare package Medium = Medium,
    p=p0 + d_R*Modelica.Constants.g_n*EL, T=T, nPorts=2) "Discharge reservoir";
  Modelica.Blocks.Sources.TimeTable tauTable(table=[0, 1; 0.6, 0.85; 1.2, 0.58; 1.8, 0.46;
    2.4, 0.35; 3.0, 0.25; 3.6, 0.16; 4.2, 0.08; 4.8, 0.03; 5.4, 0.02; 6.0, 0.01; 6.6, 0.001;
    7.2, 0]) "Valve opening tau (the book's schedule, 0.6-s steps)";
  Modelica.Mechanics.Rotational.Components.Inertia inertia(J=J, phi(start=0, fixed=true),
    w(start=omega_R, fixed=true)) "Pump and motor inertia; no motor torque after the trip";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={pump.omega, pump.V_flow,
    pump.head})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(suction.ports[1], line.port_a);
  connect(line.port_b, pump.port_a);
  connect(pump.port_b, valve.port_a);
  connect(valve.port_b, discharge.ports[1]);
  connect(line.port_b, bypass.port_a);
  connect(bypass.port_b, discharge.ports[2]);
  connect(tauTable.y, valve.tau);
  connect(inertia.flange_b, pump.shaft);
  annotation (experiment(StopTime=7, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: <code>TRANSFORM.Fluid.Machines.Pump_FourQuadrant</code> through the pump
power failure of Wylie and Streeter, <i>Fluid Transients</i> (1978), Appendix E: coast-down on the
shaft inertia while the discharge valve closes and a bypass opens.</p>
</html>"));
end Pump_FourQuadrant_Wylie;
