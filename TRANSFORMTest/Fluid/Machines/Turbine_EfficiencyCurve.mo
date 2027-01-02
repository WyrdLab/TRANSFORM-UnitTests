within TRANSFORMTest.Fluid.Machines;
model Turbine_EfficiencyCurve "Turbines whose efficiency follows the speed"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  package Medium = Modelica.Media.Air.DryAirNasa "Air";
  parameter SI.Pressure p_in=10e5 "Inlet pressure";
  parameter SI.Temperature T_in=900 "Inlet temperature";
  parameter Modelica.Units.NonSI.AngularVelocity_rpm N_nominal=3000 "Nominal speed";
  final parameter SI.AngularVelocity omega_nominal=Modelica.Units.Conversions.from_rpm(N_nominal) "Nominal speed";

  // Default curve, speed from rest to 1.8 times the nominal speed
  TRANSFORM.Fluid.Machines.Turbine_SinglePhase_Stodola turbine(redeclare package Medium = Medium, p_a_start=p_in,
    p_b_start=3e5, T_a_start=T_in, m_flow_nominal=10, eta_is=0.85, use_etaCurve=true, N_nominal=N_nominal);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet(redeclare package Medium = Medium, p=p_in, T=T_in, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Medium, p=3e5, T=500, nPorts=1);
  Modelica.Mechanics.Rotational.Sources.Speed speed(exact=true);
  Modelica.Blocks.Sources.Ramp ramp(height=1.8*omega_nominal, duration=9) "Speed";
  Real torque=-turbine.tau*omega_nominal/(0.85*turbine.m_flow*turbine.dh_ideal) "Torque over that at nominal speed";

  // Published map: curve from the lines of 60, 80, 100 and 120 % speed, run at 70, 90 and 110 %
  constant Integer n=4 "Number of points";
  parameter Real N_map[n]={0.7,0.9,0.9,1.1} "Relative speeds";
  parameter Real p_ratio[n]={6,4,8,3.5} "Inlet to outlet pressure ratios";
  TRANSFORM.Fluid.Machines.Turbine_SinglePhase_Stodola turbine_map[n](redeclare each package Medium = Medium,
    each p_a_start=p_in, each p_b_start=p_in/6, each T_a_start=T_in, each m_flow_nominal=10, omega_small={omega_nominal,1,1,1}, each eta_is=0.9276,
    each use_etaCurve=true, each N_nominal=N_nominal, each table_eta=[0, 0; 0.5666, 0.8080; 0.6262, 0.8491; 0.7346,
        0.9043; 0.8349, 0.9564; 1, 1; 1.2244, 1.0184; 1.2524, 1.0272; 1.4693, 1.0020]);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet_map[n](redeclare each package Medium = Medium, each p=p_in,
    each T=T_in, each nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet_map[n](redeclare each package Medium = Medium, p={p_in/p_ratio[i]
        for i in 1:n}, each T=500, each nPorts=1);
  Modelica.Mechanics.Rotational.Sources.ConstantSpeed speed_map[n](w_fixed=N_map*omega_nominal);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x=cat(1, {torque}, {turbine_map[i].dh/turbine_map[i].dh_ideal for i in 1:n}))
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(ramp.y, speed.w_ref);
  connect(speed.flange, turbine.shaft_a);
  connect(inlet.ports[1], turbine.port_a);
  connect(turbine.port_b, outlet.ports[1]);
  for i in 1:n loop
    connect(inlet_map[i].ports[1], turbine_map[i].port_a);
    connect(turbine_map[i].port_b, outlet_map[i].ports[1]);
    connect(speed_map[i].flange, turbine_map[i].shaft_a);
  end for;
  annotation (experiment(StopTime=9, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"), Documentation(info="<html>
<ul>
<li>x[1]: torque over its value at nominal speed, at the nominal pressures, for the default curve: an ideal impulse stage gives <code>2 - N/N_nominal</code>, twice the nominal torque at rest.</li>
<li>x[2] to x[5]: isentropic efficiency at 70, 90, 90 and 110 % speed and pressure ratios of 6, 4, 8 and 3.5. The curve comes from other speeds of the same published map. The first one has a large <code>omega_small</code>, which has no effect with the curve.</li>
</ul>
<p>Status: validated (reference: an ideal impulse stage, by hand; turbine map lpt2269 of NPSS, from pyCycle).</p>
</html>"));
end Turbine_EfficiencyCurve;
