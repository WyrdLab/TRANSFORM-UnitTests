within TRANSFORMTest.Fluid.Machines;
model StodolaTurbines_PartialArc "Stodola turbines with a nominal point at half arc, the admission raised from 0.5 to 0.8"
  extends TRANSFORM.Icons.Example;
  package Steam = Modelica.Media.Water.StandardWater;
  package Air = Modelica.Media.Air.DryAirNasa;
  inner Modelica.Fluid.System system;
  Modelica.Blocks.Sources.Ramp arc(height=0.3, duration=10, offset=0.5) "Partial arc admission";
  TRANSFORM.Fluid.Machines.SteamTurbine steam(redeclare package Medium = Steam,
    p_a_start=8e6, T_a_start=780, p_b_start=1e6, T_b_start=500, m_flow_start=70, partialArc_nominal=0.5, use_T_nominal=false) "Stodola's law, sized from d_nominal";
  TRANSFORM.Fluid.Machines.SteamTurbine steamP(redeclare package Medium = Steam,
    p_a_start=8e6, T_a_start=780, p_b_start=1e6, T_b_start=500, m_flow_start=70, partialArc_nominal=0.5,
    use_Stodola=false) "Flow ~ inlet pressure";
  TRANSFORM.Fluid.Machines.Turbine_SinglePhase_Stodola air(redeclare package Medium = Air,
    p_a_start=1.2e6, T_a_start=900, p_b_start=3e5, T_b_start=600, m_flow_start=20, partialArc_nominal=0.5) "Stodola's law";
  TRANSFORM.Fluid.Machines.Turbine_SinglePhase_Stodola airP(redeclare package Medium = Air,
    p_a_start=1.2e6, T_a_start=900, p_b_start=3e5, T_b_start=600, m_flow_start=20, partialArc_nominal=0.5,
    use_Stodola=false) "Flow ~ inlet pressure";
  TRANSFORM.Fluid.Machines.Turbine_SinglePhase_Stodola airK(redeclare package Medium = Air,
    p_a_start=1.2e6, T_a_start=900, p_b_start=3e5, T_b_start=600, m_flow_start=20, partialArc_nominal=0.5,
    use_NominalInlet=false, Kt_constant=0.02) "Flow coefficient given by the user";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT steam_in(redeclare package Medium = Steam, p=8e6, T=780, nPorts=2);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT steam_out(redeclare package Medium = Steam, p=1e6, T=500, nPorts=2);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT air_in(redeclare package Medium = Air, p=1.2e6, T=900, nPorts=3);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT air_out(redeclare package Medium = Air, p=3e5, T=600, nPorts=3);
  Modelica.Mechanics.Rotational.Sources.ConstantSpeed shaft(useSupport=false, w_fixed=300) "Holds the speed"
    annotation (Placement(transformation(extent={{100,-10},{80,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={steam.m_flow,steamP.m_flow,air.m_flow,airP.m_flow,airK.m_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(arc.y, steam.partialArc);
  connect(arc.y, steamP.partialArc);
  connect(arc.y, air.partialArc);
  connect(arc.y, airP.partialArc);
  connect(arc.y, airK.partialArc);
  connect(steam_in.ports[1], steam.portHP);
  connect(steam_in.ports[2], steamP.portHP);
  connect(steam.portLP, steam_out.ports[1]);
  connect(steamP.portLP, steam_out.ports[2]);
  connect(air_in.ports[1], air.port_a);
  connect(air_in.ports[2], airP.port_a);
  connect(air_in.ports[3], airK.port_a);
  connect(air.port_b, air_out.ports[1]);
  connect(airP.port_b, air_out.ports[2]);
  connect(airK.port_b, air_out.ports[3]);
  connect(steam.shaft_b, shaft.flange);
  connect(steamP.shaft_b, shaft.flange);
  connect(air.shaft_b, shaft.flange);
  connect(airP.shaft_b, shaft.flange);
  connect(airK.shaft_b, shaft.flange);
  annotation (experiment(StopTime=10, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>partialArc_nominal</code> of <code>SteamTurbine</code> and <code>Turbine_SinglePhase_Stodola</code>. All turbines
stand at their nominal pressures; the admission rises from its nominal value 0.5 to 0.8.</p>
<p>x[1], x[2]: flow of the steam turbine, nominal 70 kg/s, by Stodola's law and with <code>use_Stodola = false</code>. x[3], x[4]: the same for
air, nominal 20 kg/s. x[5]: air with a flow coefficient of 0.02 m2 given by the user, which <code>partialArc_nominal</code> does not change.</p>
<p>Status: validated (reference: nominal flow times admission over nominal admission; Stodola's law by hand for x[5]).</p>
</html>"));
end StodolaTurbines_PartialArc;
