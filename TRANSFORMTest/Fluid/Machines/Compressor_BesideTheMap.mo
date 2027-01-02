within TRANSFORMTest.Fluid.Machines;
model Compressor_BesideTheMap "Compressors at rest, beyond the surge line, and at a nominal point of their own"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  package Medium = Modelica.Media.Air.DryAirNasa "Air";
  parameter SI.Pressure p_in=101325 "Inlet pressure";
  parameter SI.Temperature T_in=288.15 "Inlet temperature";
  final parameter SI.AngularVelocity omega_nominal=Modelica.Units.Conversions.from_rpm(9000) "Nominal speed";

  record FiveStages = TRANSFORM.Fluid.Machines.BaseClasses.CompressorCharacteristics.AxialFiveStage "Map";

  // At rest: the outlet pressure rises from 5 % below to 5 % above that of the inlet
  parameter Real K_rest=12 "Loss at rest";
  TRANSFORM.Fluid.Machines.Compressor standing(redeclare package Medium = Medium, redeclare record Map = FiveStages,
    p_a_start=p_in, T_a_start=T_in, m_flow_nominal=20, N_nominal=9000, K_rest=K_rest);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet_standing(redeclare package Medium = Medium, p=p_in, T=T_in, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet_standing(redeclare package Medium = Medium, use_p_in=true, T=T_in, nPorts=1);
  Modelica.Blocks.Sources.Ramp p_out(height=0.1*p_in, duration=1, offset=0.95*p_in) "Outlet pressure";
  Modelica.Mechanics.Rotational.Components.Fixed fixed;
  constant Real g=(1.4 - 1)/1.4;
  Real rise=((p_out.y/p_in)^g - 1)/(5.2^g - 1) "Ideal enthalpy rise over its nominal value, constant heat capacity";
  SI.MassFlowRate m_flow_hand=-20*noEvent(sign(rise)*sqrt(abs(rise)/K_rest)) "Mass flow rate at rest by hand";

  // Beyond surge: the flow falls from the nominal one to 5 % of it
  TRANSFORM.Fluid.Machines.Compressor surge(redeclare package Medium = Medium, redeclare record Map = FiveStages,
    p_a_start=p_in, T_a_start=T_in, m_flow_nominal=20, N_nominal=9000, m_flow_start=20);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet_surge(redeclare package Medium = Medium, p=p_in, T=T_in, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T outlet_surge(redeclare package Medium = Medium, use_m_flow_in=true,
    T=500, nPorts=1);
  Modelica.Blocks.Sources.Ramp m_flow_out(height=19, duration=1, offset=-20) "Mass flow rate into the outlet";
  Modelica.Mechanics.Rotational.Sources.ConstantSpeed speed_surge(w_fixed=omega_nominal);

  // Nominal point with another pressure ratio and efficiency than the map
  TRANSFORM.Fluid.Machines.Compressor scaled(redeclare package Medium = Medium, redeclare record Map = FiveStages,
    p_a_start=p_in, T_a_start=T_in, p_outlet_nominal=3e5, eta_is_nominal=0.8, m_flow_nominal=35, N_nominal=9000, m_flow_start=35);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet_scaled(redeclare package Medium = Medium, p=p_in, T=T_in, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet_scaled(redeclare package Medium = Medium, p=3e5, T=400, nPorts=1);
  Modelica.Mechanics.Rotational.Sources.ConstantSpeed speed_scaled(w_fixed=omega_nominal);

  // Nominal point to the left of the highest pressure of its speed line
  record FallingLine "One speed line whose pressure falls toward surge"
    extends TRANSFORM.Fluid.Machines.BaseClasses.CompressorCharacteristics.PartialMap(N={1}, m_flow=[27.76, 29.40, 30.85],
      p_ratio=[1.196, 1.203, 1.205], eta_is=[0.805, 0.842, 0.852], i_nominal=1, j_nominal=1);
  end FallingLine;
  TRANSFORM.Fluid.Machines.Compressor left(redeclare package Medium = Medium, redeclare record Map = FallingLine,
    p_a_start=p_in, T_a_start=T_in, m_flow_nominal=20, N_nominal=9000, m_flow_start=20);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet_left(redeclare package Medium = Medium, p=p_in, T=T_in, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet_left(redeclare package Medium = Medium, p=1.196*p_in, T=310, nPorts=1);
  Modelica.Mechanics.Rotational.Sources.ConstantSpeed speed_left(w_fixed=omega_nominal);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={standing.m_flow,surge.p_ratio,surge.eta_is,scaled.m_flow,
        scaled.eta_is,left.m_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(inlet_standing.ports[1], standing.port_a);
  connect(standing.port_b, outlet_standing.ports[1]);
  connect(p_out.y, outlet_standing.p_in);
  connect(fixed.flange, standing.shaft_a);
  connect(inlet_surge.ports[1], surge.port_a);
  connect(surge.port_b, outlet_surge.ports[1]);
  connect(m_flow_out.y, outlet_surge.m_flow_in);
  connect(speed_surge.flange, surge.shaft_a);
  connect(inlet_scaled.ports[1], scaled.port_a);
  connect(scaled.port_b, outlet_scaled.ports[1]);
  connect(speed_scaled.flange, scaled.shaft_a);
  connect(inlet_left.ports[1], left.port_a);
  connect(left.port_b, outlet_left.ports[1]);
  connect(speed_left.flange, left.shaft_a);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"), Documentation(info="<html>
<ul>
<li>x[1]: mass flow rate through a standing compressor while its outlet pressure rises from 5 % below to 5 % above that of the inlet, <code>m_flow_hand</code> by hand: 0 at equal pressures.</li>
<li>x[2], x[3]: pressure ratio and isentropic efficiency at nominal speed while the flow falls far beyond the surge line: the pressure rises by about 2 %, and the efficiency stays far below 1.</li>
<li>x[4], x[5]: at a nominal point of 3 bar and an efficiency of 0.8 the compressor gives its nominal flow, 35 kg/s, and efficiency.</li>
<li>x[6]: nominal flow, 20 kg/s, at the nominal pressures of a map whose nominal point lies where the pressure falls toward surge.</li>
</ul>
<p>Status: x[1] and x[4] to x[6] validated (reference: quadratic loss by hand, the nominal point); x[2] and x[3] regression-locked only.</p>
</html>"));
end Compressor_BesideTheMap;
