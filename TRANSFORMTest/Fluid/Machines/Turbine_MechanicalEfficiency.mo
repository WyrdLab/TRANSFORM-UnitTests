within TRANSFORMTest.Fluid.Machines;
model Turbine_MechanicalEfficiency
  "Turbine_SinglePhase_Stodola with a mechanical efficiency below 1: the shaft gets that share of the power the gas gives up"
  extends TRANSFORM.Icons.Example;
  // Air with constant cp (an ideal gas, so Medium.isentropicEnthalpy is exact) enters at 10 bar and
  // 580 K; the outlet pressure is 5 bar until 10 s, then ramps to 2 bar at 90 s. eta_is = 0.8, and
  // eta_mech ramps from 1 to 0.8 over the same time. The shaft turns at a fixed speed.
  // The outlet temperature is T_in*(1 - eta_is*(1 - PR^(R/cp))), PR = p_out/p_in, so the gas gives
  // up P_fluid = m_flow*cp*(T_in - T_out) and the shaft gets P_shaft = eta_mech*P_fluid, as in
  // SteamTurbine.
  //   unitTests.x: P_shaft, the power at the shaft, = -omega*tau; m_flow; T_out (compared with the
  //   baseline); P_shaft/(eta_mech*P_fluid) - 1 with P_fluid from the formula above (within 1e-6).
  // Not checked: reverse flow, a medium whose cp varies, Turbine_SinglePhase and
  // Turbine_SinglePhase_Mechanical (under construction).
  package Medium "Air as an ideal gas with constant cp (Modelica.Media.Air.SimpleAir), valid to 600 K"
    extends Modelica.Media.Interfaces.PartialSimpleIdealGasMedium(
      mediumName="SimpleAir, 150-600 K",
      cp_const=1005.45,
      MM_const=0.0289651159,
      R_gas=Modelica.Constants.R/MM_const,
      eta_const=1.82e-5,
      lambda_const=0.026,
      T_min=150,
      T_max=600,
      fluidConstants=Modelica.Media.Air.SimpleAir.airConstants);
  end Medium;

  parameter SI.Pressure p_in = 10e5 "Inlet pressure";
  parameter SI.Temperature T_in = 580 "Inlet temperature";
  parameter SI.Efficiency eta_is = 0.8 "Isentropic efficiency";

  TRANSFORM.Fluid.Machines.Turbine_SinglePhase_Stodola turbine(redeclare package Medium = Medium,
    eta_is=eta_is, eta_mech=etaMech.y, p_a_start=p_in, p_b_start=5e5, T_a_start=T_in,
    m_flow_start=2, m_flow_nominal=2)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Electrical.PowerConverters.Generator_Basic shaftSpeed
    "Fixed shaft speed; takes or gives any torque"
    annotation (Placement(transformation(extent={{30,-10},{50,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet(redeclare package Medium = Medium,
    p=p_in, T=T_in, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Medium,
    use_p_in=true, T=T_in, nPorts=1)
    annotation (Placement(transformation(extent={{60,-50},{40,-30}})));
  Modelica.Blocks.Sources.Ramp out(height=-3e5, duration=80, offset=5e5, startTime=10)
    "Outlet pressure: 5 bar, ramped to 2 bar from 10 to 90 s"
    annotation (Placement(transformation(extent={{100,-50},{80,-30}})));
  Modelica.Blocks.Sources.Ramp etaMech(height=-0.2, duration=80, offset=1, startTime=10)
    "Mechanical efficiency: 1, ramped to 0.8 from 10 to 90 s"
    annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
  Modelica.Blocks.Sources.Constant arc(k=1) "Full arc admission"
    annotation (Placement(transformation(extent={{-60,-50},{-40,-30}})));
  SI.Power P_shaft = -turbine.omega*turbine.tau "Power at the shaft";
  SI.Temperature T_out = Medium.temperature(Medium.setState_phX(turbine.port_b.p,
    turbine.port_b.h_outflow)) "Outlet temperature";
  SI.Power P_fluid = turbine.m_flow*Medium.cp_const*T_in*eta_is*(1 - (turbine.port_b.p/p_in)^(Medium.R_gas/Medium.cp_const))
    "Power the gas gives up, from the formula";
  Real dP(unit="1") = P_shaft/(etaMech.y*P_fluid) - 1 "Shaft power over eta_mech*P_fluid, minus 1";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={P_shaft, turbine.m_flow, T_out, dP})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(inlet.ports[1], turbine.port_a) annotation (Line(points={{-40,0},{-10,0}}, color={0,127,255}));
  connect(turbine.port_b, outlet.ports[1]) annotation (Line(points={{10,0},{20,0},{20,-40},{40,-40}}, color={0,127,255}));
  connect(out.y, outlet.p_in) annotation (Line(points={{79,-40},{70,-40},{70,-32},{62,-32}}, color={0,0,127}));
  connect(turbine.shaft_b, shaftSpeed.shaft) annotation (Line(points={{10,0},{30,0}}, color={0,0,0}));
  connect(arc.y, turbine.partialArc) annotation (Line(points={{-39,-40},{-5,-40},{-5,-6}}, color={0,0,127}));
  annotation (experiment(StopTime=100, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: a turbine built on <code>TRANSFORM.Fluid.Machines.BaseClasses.PartialTurbine</code>
gives its shaft the share <code>eta_mech</code> of the power the gas gives up.</p>
</html>"));
end Turbine_MechanicalEfficiency;
