within TRANSFORMTest.Fluid.Volumes;
model Vessels_VaporMass "Deaerator and condenser with and without the mass of the vapor above the liquid"
  extends TRANSFORM.Icons.Example;
  import Modelica.Fluid.Types.Dynamics;
  package Medium = Modelica.Media.Water.StandardWater;
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.Deaerator liquidOnly(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.Cylinder (length=10, r_inner=1, th_wall=0.01),
    p_start=2e5,
    level_start=0.2,
    d_wall=8000,
    cp_wall=500,
    alpha_internal=0) "Default: the vapor holds no mass; default start" annotation (Placement(transformation(extent={{-10,40},{10,60}})));
  TRANSFORM.Fluid.Volumes.Deaerator withVapor(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.Cylinder (length=10, r_inner=1, th_wall=0.01),
    use_VaporMass=true,
    energyDynamics=Dynamics.FixedInitial,
    p_start=2e5,
    level_start=0.2,
    d_wall=8000,
    cp_wall=500,
    alpha_internal=0) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.Volumes.Condenser condenser(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.withInternals.Cylinder_wInternalPipe (
        orientation="Horizontal",
        length=5,
        r_inner=1.5,
        nTubes=1800,
        r_tube_inner=0.008,
        th_tube=0.002,
        th_wall=0.001),
    use_VaporMass=true,
    energyDynamics=Dynamics.FixedInitial,
    use_T_start=false,
    level_start=0.3,
    p_start=1e4,
    alphaInt_WExt=0.001,
    R_b_coolant=1e3) "Next to no heat to the tubes" annotation (Placement(transformation(extent={{-10,-60},{10,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h steam[3](
    redeclare each package Medium = Medium,
    each m_flow=1,
    h={2.9e6,2.9e6,2.4e6},
    each nPorts=1) annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h drain[3](
    redeclare each package Medium = Medium,
    each m_flow=-0.5,
    each h=5e5,
    each nPorts=1) annotation (Placement(transformation(extent={{-60,-90},{-40,-70}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h coolant(
    redeclare package Medium = Medium,
    m_flow=30,
    h=1e5,
    nPorts=1) annotation (Placement(transformation(extent={{80,-50},{60,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph coolant_out(
    redeclare package Medium = Medium,
    p=1e5,
    h=1e5,
    nPorts=1) annotation (Placement(transformation(extent={{80,-80},{60,-60}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={liquidOnly.medium.p/1e5,liquidOnly.level,withVapor.medium.p/1e5,withVapor.level,
        condenser.medium.p/1e5,condenser.level}) annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(steam[1].ports[1], liquidOnly.feed) annotation (Line(points={{-40,0},{-30,0},{-30,57},{-7,57}}, color={0,127,255}));
  connect(steam[2].ports[1], withVapor.feed) annotation (Line(points={{-40,0},{-30,0},{-30,7},{-7,7}}, color={0,127,255}));
  connect(steam[3].ports[1], condenser.portSteamFeed) annotation (Line(points={{-40,0},{-30,0},{-30,-43},{-7,-43}}, color={0,127,255}));
  connect(drain[1].ports[1], liquidOnly.drain) annotation (Line(points={{-40,-80},{24,-80},{24,30},{0,30},{0,42}}, color={0,127,255}));
  connect(drain[2].ports[1], withVapor.drain) annotation (Line(points={{-40,-80},{24,-80},{24,-20},{0,-20},{0,-8}}, color={0,127,255}));
  connect(drain[3].ports[1], condenser.portFluidDrain) annotation (Line(points={{-40,-80},{0,-80},{0,-57.8}}, color={0,127,255}));
  connect(coolant.ports[1], condenser.portCoolant_a) annotation (Line(points={{60,-40},{40,-40},{40,-46},{11,-46}}, color={0,127,255}));
  connect(condenser.portCoolant_b, coolant_out.ports[1]) annotation (Line(points={{11,-52},{40,-52},{40,-70},{60,-70}}, color={0,127,255}));
  annotation (experiment(StopTime=100, Interval=1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>use_VaporMass</code> of <code>TRANSFORM.Fluid.Volumes.Deaerator</code> and <code>Condenser</code>, and for the start of a
<code>Deaerator</code> with the default dynamics from <code>p_start</code> and <code>level_start</code>. Each vessel holds little liquid and takes in 1 kg/s of
steam, while 0.5 kg/s of saturated liquid is drained.</p>
<p>x[1], x[2]: pressure (bar) and level of a deaerator of 31 m3 with the default, where only the liquid counts. x[3], x[4]: the same with
<code>use_VaporMass=true</code>. x[5], x[6]: the same for a condenser of 35 m3 with 2.8 m3 of tubes.</p>
<p>Status: validated (reference: mass and energy balance of saturated liquid, and of saturated liquid and vapor in the volume of the vessel, solved outside
Modelica with another implementation of the water properties).</p>
</html>"));
end Vessels_VaporMass;
