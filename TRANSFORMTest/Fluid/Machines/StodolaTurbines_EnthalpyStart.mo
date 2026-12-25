within TRANSFORMTest.Fluid.Machines;
model StodolaTurbines_EnthalpyStart "Stodola turbines whose nominal inlet is given as an enthalpy, held at their nominal point"
  extends TRANSFORM.Icons.Example;
  package Steam = Modelica.Media.Water.StandardWater;
  package Air = Modelica.Media.Air.DryAirNasa;
  package FlueGas = Modelica.Media.IdealGases.MixtureGases.FlueGasSixComponents;
  parameter Real X[6]={0.1,0.2,0.1,0.1,0.4,0.1} "Not the reference composition";
  inner Modelica.Fluid.System system;
  TRANSFORM.Fluid.Machines.SteamTurbine superheated(redeclare package Medium = Steam, use_T_start=false,
    p_a_start=15e6, h_a_start=3.3e6, p_b_start=7e6, m_flow_start=70);
  TRANSFORM.Fluid.Machines.SteamTurbine wet(redeclare package Medium = Steam, use_T_start=false,
    p_a_start=6e6, h_a_start=2.6e6, p_b_start=1e6, m_flow_start=40) "Wet steam";
  TRANSFORM.Fluid.Machines.SteamTurbine given(redeclare package Medium = Steam, use_T_start=false,
    p_a_start=15e6, h_a_start=3.3e6, p_b_start=7e6, m_flow_start=70, T_nominal=850) "Nominal temperature given by the user";
  TRANSFORM.Fluid.Machines.Turbine_SinglePhase_Stodola air(redeclare package Medium = Air, use_T_start=false,
    p_a_start=1.2e6, h_a_start=6e5, p_b_start=3e5, m_flow_start=20);
  TRANSFORM.Fluid.Machines.Turbine_SinglePhase_Stodola airD(redeclare package Medium = Air, use_T_start=false,
    p_a_start=1.2e6, h_a_start=6e5, p_b_start=3e5, m_flow_start=20, use_T_nominal=false, partialArc_nominal=0.5) "Sized from d_nominal, at half arc";
  TRANSFORM.Fluid.Machines.Turbine_SinglePhase_Stodola airT(redeclare package Medium = Air, use_T_start=false,
    p_a_start=1.2e6, h_a_start=6e5, p_b_start=3e5, m_flow_start=20, T_nominal=700) "Nominal temperature given by the user";
  TRANSFORM.Fluid.Machines.Turbine_SinglePhase_Stodola flue(redeclare package Medium = FlueGas, X_start=X,
    p_a_start=1.2e6, T_a_start=900, p_b_start=3e5, T_b_start=700, m_flow_start=20) "Mixture, sized from T_a_start";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT flue_in(redeclare package Medium = FlueGas, p=1.2e6, T=900, X=X, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT flue_out(redeclare package Medium = FlueGas, p=3e5, T=700, X=X, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph steam_in(redeclare package Medium = Steam, p=15e6, h=3.3e6, nPorts=2);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph steam_out(redeclare package Medium = Steam, p=7e6, h=3.1e6, nPorts=2);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph wet_in(redeclare package Medium = Steam, p=6e6, h=2.6e6, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph wet_out(redeclare package Medium = Steam, p=1e6, h=2.3e6, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph air_in(redeclare package Medium = Air, p=1.2e6, h=6e5, nPorts=3);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph air_out(redeclare package Medium = Air, p=3e5, h=3e5, nPorts=3);
  Modelica.Blocks.Sources.Constant half(k=0.5) "Partial arc admission";
  Modelica.Mechanics.Rotational.Sources.ConstantSpeed shaft(useSupport=false, w_fixed=300) "Holds the speed"
    annotation (Placement(transformation(extent={{100,-10},{80,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={superheated.m_flow,wet.m_flow,given.m_flow,air.m_flow,airD.m_flow,airT.m_flow,flue.m_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(steam_in.ports[1], superheated.portHP);
  connect(steam_in.ports[2], given.portHP);
  connect(superheated.portLP, steam_out.ports[1]);
  connect(given.portLP, steam_out.ports[2]);
  connect(wet_in.ports[1], wet.portHP);
  connect(wet.portLP, wet_out.ports[1]);
  connect(air_in.ports[1], air.port_a);
  connect(air_in.ports[2], airD.port_a);
  connect(air.port_b, air_out.ports[1]);
  connect(airD.port_b, air_out.ports[2]);
  connect(air_in.ports[3], airT.port_a);
  connect(airT.port_b, air_out.ports[3]);
  connect(flue_in.ports[1], flue.port_a);
  connect(flue.port_b, flue_out.ports[1]);
  connect(half.y, airD.partialArc);
  connect(airT.shaft_b, shaft.flange);
  connect(flue.shaft_b, shaft.flange);
  connect(superheated.shaft_b, shaft.flange);
  connect(wet.shaft_b, shaft.flange);
  connect(given.shaft_b, shaft.flange);
  connect(air.shaft_b, shaft.flange);
  connect(airD.shaft_b, shaft.flange);
  annotation (experiment(StopTime=10, Interval=1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the sizing of <code>SteamTurbine</code> and <code>Turbine_SinglePhase_Stodola</code> with
<code>use_T_start = false</code> (x[7]: true), between boundaries at the nominal point.</p>
<p>x[1], x[2]: flow of superheated steam, nominal 70 kg/s, and of wet steam, nominal 40 kg/s. x[3]: superheated steam with
<code>T_nominal = 850</code> K, which is not the inlet temperature. x[4], x[5]: air, nominal 20 kg/s, sized from the temperature and from
<code>d_nominal</code>, both left at their defaults, the second at half arc. x[6]: air with <code>T_nominal = 700</code> K. x[7]: flue gas with a
composition of its own, sized from <code>T_a_start</code>, nominal 20 kg/s.</p>
<p>Status: validated (reference: the nominal flow; for x[3] and x[6] times the square root of the density ratio, by hand).</p>
</html>"));
end StodolaTurbines_EnthalpyStart;
