within TRANSFORMTest.Fluid.Machines;
model TurboPump_Trip
  "The two turbo pumps through a motor trip: coast-down, flow reversal, zero speed and reverse rotation"
  extends TRANSFORM.Icons.Example;
  // Each pump (TurboPump pumpS, TurboPump_homologouscurves pumpH, both with their default Radial
  // data and no volume, V = 0) sits in its own loop: inlet boundary, suction line with fluid
  // inertia and a linear loss, pump, outlet boundary dp_static above the inlet, so that without
  // the pump the flow runs backwards. The loss is sized so that the design point is at the design
  // flow. A motor holds the design torque on a shaft inertia J and trips to zero torque at t_trip.
  // The pump then coasts down in normal pumping, the flow passes zero (about 15.6 s), the speed
  // passes zero (about 38.4 s) and the pump ends as a turbine running backwards (reverse flow,
  // reverse rotation), steady by about 100 s. Without a volume the enthalpy rise is regularized
  // below m_flow_small (1 % of m_flow_nominal), so the outflow enthalpy stays finite through zero
  // flow, and the efficiency is an output, so zero speed is not singular.
  //   unitTests.x: the flow, the shaft speed and the enthalpy rise dh of each pump, compared
  //   with the baseline. Flow and speed do not depend on the enthalpy rise; dh stays finite
  //   (at most about 7.4 kJ/kg at the output points), where W/m_flow would grow without bound.
  // Not checked: the outlet temperature near zero flow (not physical without a volume), W_lost
  // (a narrow pulse at zero flow), the efficiency.
  model LineInertia "Fluid line with inertia L/A and a linear loss dp = R*m_flow, no storage"
    replaceable package Medium = Modelica.Media.Interfaces.PartialMedium;
    parameter Real LoA(unit="1/m") "Length over flow area";
    parameter Real R(unit="1/(m.s)") "Linear loss coefficient";
    parameter SI.MassFlowRate m_flow_start = 0 "Mass flow rate at the start";
    TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_a(redeclare package Medium = Medium);
    TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_b(redeclare package Medium = Medium);
    SI.MassFlowRate m_flow(start=m_flow_start, fixed=true, stateSelect=StateSelect.prefer);
  equation
    port_a.m_flow = m_flow;
    port_a.m_flow + port_b.m_flow = 0;
    LoA*der(m_flow) = port_a.p - port_b.p - R*m_flow;
    port_a.h_outflow = inStream(port_b.h_outflow);
    port_b.h_outflow = inStream(port_a.h_outflow);
    port_a.Xi_outflow = inStream(port_b.Xi_outflow);
    port_b.Xi_outflow = inStream(port_a.Xi_outflow);
    port_a.C_outflow = inStream(port_b.C_outflow);
    port_b.C_outflow = inStream(port_a.C_outflow);
  end LineInertia;
  package Medium = Modelica.Media.Water.StandardWater;
  parameter SI.Volume V = 0 "Fluid volume of each pump";
  parameter SI.Pressure p_in = 5e5 "Inlet boundary pressure";
  parameter Real LoA(unit="1/m") = 100/(Modelica.Constants.pi/4*0.25^2)
    "Suction line length over flow area (100 m of 0.25 m pipe)";
  parameter SI.PressureDifference dp_static = 1.5e5
    "Outlet boundary above the inlet: without the pump the flow runs backwards";
  parameter SI.PressureDifference dp_nominal = 3e5 "Design pressure rise";
  parameter SI.MassFlowRate m_flow_nominal = 50 "Design mass flow rate";
  parameter SI.AngularVelocity omega_nominal = 157 "Design speed (1500 rpm)";
  parameter SI.Temperature T = 300 "Water temperature at both boundaries";
  parameter SI.MomentOfInertia J = 5 "Shaft and impeller inertia";
  parameter SI.Time t_trip = 10 "Motor trip";
  TRANSFORM.Fluid.Machines.TurboPump pumpS(redeclare package Medium = Medium, V=V,
    omega_nominal=omega_nominal, m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    p_a_start=p_in, p_b_start=p_in + dp_nominal, T_a_start=T, m_flow_start=m_flow_nominal)
    "Suter curves";
  TRANSFORM.Fluid.Machines.TurboPump_homologouscurves pumpH(redeclare package Medium = Medium,
    V=V, omega_nominal=omega_nominal, m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    p_a_start=p_in, p_b_start=p_in + dp_nominal, T_a_start=T, m_flow_start=m_flow_nominal)
    "Homologous curves";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet(redeclare package Medium = Medium,
    p=p_in, T=T, nPorts=2);
  LineInertia lineS(redeclare package Medium = Medium, LoA=LoA,
    R=(dp_nominal - dp_static)/m_flow_nominal, m_flow_start=m_flow_nominal)
    "Suction line of pumpS; design point at the design flow";
  LineInertia lineH(redeclare package Medium = Medium, LoA=LoA,
    R=(dp_nominal - dp_static)/m_flow_nominal, m_flow_start=m_flow_nominal)
    "Suction line of pumpH; design point at the design flow";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Medium,
    p=p_in + dp_static, T=T, nPorts=2);
  Modelica.Mechanics.Rotational.Components.Inertia inertiaS(J=J, phi(start=0, fixed=true),
    w(start=omega_nominal, fixed=true));
  Modelica.Mechanics.Rotational.Components.Inertia inertiaH(J=J, phi(start=0, fixed=true),
    w(start=omega_nominal, fixed=true));
  Modelica.Mechanics.Rotational.Sources.Torque motorS;
  Modelica.Mechanics.Rotational.Sources.Torque motorH;
  Modelica.Blocks.Sources.Step tauS(height=-pumpS.tau_nominal, offset=pumpS.tau_nominal,
    startTime=t_trip) "Design torque, then 0";
  Modelica.Blocks.Sources.Step tauH(height=-pumpH.tau_nominal, offset=pumpH.tau_nominal,
    startTime=t_trip) "Design torque, then 0";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={pumpS.m_flow, pumpH.m_flow,
    pumpS.omega, pumpH.omega, pumpS.dh, pumpH.dh})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(inlet.ports[1], lineS.port_a);
  connect(lineS.port_b, pumpS.port_a);
  connect(pumpS.port_b, outlet.ports[1]);
  connect(inlet.ports[2], lineH.port_a);
  connect(lineH.port_b, pumpH.port_a);
  connect(pumpH.port_b, outlet.ports[2]);
  connect(tauS.y, motorS.tau);
  connect(motorS.flange, inertiaS.flange_a);
  connect(inertiaS.flange_b, pumpS.shaft);
  connect(tauH.y, motorH.tau);
  connect(motorH.flange, inertiaH.flange_a);
  connect(inertiaH.flange_b, pumpH.shaft);
  annotation (experiment(StopTime=200, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: <code>TRANSFORM.Fluid.Machines.TurboPump</code> and
<code>TurboPump_homologouscurves</code> without a volume pass zero flow and zero speed after a
motor trip.</p>
</html>"));
end TurboPump_Trip;
