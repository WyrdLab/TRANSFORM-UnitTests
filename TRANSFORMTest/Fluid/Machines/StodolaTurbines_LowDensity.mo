within TRANSFORMTest.Fluid.Machines;
model StodolaTurbines_LowDensity
  "Stodola turbine with a very thin gas, and both turbines without Stodola's law and without a nominal outlet pressure"
  extends TRANSFORM.Icons.Example;
  package Gas = Modelica.Media.IdealGases.SingleGases.He;
  package Steam = Modelica.Media.Water.StandardWater;
  TRANSFORM.Fluid.Machines.Turbine_SinglePhase_Stodola thin(redeclare package Medium = Gas,
    p_a_start=5000, p_b_start=2000, T_a_start=1100, m_flow_start=1.7) "0.0022 kg/m3 at the inlet";
  TRANSFORM.Fluid.Machines.Turbine_SinglePhase_Stodola linear(redeclare package Medium = Gas,
    p_a_start=20e5, T_a_start=700, m_flow_start=2.3, use_Stodola=false) "Flow over inlet pressure, p_b_start not set";
  TRANSFORM.Fluid.Machines.SteamTurbine linear_steam(redeclare package Medium = Steam,
    p_a_start=40e5, T_a_start=700, T_b_start=600, m_flow_start=3.1, use_Stodola=false)
    "Flow over inlet pressure, p_b_start not set";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet(redeclare package Medium = Gas, use_p_in=true, T=1100, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Gas, p=2000, T=800, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet_linear(redeclare package Medium = Gas, use_p_in=true, T=700, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet_linear(redeclare package Medium = Gas, p=9e5, T=500, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet_steam(redeclare package Medium = Steam, use_p_in=true, T=700, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet_steam(redeclare package Medium = Steam, p=15e5, T=600, nPorts=1);
  Modelica.Blocks.Sources.Ramp ramp(height=0.5, duration=10, offset=1) "Inlet pressures over their nominal values";
  Modelica.Blocks.Math.Gain p_thin(k=5000);
  Modelica.Blocks.Math.Gain p_linear(k=20e5);
  Modelica.Blocks.Math.Gain p_steam(k=40e5);
  TRANSFORM.Electrical.PowerConverters.Generator_Basic generator[3];
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3,
    x={thin.m_flow,linear.m_flow,linear_steam.m_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(ramp.y, p_thin.u);
  connect(ramp.y, p_linear.u);
  connect(ramp.y, p_steam.u);
  connect(p_thin.y, inlet.p_in);
  connect(p_linear.y, inlet_linear.p_in);
  connect(p_steam.y, inlet_steam.p_in);
  connect(inlet.ports[1], thin.port_a);
  connect(thin.port_b, outlet.ports[1]);
  connect(inlet_linear.ports[1], linear.port_a);
  connect(linear.port_b, outlet_linear.ports[1]);
  connect(inlet_steam.ports[1], linear_steam.portHP);
  connect(linear_steam.portLP, outlet_steam.ports[1]);
  connect(thin.shaft_b, generator[1].shaft);
  connect(linear.shaft_b, generator[2].shaft);
  connect(linear_steam.shaft_b, generator[3].shaft);
  annotation (experiment(StopTime=12, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>The inlet pressures rise from their nominal values to 1.5 times these in 10 s.</p>
<ul>
<li>x[1]: flow of helium of 0.0022 kg/m<sup>3</sup> by Stodola's law: 1.7 kg/s at the nominal point, 1.7*sqrt((1.5^2 - 0.4^2)/(1 - 0.4^2)) = 2.6815 kg/s at the end (constant inlet temperature).</li>
<li>x[2], x[3]: flow with <code>use_Stodola = false</code>, 2.3 and 3.1 kg/s, 1.5 times these at the end. <code>p_b_start</code> is left at its default, the inlet pressure, which has no part in this flow.</li>
</ul>
<p>Status: validated (reference: Stodola's law by hand).</p>
</html>"));
end StodolaTurbines_LowDensity;
