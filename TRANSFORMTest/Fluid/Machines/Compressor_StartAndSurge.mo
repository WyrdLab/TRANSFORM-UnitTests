within TRANSFORMTest.Fluid.Machines;
model Compressor_StartAndSurge "Compressors with air, helium and carbon dioxide: start from rest, a closing valve, coasting down"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  model Station "Compressor, vessel and valve between two boundaries"
    replaceable package Medium = Modelica.Media.Air.DryAirNasa constrainedby Modelica.Media.Interfaces.PartialMedium "Gas";
    parameter SI.Pressure p_in "Inlet pressure";
    parameter SI.Pressure p_out "Nominal outlet pressure";
    parameter SI.Temperature T_in "Inlet temperature";
    parameter SI.Temperature T_out "Nominal outlet temperature";
    parameter SI.MassFlowRate m_flow_nominal "Nominal mass flow rate";
    parameter SI.AngularVelocity omega_nominal=1000 "Nominal speed";
    final parameter SI.Torque tau_nominal=m_flow_nominal*(Medium.isentropicEnthalpy(p_out, Medium.setState_pTX(p_in, T_in,
        Medium.X_default)) - Medium.specificEnthalpy_pTX(p_in, T_in, Medium.X_default))/0.851/omega_nominal "Nominal torque";
    TRANSFORM.Fluid.Machines.Compressor compressor(redeclare package Medium = Medium, p_a_start=p_in, T_a_start=T_in,
      p_outlet_nominal=p_out, m_flow_nominal=m_flow_nominal, N_nominal=Modelica.Units.Conversions.to_rpm(omega_nominal),
      eta_is_nominal=0.851);
    TRANSFORM.Fluid.BoundaryConditions.Boundary_pT boundary(redeclare package Medium = Medium, p=p_in, T=T_in, nPorts=2);
    TRANSFORM.Fluid.Volumes.SimpleVolume vessel(redeclare package Medium = Medium, p_start=p_in, T_start=T_in,
      redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=5));
    TRANSFORM.Fluid.Valves.ValveCompressible valve(redeclare package Medium = Medium, dp_nominal=p_out - p_in,
      m_flow_nominal=m_flow_nominal, p_nominal=p_out, rho_nominal=Medium.density_pTX(p_out, T_out, Medium.X_default));
    Modelica.Mechanics.Rotational.Components.Inertia rotor(J=7.5*tau_nominal/omega_nominal, w(start=0, fixed=true),
      phi(start=0, fixed=true));
    Modelica.Mechanics.Rotational.Sources.Torque motor;
  equation
    // Motor from 2 to 62 s, holding the speed near omega_nominal; the valve closes from 40 to 50 s
    motor.tau = if time < 2 or time > 62 then 0 else 1.3*tau_nominal*noEvent(max(0, min(1, 20*(1 - rotor.w/omega_nominal))));
    valve.opening = 1 - 0.3*max(0, min(1, (time - 40)/10));
    connect(boundary.ports[1], compressor.port_a);
    connect(compressor.port_b, vessel.port_a);
    connect(vessel.port_b, valve.port_a);
    connect(valve.port_b, boundary.ports[2]);
    connect(motor.flange, rotor.flange_a);
    connect(rotor.flange_b, compressor.shaft_a);
  end Station;
  Station air(p_in=101325, p_out=5.2*101325, T_in=288.15, T_out=490, m_flow_nominal=13.6) "Air";
  Station helium(redeclare package Medium = Modelica.Media.IdealGases.SingleGases.He, p_in=20e5, p_out=40e5, T_in=300,
    T_out=420, m_flow_nominal=20) "Helium";
  Station carbonDioxide(redeclare package Medium = TRANSFORM.Media.Fluids.CarbonDioxide.CarbonDioxide_ph, p_in=80e5,
    p_out=140e5, T_in=310, T_out=330, m_flow_nominal=100) "Carbon dioxide near its critical point";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={air.rotor.w,air.compressor.m_flow,air.compressor.surgeMargin,air.vessel.medium.T,helium.vessel.medium.p,
        carbonDioxide.compressor.m_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=100, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"), Documentation(info="<html>
<p>A motor starts each compressor from rest at 2 s. From 40 s to 50 s a valve behind the compressor closes to 70 % and the compressor passes its surge line. At 62 s the motor stops and the compressor coasts down. The gas behind the compressor then flows out through the valve.</p>
<ul>
<li>x[1] to x[4]: speed, mass flow rate, surge margin and temperature in the vessel with air.</li>
<li>x[5]: pressure in the vessel with helium.</li>
<li>x[6]: mass flow rate of carbon dioxide.</li>
</ul>
<p>Status: regression-locked only.</p>
</html>"));
end Compressor_StartAndSurge;
