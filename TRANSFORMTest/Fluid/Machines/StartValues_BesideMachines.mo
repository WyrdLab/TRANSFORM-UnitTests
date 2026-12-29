within TRANSFORMTest.Fluid.Machines;
model StartValues_BesideMachines "Turbines, a compressor and a pump do not change the start values of the volumes beside them"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  package Water = Modelica.Media.Water.StandardWater;
  model Vessel "A volume inside another component, as the pipes of a heat exchanger are"
    replaceable package Medium = Modelica.Media.Interfaces.PartialMedium "Fluid";
    parameter SI.AbsolutePressure p_start "Start pressure";
    parameter SI.Temperature T_start "Start temperature";
    parameter SI.Volume V "Volume";
    TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_a(redeclare package Medium = Medium) "Inlet";
    TRANSFORM.Fluid.Interfaces.FluidPort_State port_b(redeclare package Medium = Medium) "Outlet";
    TRANSFORM.Fluid.Volumes.SimpleVolume volume(
      redeclare package Medium = Medium,
      p_start=p_start,
      T_start=T_start,
      redeclare model Geometry =
          TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=V)) "Volume, start values are guesses";
  equation
    connect(port_a, volume.port_a);
    connect(volume.port_b, port_b);
  end Vessel;
  model Compressor "PartialCompressor with a constant isentropic efficiency and a given flow"
    extends TRANSFORM.Fluid.Machines.BaseClasses.PartialCompressor;
  equation
    eta_is = 0.8;
    m_flow = 1;
  end Compressor;
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T steam1(redeclare package Medium = Water, m_flow=1, T=800, nPorts=1);
  Vessel before1(redeclare package Medium = Water, p_start=30.5e5, T_start=800, V=1) "Steam before the first turbine";
  TRANSFORM.Fluid.Machines.SteamTurbine turbine1(redeclare package Medium = Water, p_a_start=30e5, p_b_start=10e5, T_a_start=900, m_flow_nominal=1, m_flow_start=1) "Turbine with other start values";
  Vessel after1(redeclare package Medium = Water, p_start=12.5e5, T_start=710, V=1) "Steam after the first turbine";
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance1(redeclare package Medium = Water, R=5e4);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet1(redeclare package Medium = Water, p=12e5, T=700, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T steam2(redeclare package Medium = Water, m_flow=1, T=800, nPorts=1);
  Vessel before2(redeclare package Medium = Water, p_start=30.5e5, T_start=800, V=1) "Steam before the second turbine";
  TRANSFORM.Fluid.Machines.Turbine_SinglePhase_Stodola turbine2(redeclare package Medium = Water, m_flow_nominal=1, m_flow_start=1, p_inlet_nominal=30e5, p_outlet_nominal=12e5, T_nominal=800) "Turbine with default start values";
  Vessel after2(redeclare package Medium = Water, p_start=12.5e5, T_start=710, V=1) "Steam after the second turbine";
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance2(redeclare package Medium = Water, R=5e4);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet2(redeclare package Medium = Water, p=12e5, T=700, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T steam3(redeclare package Medium = Water, m_flow=1, T=520, nPorts=1);
  Vessel before3(redeclare package Medium = Water, p_start=2e5, T_start=500, V=1) "Steam before the compressor";
  Compressor compressor(redeclare package Medium = Water, p_a_start=1e5, p_b_start=3e5, T_a_start=600, m_flow_start=1, eta_mech=0.9) "Compressor with other start values";
  Vessel after3(redeclare package Medium = Water, p_start=3.9e5, T_start=620, V=1) "Steam after the compressor";
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance3(redeclare package Medium = Water, R=1e5);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet3(redeclare package Medium = Water, p=3e5, T=600, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet4(redeclare package Medium = Water, p=2e5, T=310, nPorts=1);
  TRANSFORM.Fluid.Machines.Pump_Controlled pump(redeclare package Medium = Water, N_nominal=1500, m_flow_nominal=1, dp_nominal=1e5, d_nominal=990) "Pump with default start values";
  Vessel after4(redeclare package Medium = Water, p_start=2.9e5, T_start=330, V=0.01) "Water after the pump";
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance4(redeclare package Medium = Water, R=1e5);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet4(redeclare package Medium = Water, p=2e5, T=300, nPorts=1);
  Modelica.Mechanics.Rotational.Sources.ConstantSpeed speed(w_fixed=300, useSupport=false) "Speed of the shafts";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={before1.volume.medium.T,after1.volume.medium.p,after2.volume.medium.p,before3.volume.medium.T,after3.volume.medium.p,after4.volume.medium.p}) "Temperatures before and pressures after the machines"
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(steam1.ports[1], before1.port_a);
  connect(before1.port_b, turbine1.portHP);
  connect(turbine1.portLP, after1.port_a);
  connect(after1.port_b, resistance1.port_a);
  connect(resistance1.port_b, outlet1.ports[1]);
  connect(steam2.ports[1], before2.port_a);
  connect(before2.port_b, turbine2.port_a);
  connect(turbine2.port_b, after2.port_a);
  connect(after2.port_b, resistance2.port_a);
  connect(resistance2.port_b, outlet2.ports[1]);
  connect(steam3.ports[1], before3.port_a);
  connect(before3.port_b, compressor.port_a);
  connect(compressor.port_b, after3.port_a);
  connect(after3.port_b, resistance3.port_a);
  connect(resistance3.port_b, outlet3.ports[1]);
  connect(inlet4.ports[1], pump.port_a);
  connect(pump.port_b, after4.port_a);
  connect(after4.port_b, resistance4.port_a);
  connect(resistance4.port_b, outlet4.ports[1]);
  connect(speed.flange, turbine1.shaft_a);
  connect(speed.flange, turbine2.shaft_a);
  connect(speed.flange, compressor.shaft_a);
  annotation (
    experiment(StopTime=20, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Volumes of steam or water stand before and after two turbines, a compressor and a pump. The volumes are part of another model, so that a start value of the machine would come before theirs. The machines have other start values, or their defaults.</p>
<ul>
<li>x[1], x[2]: temperature before <code>SteamTurbine</code>, 800 K at the start, and pressure after it, 12.5 bar.</li>
<li>x[3]: pressure after <code>Turbine_SinglePhase_Stodola</code>, 12.5 bar at the start.</li>
<li>x[4], x[5]: temperature before the compressor, 500 K at the start, and pressure after it, 3.9 bar.</li>
<li>x[6]: pressure after <code>Pump_Controlled</code>, 2.9 bar at the start.</li>
</ul>
<p>Status: validated (reference: the start values of the volumes at time 0; regression-locked afterwards).</p>
</html>"));
end StartValues_BesideMachines;
