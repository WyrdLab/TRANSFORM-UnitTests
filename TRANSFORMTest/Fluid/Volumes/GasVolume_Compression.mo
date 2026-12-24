within TRANSFORMTest.Fluid.Volumes;
model GasVolume_Compression "Gas above a liquid that rises and falls, and steam in a volume that changes"
  extends TRANSFORM.Icons.Example;
  package Water = Modelica.Media.Water.StandardWater;
  package Air = Modelica.Media.Air.SimpleAir;
  package Simple = Modelica.Media.Water.ConstantPropertyLiquidWater "Incompressible, singleState = true";
  parameter SI.Volume V_vessel=3 "Volume of the closed vessel";
  parameter SI.MassFlowRate m_flow=8;
  parameter SI.SpecificEnthalpy h_in=1.3e5;
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume gas(
    redeclare package Medium = Air,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=V_vessel - liquid.V),
    p_start=20e5,
    T_start=295,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "Closed gas space" annotation (Placement(transformation(extent={{-50,30},{-30,50}})));
  TRANSFORM.Fluid.Volumes.DumpTank liquid(
    redeclare package Medium = Water,
    A=1,
    level_start=1.8,
    p_surface=gas.medium.p,
    p_start=20e5,
    T_start=295,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "Liquid below the gas" annotation (Placement(transformation(extent={{-50,-10},{-30,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h source(
    redeclare package Medium = Water,
    use_m_flow_in=true,
    h=h_in,
    nPorts=1) annotation (Placement(transformation(extent={{-50,-60},{-30,-40}})));
  TRANSFORM.Fluid.Volumes.MixingVolume steam(
    redeclare package Medium = Water,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=2 + sin(2*Modelica.Constants.pi*time/100)),
    p_start=30e5,
    use_T_start=false,
    h_start=2.5e6,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "Closed volume of wet steam" annotation (Placement(transformation(extent={{30,-10},{50,10}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume simple(
    redeclare package Medium = Simple,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=2 + sin(2*Modelica.Constants.pi*time/100)),
    p_start=100e5,
    T_start=300,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "Volume that takes liquid in and pushes it out" annotation (Placement(transformation(extent={{30,-50},{50,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT reservoir(
    redeclare package Medium = Simple,
    p=100e5,
    T=310,
    nPorts=1) annotation (Placement(transformation(extent={{90,-50},{70,-30}})));
  SI.Energy U=gas.U + liquid.U "Energy in the vessel";
  parameter SI.Energy U_start(fixed=false);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={gas.medium.T,gas.medium.p/1e5,liquid.level,(U - U_start)/1e6,steam.medium.p/1e5,steam.medium.h/1e6,simple.medium.T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
initial equation
  U_start = U;
equation
  source.m_flow_in = if time < 50 then m_flow else -m_flow;
  connect(source.ports[1], liquid.port_b) annotation (Line(points={{-30,-50},{-20,-50},{-20,-20},{-40,-20},{-40,-8.4}}, color={0,127,255}));
  connect(simple.port_b, reservoir.ports[1]) annotation (Line(points={{46,-40},{70,-40}}, color={0,127,255}));
  annotation (experiment(StopTime=100, Interval=0.5, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the work of a volume that changes, in <code>SimpleVolume</code>, <code>MixingVolume</code> and
<code>DumpTank</code>. A closed vessel of 3 m3 holds water and air at 20 bar; water flows in for 50 s and out for 50 s. Beside it, 2 m3 of wet steam at
30 bar is expanded to 3 m3 and compressed to 1 m3, and a volume of the same size takes a liquid of 310 K in from a reservoir at 100 bar and pushes it
out. No heat is exchanged.</p>
<p>x[1], x[2]: temperature and pressure (bar) of the air. x[3]: level. x[4]: energy the vessel gained (MJ). x[5], x[6]: pressure (bar) and enthalpy
(MJ/kg) of the steam. x[7]: temperature of the liquid, whose medium has <code>singleState = true</code>: it changes only by mixing.</p>
<p>Status: validated (reference: change of state at constant entropy, and the enthalpy that the water carries in and out; steam properties of another
code).</p>
</html>"));
end GasVolume_Compression;
