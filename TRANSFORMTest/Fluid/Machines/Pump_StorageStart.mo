within TRANSFORMTest.Fluid.Machines;
model Pump_StorageStart "The fluid held in a pump starts at the temperature or enthalpy given for port b"
  extends TRANSFORM.Icons.Example;
  // Pumps with a fluid volume and energyDynamics = DynamicFreeInitial, the default: the start values are guesses,
  // and nothing else gives the temperature of the held fluid. The outlet is a fixed pressure.
  package Water = Modelica.Media.Water.StandardWater;
  package Helium = Modelica.Media.IdealGases.SingleGases.He "States p and T";
  parameter Modelica.Units.SI.Volume V=0.01 "Fluid volume of each pump";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T inlet[4](redeclare package Medium = Water, each m_flow=1, each T=300, each nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T inletHe[2](redeclare package Medium = Helium, each m_flow=0.01, each T=500, each nPorts=1);
  TRANSFORM.Fluid.Machines.Pump_Controlled controlled(redeclare package Medium = Water, V=V, m_flow_nominal=1, dp_nominal=3e5, d_nominal=1000,
    p_a_start=5e5, p_b_start=8e5, T_a_start=300, T_b_start=350, m_flow_start=1) "Start temperature of 350 K";
  TRANSFORM.Fluid.Machines.TurboPump turbo(redeclare package Medium = Water, V=V, omega_nominal=157, m_flow_nominal=1, dp_nominal=3e5, d_nominal=1000,
    p_a_start=5e5, p_b_start=8e5, T_a_start=300, T_b_start=340, m_flow_start=1) "Start temperature of 340 K";
  TRANSFORM.Fluid.Machines.Pump_FourQuadrant fourQuadrant(redeclare package Medium = Water, V=V, omega_nominal=157, m_flow_nominal=1, dp_nominal=3e5, d_nominal=1000,
    p_a_start=5e5, p_b_start=8e5, T_a_start=300, T_b_start=330, m_flow_start=1) "Start temperature of 330 K";
  TRANSFORM.Fluid.Machines.Pump_Controlled enthalpy(redeclare package Medium = Water, V=V, m_flow_nominal=1, dp_nominal=3e5, d_nominal=1000,
    p_a_start=5e5, p_b_start=8e5, use_T_start=false, h_a_start=1.2e5, h_b_start=2.5e5, m_flow_start=1) "Start enthalpy of 250 kJ/kg";
  TRANSFORM.Fluid.Machines.Pump_Controlled helium(redeclare package Medium = Helium, V=V, m_flow_nominal=0.01, dp_nominal=2e4, d_nominal=0.8,
    p_a_start=8e5, p_b_start=8.2e5, T_a_start=500, T_b_start=600, m_flow_start=0.01) "Start temperature of 600 K";
  TRANSFORM.Fluid.Machines.Pump_Controlled heliumEnthalpy(redeclare package Medium = Helium, V=V, m_flow_nominal=0.01, dp_nominal=2e4, d_nominal=0.8,
    p_a_start=8e5, p_b_start=8.2e5, use_T_start=false, h_a_start=Helium.specificEnthalpy_pT(8e5, 500), h_b_start=Helium.specificEnthalpy_pT(8.2e5, 550), m_flow_start=0.01) "Start enthalpy of 550 K";
  Modelica.Mechanics.Rotational.Sources.ConstantSpeed speed[2](each w_fixed=157, each useSupport=false);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Water, p=8e5, T=300, nPorts=4);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outletHe(redeclare package Medium = Helium, p=8.2e5, T=500, nPorts=2);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={controlled.medium.T,turbo.medium.T,fourQuadrant.medium.T,helium.medium.T,enthalpy.medium.h/1000,heliumEnthalpy.medium.T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(inlet[1].ports[1], controlled.port_a);
  connect(inlet[2].ports[1], turbo.port_a);
  connect(inlet[3].ports[1], fourQuadrant.port_a);
  connect(inlet[4].ports[1], enthalpy.port_a);
  connect(inletHe[1].ports[1], helium.port_a);
  connect(inletHe[2].ports[1], heliumEnthalpy.port_a);
  connect(controlled.port_b, outlet.ports[1]);
  connect(turbo.port_b, outlet.ports[2]);
  connect(fourQuadrant.port_b, outlet.ports[3]);
  connect(enthalpy.port_b, outlet.ports[4]);
  connect(helium.port_b, outletHe.ports[1]);
  connect(heliumEnthalpy.port_b, outletHe.ports[2]);
  connect(speed[1].flange, turbo.shaft);
  connect(speed[2].flange, fourQuadrant.shaft);
  annotation (experiment(StopTime=100, Interval=0.5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: <code>Pump_Controlled</code>, <code>TurboPump</code> and <code>Pump_FourQuadrant</code> with a fluid volume start at <code>T_b_start</code>, in water
and in helium, or at <code>h_b_start</code> with <code>use_T_start = false</code>. The start values are guesses (<code>energyDynamics = DynamicFreeInitial</code>).</p>
</html>"));
end Pump_StorageStart;
