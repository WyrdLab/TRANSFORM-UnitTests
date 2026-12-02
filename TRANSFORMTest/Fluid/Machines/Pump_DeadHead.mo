within TRANSFORMTest.Fluid.Machines;
model Pump_DeadHead
  "TurboPump at design speed started against a closed valve: zero flow, then a ramp to design flow"
  extends TRANSFORM.Icons.Example;
  // Three TurboPumps run at their design speed with the flow imposed at port_a: exactly zero until
  // t_open, then a ramp to the design flow over t_ramp. The outlet is a fixed pressure.
  //   pumpW0: water, no volume (V = 0). At zero flow the enthalpy rise is regularized, so the
  //           run starts; the shaft power is not given to the fluid and W_lost equals it.
  //   pumpW:  water, V = 1 L. The shaft power heats the held water (h_V rises), which the flow
  //           then flushes out.
  //   pumpHe: helium, V = 1 L, a small circulator (an ideal gas, whose states are p and T). At
  //           fixed outlet pressure the heated gas expands, so the held mass m falls while h_V
  //           rises, and the expelled gas carries the shaft power out.
  //   unitTests.x: pumpW0.W_lost, pumpW.h_V, pumpHe.h_V and pumpHe.m, compared with the baseline.
  // Not checked: the outlet temperature of pumpW0 (not physical at zero flow), reverse flow.
  package Water = Modelica.Media.Water.StandardWater;
  package Helium = Modelica.Media.IdealGases.SingleGases.He;
  parameter SI.Time t_open = 10 "End of the closed-valve start";
  parameter SI.Time t_ramp = 20 "Duration of the ramp to design flow";
  parameter SI.Pressure p_out = 20e5 "Water outlet pressure";
  parameter SI.PressureDifference dp_nominal = 3e5 "Water pumps' design pressure rise";
  parameter SI.MassFlowRate m_flow_nominal = 50 "Water pumps' design mass flow rate";
  parameter SI.AngularVelocity omega_nominal = 157 "Water pumps' design speed (1500 rpm)";
  parameter SI.Temperature T = 300 "Water temperature at the boundaries";
  parameter SI.Volume V = 1e-3 "Fluid volume of pumpW and pumpHe";
  parameter SI.Pressure p_He = 4.8e6 "Helium outlet pressure";
  parameter SI.PressureDifference dp_He = 2e4 "Helium circulator's design pressure rise";
  parameter SI.MassFlowRate m_flow_He = 0.1 "Helium circulator's design mass flow rate";
  parameter SI.AngularVelocity omega_He = 2200 "Helium circulator's design speed";
  parameter SI.Temperature T_He = 573.15 "Helium temperature at the boundaries";
  TRANSFORM.Fluid.Machines.TurboPump pumpW0(redeclare package Medium = Water,
    omega_nominal=omega_nominal, m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    p_a_start=p_out - dp_nominal, p_b_start=p_out, T_a_start=T, m_flow_start=0)
    "Water, no volume";
  TRANSFORM.Fluid.Machines.TurboPump pumpW(redeclare package Medium = Water, V=V,
    omega_nominal=omega_nominal, m_flow_nominal=m_flow_nominal, dp_nominal=dp_nominal,
    p_a_start=p_out - dp_nominal, p_b_start=p_out, T_a_start=T, m_flow_start=0)
    "Water, with a volume";
  TRANSFORM.Fluid.Machines.TurboPump pumpHe(redeclare package Medium = Helium, V=V,
    omega_nominal=omega_He, m_flow_nominal=m_flow_He, dp_nominal=dp_He,
    p_a_start=p_He - dp_He, p_b_start=p_He, T_a_start=T_He, m_flow_start=0)
    "Helium, with a volume";
  Modelica.Blocks.Sources.Ramp r(height=1, duration=t_ramp, startTime=t_open)
    "Fraction of the design flow: 0, then a ramp to 1";
  Modelica.Blocks.Sources.RealExpression m_flow_W(y=m_flow_nominal*r.y) "Water flow";
  Modelica.Blocks.Sources.RealExpression m_flow_He_in(y=m_flow_He*r.y) "Helium flow";
  Modelica.Blocks.Sources.RealExpression w_W(y=omega_nominal) "Water pumps' speed";
  Modelica.Blocks.Sources.RealExpression w_He(y=omega_He) "Helium circulator's speed";
  Modelica.Mechanics.Rotational.Sources.Speed speedW0(exact=true);
  Modelica.Mechanics.Rotational.Sources.Speed speedW(exact=true);
  Modelica.Mechanics.Rotational.Sources.Speed speedHe(exact=true);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T inW0(redeclare package Medium = Water,
    use_m_flow_in=true, T=T, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T inW(redeclare package Medium = Water,
    use_m_flow_in=true, T=T, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T inHe(redeclare package Medium = Helium,
    use_m_flow_in=true, T=T_He, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outW(redeclare package Medium = Water,
    p=p_out, T=T, nPorts=2);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outHe(redeclare package Medium = Helium,
    p=p_He, T=T_He, nPorts=1);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={pumpW0.W_lost, pumpW.h_V,
    pumpHe.h_V, pumpHe.m})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(w_W.y, speedW0.w_ref);
  connect(w_W.y, speedW.w_ref);
  connect(w_He.y, speedHe.w_ref);
  connect(speedW0.flange, pumpW0.shaft);
  connect(speedW.flange, pumpW.shaft);
  connect(speedHe.flange, pumpHe.shaft);
  connect(m_flow_W.y, inW0.m_flow_in);
  connect(m_flow_W.y, inW.m_flow_in);
  connect(m_flow_He_in.y, inHe.m_flow_in);
  connect(inW0.ports[1], pumpW0.port_a);
  connect(inW.ports[1], pumpW.port_a);
  connect(inHe.ports[1], pumpHe.port_a);
  connect(pumpW0.port_b, outW.ports[1]);
  connect(pumpW.port_b, outW.ports[2]);
  connect(pumpHe.port_b, outHe.ports[1]);
  annotation (experiment(StopTime=60, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: <code>TRANSFORM.Fluid.Machines.TurboPump</code> started against a closed
valve, without a volume and with one, in water and in helium.</p>
</html>"));
end Pump_DeadHead;
