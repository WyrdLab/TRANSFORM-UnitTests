within TRANSFORMTest.Fluid.Volumes;
model Vessels_TubeVolume "Deaerator and boiler drum with tubes inside, which take room from the vapor"
  extends TRANSFORM.Icons.Example;
  import Modelica.Constants.pi;
  import Modelica.Fluid.Types.Dynamics;
  package Medium = Modelica.Media.Water.StandardWater;
  parameter SI.Pressure p_start=10e5 "Start pressure";
  parameter SI.Length level_start=0.8 "Start level";
  parameter SI.Length r_inner=0.5 "Radius of the vessels";
  parameter SI.Length length=2 "Height of the vessels";
  parameter Real nTubes=100 "Tubes in each vessel";
  parameter SI.Length r_tube=0.02 "Inner radius of a tube";
  parameter SI.Length th_tube=0.0025 "Wall thickness of a tube";
  parameter SI.Length length_tube=1.2 "Length of a tube";
  parameter SI.MassFlowRate m_flow=1 "Liquid drained from the deaerator and fed to the drum";
  final parameter SI.Volume V_free=pi*r_inner^2*length - nTubes*pi*(r_tube + th_tube)^2*length_tube "Room for water and steam, by hand";
  final parameter SI.Volume V_l=pi*r_inner^2*level_start "Liquid at the start, by hand";
  final parameter SI.Density d_l=Medium.bubbleDensity(Medium.setSat_p(p_start)) "Saturated liquid at the start";
  final parameter SI.Density d_v=Medium.dewDensity(Medium.setSat_p(p_start)) "Saturated steam at the start";
  final parameter SI.SpecificEnthalpy h_l=Medium.bubbleEnthalpy(Medium.setSat_p(p_start)) "Saturated liquid at the start";
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  model Vessel = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.withInternals.Cylinder_wInternalPipe (
      length=2,
      r_inner=0.5,
      th_wall=0.01,
      nTubes=100,
      r_tube_inner=0.02,
      th_tube=0.0025,
      length_tube=1.2) "Upright vessel with tubes";
  model OwnVessel "The same vessel, written as a user would on PartialInternal"
    extends TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.withInternals.PartialInternal(
      V_liquid(start=V_liquid_start),
      V_vapor(start=V_vapor_start),
      V_internals=100*pi*0.0225^2*1.2,
      surfaceAreaInt_WInt=100*2*pi*0.02*1.2,
      surfaceAreaInt_WExt=100*2*pi*0.0225*1.2,
      level_meas_min=-level_0,
      level_meas_max=2 - level_0,
      V_liquid_start=pi*0.5^2*level_start,
      V_vapor_start=pi*0.5^2*(2 - level_start) - 100*pi*0.0225^2*1.2);
  equation
    V = pi*0.5^2*2;
    V_liquid = pi*0.5^2*level;
    V_vapor = V - V_liquid - V_displaced;
    V_wall = pi*(0.51^2 - 0.5^2)*2;
    surfaceArea = 2*pi*0.5*2 + 2*pi*0.5^2;
    surfaceArea_WL = 2*pi*0.5*level + pi*0.5^2;
    surfaceArea_WV = surfaceArea - surfaceArea_WL;
    surfaceArea_VL = pi*0.5^2;
    surfaceArea_outer = 2*pi*0.51*2 + 2*pi*0.51^2;
  end OwnVessel;
  TRANSFORM.Fluid.Volumes.Deaerator deaerator(
    redeclare package Medium = Medium,
    redeclare model Geometry = Vessel,
    use_VaporMass=true,
    energyDynamics=Dynamics.FixedInitial,
    p_start=p_start,
    level_start=level_start,
    d_wall=8000,
    cp_wall=500,
    alpha_internal=0) annotation (Placement(transformation(extent={{-10,20},{10,40}})));
  TRANSFORM.Fluid.Volumes.BoilerDrum drum(
    redeclare package Medium = Medium,
    redeclare model Geometry = Vessel,
    energyDynamics=Dynamics.FixedInitial,
    p_vapor_start=p_start,
    level_start=level_start,
    Twall_start=Medium.saturationTemperature(p_start),
    d_wall=8000,
    cp_wall=500,
    alpha_WL=0,
    alpha_WV=0) annotation (Placement(transformation(extent={{-10,-60},{10,-40}})));
  TRANSFORM.Fluid.Volumes.BoilerDrum drum_free(
    redeclare package Medium = Medium,
    redeclare model Geometry = Vessel,
    p_vapor_start=p_start,
    level_start=level_start,
    Twall_start=Medium.saturationTemperature(p_start),
    d_wall=8000,
    cp_wall=500,
    alpha_WL=0,
    alpha_WV=0) "Default dynamics: only start values, no fixed start" annotation (Placement(transformation(extent={{30,-60},{50,-40}})));
  TRANSFORM.Fluid.Volumes.BoilerDrum drum_own(
    redeclare package Medium = Medium,
    redeclare model Geometry = OwnVessel,
    p_vapor_start=p_start,
    level_start=level_start,
    Twall_start=Medium.saturationTemperature(p_start),
    d_wall=8000,
    cp_wall=500,
    alpha_WL=0,
    alpha_WV=0) "Default dynamics: only start values, no fixed start" annotation (Placement(transformation(extent={{70,-60},{90,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h drain(
    redeclare package Medium = Medium,
    m_flow=-m_flow,
    h=h_l,
    nPorts=1) annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h feed(
    redeclare package Medium = Medium,
    m_flow=m_flow,
    h=h_l,
    nPorts=1) annotation (Placement(transformation(extent={{-60,-80},{-40,-60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h feed_free[2](
    redeclare each package Medium = Medium,
    each m_flow=m_flow,
    each h=h_l,
    each nPorts=1) annotation (Placement(transformation(extent={{0,-90},{20,-70}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=8,
    x={deaerator.m,deaerator.medium.p/1e5,deaerator.geometry.V_vapor,drum.V_vapor,drum.medium_vapor.p/1e5,drum_free.level,drum_own.level,drum_own.V_vapor},
    x_reference={V_l*d_l + (V_free - V_l)*d_v - m_flow*time,deaerator.medium.p/1e5,V_free - pi*r_inner^2*deaerator.level,V_free - pi*r_inner^2*drum.level,drum.medium_vapor.p/1e5,
        drum.level,drum.level,V_free - pi*r_inner^2*drum_own.level})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(feed_free[1].ports[1], drum_free.riserPort) annotation (Line(points={{20,-80},{33,-80},{33,-58}}, color={0,127,255}));
  connect(feed_free[2].ports[1], drum_own.riserPort) annotation (Line(points={{20,-80},{73,-80},{73,-58}}, color={0,127,255}));
  connect(drain.ports[1], deaerator.drain) annotation (Line(points={{-40,0},{0,0},{0,22}}, color={0,127,255}));
  connect(feed.ports[1], drum.riserPort) annotation (Line(points={{-40,-70},{-7,-70},{-7,-58}}, color={0,127,255}));
  annotation (experiment(StopTime=100, Interval=1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for vessels with tubes inside: <code>TRANSFORM.Fluid.Volumes.Deaerator</code> with <code>use_VaporMass=true</code> and
<code>BoilerDrum</code>, both with the vessel <code>Cylinder_wInternalPipe</code>, whose tubes take 20 % of the room above the liquid. 1 kg/s of saturated
liquid is drained from the deaerator and fed to the drum. Two more drums get the same flow: they have the default dynamics, with start values only, and the second has a vessel of its own
built on <code>PartialInternal</code>. All three drums do the same.</p>
<p>x[1]: mass in the deaerator (kg). x[2]: its pressure (bar). x[3], x[4]: vapor volume of the deaerator and of the drum (m3). x[5]: pressure of the drum (bar).
x[6], x[7]: level of the two other drums (m). x[8]: vapor volume of the last one (m3).</p>
<p>Status: validated for x[1] to x[4] and x[8] and for the start of x[6] and x[7] (reference: room of the vessel less that of the tubes by hand; balances of mass and internal energy of saturated water solved outside
Modelica, properties of CoolProp), regression-locked for x[5] and the rest of x[6] and x[7].</p>
</html>"));
end Vessels_TubeVolume;
