within TRANSFORMTest.Fluid.FittingsAndResistances;
model ElevationChange_BetweenVolumes "Height differences beside a volume, with nothing else on the way"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  parameter Modelica.Units.SI.Length dheight[3]={-3,-3,1.5};
  parameter Modelica.Units.SI.ThermalConductance UA[3]={1.5e4,5e3,2e3} "Heat into the volumes, from 600 K; the water stays liquid";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph tank[3](redeclare each package Medium = Medium, each p=2e5, each h=3e5, each nPorts=1) "Water of 2 bar and 72 degC"
    annotation (Placement(transformation(extent={{-90,-10},{-70,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.ElevationChange height[3](redeclare each package Medium = Medium, dheight=dheight)
    annotation (Placement(transformation(extent={{-50,-10},{-30,10}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volume[3](
    redeclare each package Medium = Medium,
    each p_start=2e5,
    each use_T_start=false,
    each h_start=3e5,
    Q_gen=UA .* (600 .- volume.medium.T),
    redeclare each model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.1),
    each energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    each massDynamics=Modelica.Fluid.Types.Dynamics.DynamicFreeInitial) "The enthalpy at the start is unknown"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.Valves.ValveLinear valve[3](redeclare each package Medium = Medium, each dp_nominal=1e5, each m_flow_nominal=70, each opening=1)
    annotation (Placement(transformation(extent={{30,-10},{50,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph outlet[3](redeclare each package Medium = Medium, each use_p_in=true, each h=4e5, each nPorts=1) "The first and the third receive water, from the second it flows back"
    annotation (Placement(transformation(extent={{90,-10},{70,10}})));
  package Gas = TRANSFORM.Media.IdealGases.MixtureGases.HeXe;
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT gasTank(redeclare package Medium = Gas, p=2e6, T=700, nPorts=1) "Helium-xenon, a mixture"
    annotation (Placement(transformation(extent={{-90,-60},{-70,-40}})));
  TRANSFORM.Fluid.FittingsAndResistances.ElevationChange gasHeight(redeclare package Medium = Gas, dheight=-3)
    annotation (Placement(transformation(extent={{-50,-60},{-30,-40}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume gasVolume(
    redeclare package Medium = Gas,
    p_start=2e6,
    T_start=700,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.1),
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    massDynamics=Modelica.Fluid.Types.Dynamics.DynamicFreeInitial)
    annotation (Placement(transformation(extent={{-10,-60},{10,-40}})));
  TRANSFORM.Fluid.Valves.ValveLinear gasValve(redeclare package Medium = Gas, dp_nominal=1e4, m_flow_nominal=5, opening=1)
    annotation (Placement(transformation(extent={{30,-60},{50,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT gasOutlet(redeclare package Medium = Gas, use_p_in=true, T=700, nPorts=1)
    annotation (Placement(transformation(extent={{90,-60},{70,-40}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={height[1].port_a.m_flow,volume[1].medium.h,height[2].port_a.m_flow,volume[3].medium.h,gasHeight.port_a.m_flow})
    annotation (Placement(transformation(extent={{80,-90},{100,-70}})));
equation
  outlet.p_in = {1.8e5,2.6e5,1.7e5} + 1e4*sin(2*Modelica.Constants.pi*time/20)*{1,1,1};
  gasOutlet.p_in = 2e6 + 100*sin(2*Modelica.Constants.pi*time/20);
  connect(tank.ports[1], height.port_a) annotation (Line(points={{-70,0},{-47,0}}, color={0,127,255}));
  connect(height.port_b, volume.port_a) annotation (Line(points={{-33,0},{-6,0}}, color={0,127,255}));
  connect(volume.port_b, valve.port_a) annotation (Line(points={{6,0},{30,0}}, color={0,127,255}));
  connect(valve.port_b, outlet.ports[1]) annotation (Line(points={{50,0},{70,0}}, color={0,127,255}));
  connect(gasTank.ports[1], gasHeight.port_a) annotation (Line(points={{-70,-50},{-47,-50}}, color={0,127,255}));
  connect(gasHeight.port_b, gasVolume.port_a) annotation (Line(points={{-33,-50},{-6,-50}}, color={0,127,255}));
  connect(gasVolume.port_b, gasValve.port_a) annotation (Line(points={{6,-50},{30,-50}}, color={0,127,255}));
  connect(gasValve.port_b, gasOutlet.ports[1]) annotation (Line(points={{50,-50},{70,-50}}, color={0,127,255}));
  annotation (experiment(StopTime=20, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of <code>ElevationChange</code> where nothing else on the way sets the flow. Three height differences (3 m down, 3 m down, 1.5 m up) join a tank with water of 2 bar and 72 degC directly to a heated volume of
0.1 m3 whose energy starts in steady state. A valve (70 kg/s at 1 bar) leads on to a pressure that swings by 0.1 bar. In the second one the water flows back, and the density stays that of the tank.
A fourth one, 3 m down, does the same with a mixture of helium and xenon of 20 bar and 700 K without heat; the valve (5 kg/s at 0.1 bar) leads to 20 bar, swinging by 1 mbar.</p>
<p>x[1]: flow through the first. x[2]: enthalpy of its volume. x[3]: flow through the second. x[4]: enthalpy of the third volume. x[5]: flow of the gas.</p>
<p>Status: validated (reference: density*gravity*height, the line of the valve and the steady heat balance of the volumes at the start, solved outside Modelica with IAPWS properties of water; ideal gas law for the mixture).</p>
</html>"));
end ElevationChange_BetweenVolumes;
