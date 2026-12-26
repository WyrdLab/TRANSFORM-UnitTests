within TRANSFORMTest.Fluid.Machines;
model Turbines_StartFromRest "Stodola turbines accelerate an inertia from rest"
  extends TRANSFORM.Icons.Example;
  package Gas "Helium as an ideal gas with constant cp"
    extends Modelica.Media.Interfaces.PartialSimpleIdealGasMedium(
      mediumName="Helium", cp_const=5193, MM_const=0.004002602,
      R_gas=Modelica.Constants.R/MM_const, eta_const=2e-5, lambda_const=0.15,
      T_min=200, T_max=1500, T0=298.15,
      fluidConstants={Modelica.Media.IdealGases.Common.FluidData.He});
  end Gas;
  package Steam = Modelica.Media.Water.StandardWater;
  parameter SI.AngularVelocity omega_nominal=250 "Rated speed";
  TRANSFORM.Fluid.Machines.Turbine_SinglePhase_Stodola gas(redeclare package Medium = Gas,
    p_a_start=30e5, p_b_start=12e5, T_a_start=900, m_flow_start=0, m_flow_nominal=2,
    eta_is=0.85, eta_mech=0.96, omega_small=omega_nominal) "Torque limited from the rated speed down";
  TRANSFORM.Fluid.Machines.Turbine_SinglePhase_Stodola gas_default(redeclare package Medium = Gas,
    p_a_start=30e5, p_b_start=12e5, T_a_start=900, m_flow_start=0, m_flow_nominal=2,
    eta_is=0.85, eta_mech=0.96) "Default omega_small";
  TRANSFORM.Fluid.Machines.SteamTurbine steam(redeclare package Medium = Steam,
    p_a_start=60e5, p_b_start=8e5, T_a_start=773, m_flow_start=0, m_flow_nominal=3,
    redeclare model Eta_wetSteam =
      TRANSFORM.Fluid.Machines.BaseClasses.WetSteamEfficiency.eta_Constant (eta_nominal=0.8),
    eta_mech=0.95, omega_small=omega_nominal,
    nUnits=2, Q_fracs={0.3,0.7}, taus={3,3}, Q_units_start={0,0},
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "Two units whose power follows with a delay";
  Modelica.Mechanics.Rotational.Components.Inertia rotor_gas(J=60, w(start=0, fixed=true), phi(start=0, fixed=true));
  Modelica.Mechanics.Rotational.Components.Inertia rotor_default(J=60, w(start=0, fixed=true), phi(start=0, fixed=true));
  Modelica.Mechanics.Rotational.Components.Inertia rotor_steam(J=80, w(start=0, fixed=true), phi(start=0, fixed=true));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet_gas(redeclare package Medium = Gas, p=30e5, T=900, nPorts=2);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet_gas(redeclare package Medium = Gas, p=12e5, T=600, nPorts=2);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet_steam(redeclare package Medium = Steam, p=60e5, T=773, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet_steam(redeclare package Medium = Steam, p=8e5, T=500, nPorts=1);
  SI.Temperature T_out=Gas.temperature_phX(gas.port_b.p, gas.port_b.h_outflow, Gas.X_default)
    "Outlet temperature of the gas: that of the inlet at rest, where the turbine gives no power";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4,
    x={rotor_gas.w,rotor_default.w,rotor_steam.w,T_out})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(inlet_gas.ports[1], gas.port_a);
  connect(inlet_gas.ports[2], gas_default.port_a);
  connect(inlet_steam.ports[1], steam.portHP);
  connect(gas.port_b, outlet_gas.ports[1]);
  connect(gas_default.port_b, outlet_gas.ports[2]);
  connect(steam.portLP, outlet_steam.ports[1]);
  connect(gas.shaft_b, rotor_gas.flange_a);
  connect(gas_default.shaft_b, rotor_default.flange_a);
  connect(steam.shaft_b, rotor_steam.flange_a);
  annotation (experiment(StopTime=10, Interval=0.02, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Three turbines between fixed pressures, each with a rotor at rest and no load. With <code>u = omega/omega_small</code> the torque below <code>omega_small</code> is <code>P/omega_small*(2 - u)</code>, <code>P</code> the full power, and <code>P/omega</code> above, so the speed has a closed form.</p>
<ul>
<li>x[1]: speed with <code>omega_small</code> the rated speed.</li>
<li>x[2]: speed with the default <code>omega_small</code>: the kinetic energy of the rotor is the power times the time.</li>
<li>x[3]: speed of the steam turbine, whose power rises with a time constant of 3 s.</li>
<li>x[4]: outlet temperature of the first turbine.</li>
</ul>
<p>Not checked: a rotor that turns backward.</p>
<p>Status: validated (reference: closed form by hand, ideal gas and IAPWS-IF97).</p>
</html>"));
end Turbines_StartFromRest;
