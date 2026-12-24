within TRANSFORMTest.Fluid.Machines;
model WetSteam_Efficiencies "Steam turbines with the three efficiency models, the inlet steam from wet to superheated"
  extends TRANSFORM.Icons.Example;
  package Steam = Modelica.Media.Water.StandardWater;
  inner Modelica.Fluid.System system;
  parameter SI.Time t_end=10 "End of the ramp";
  Real load=time/t_end "0 to 1 during the run";
  TRANSFORM.Fluid.Machines.SteamTurbine baumann(
    redeclare package Medium = Steam,
    redeclare model Eta_wetSteam = TRANSFORM.Fluid.Machines.BaseClasses.WetSteamEfficiency.eta_Baumann (eta_nominal=0.88, alpha=0.8),
    p_a_start=60e5,
    T_a_start=600,
    p_b_start=8e5,
    T_b_start=450,
    m_flow_start=50,
    eta_mech=1,
    use_Stodola=false) annotation (Placement(transformation(extent={{-10,40},{10,60}})));
  TRANSFORM.Fluid.Machines.SteamTurbine variable(
    redeclare package Medium = Steam,
    redeclare model Eta_wetSteam = TRANSFORM.Fluid.Machines.BaseClasses.WetSteamEfficiency.eta_Variable (eta_nominal=0.9, alpha=0.7 + 0.25*load),
    p_a_start=60e5,
    T_a_start=600,
    p_b_start=8e5,
    T_b_start=450,
    m_flow_start=50,
    eta_mech=1,
    use_Stodola=false) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.Machines.SteamTurbine steady(
    redeclare package Medium = Steam,
    redeclare model Eta_wetSteam = TRANSFORM.Fluid.Machines.BaseClasses.WetSteamEfficiency.eta_Constant (eta_nominal=0.8),
    p_a_start=60e5,
    T_a_start=600,
    p_b_start=8e5,
    T_b_start=450,
    m_flow_start=50,
    eta_mech=1,
    use_Stodola=false) annotation (Placement(transformation(extent={{-10,-60},{10,-40}})));
  Modelica.Blocks.Sources.Ramp h_in(
    height=8e5,
    duration=t_end,
    offset=22e5) "Inlet enthalpy: 37 % of moisture at 0 s, superheated from 7.3 s on" annotation (Placement(transformation(extent={{-100,-10},{-80,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph inlet(
    redeclare package Medium = Steam,
    use_h_in=true,
    p=60e5,
    nPorts=3) annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(
    redeclare package Medium = Steam,
    p=8e5,
    T=450,
    nPorts=3) annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  Modelica.Mechanics.Rotational.Sources.ConstantSpeed shaft(useSupport=false, w_fixed=300) "Holds the speed"
    annotation (Placement(transformation(extent={{100,-10},{80,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={baumann.eta_is,baumann.h_out,variable.eta_is,variable.h_out,steady.h_out})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(h_in.y, inlet.h_in);
  connect(inlet.ports[1], baumann.portHP);
  connect(inlet.ports[2], variable.portHP);
  connect(inlet.ports[3], steady.portHP);
  connect(baumann.portLP, outlet.ports[1]);
  connect(variable.portLP, outlet.ports[2]);
  connect(steady.portLP, outlet.ports[3]);
  connect(baumann.shaft_b, shaft.flange);
  connect(variable.shaft_b, shaft.flange);
  connect(steady.shaft_b, shaft.flange);
  annotation (experiment(StopTime=10, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of the efficiency models <code>eta_Baumann</code>, <code>eta_Variable</code> and <code>eta_Constant</code> of <code>SteamTurbine</code>:
steam from 60 to 8 bar, whose inlet enthalpy rises from 2.2 to 3.0 MJ/kg.</p>
<p>x[1], x[2]: isentropic efficiency and outlet enthalpy with Baumann's rule, 0.88 for dry steam and a factor of 0.8. x[3], x[4]: the same with
an efficiency of 0.9 times a factor that rises from 0.7 to 0.95. x[5]: outlet enthalpy with a constant efficiency of 0.8.</p>
<p>Status: validated (reference: Baumann's rule with the moisture at both ends and the isentropic expansion, by hand with the steam properties of CoolProp).</p>
</html>"));
end WetSteam_Efficiencies;
