within TRANSFORMTest.Fluid.Volumes;
model Vessels_FreeStart "Condensers and deaerator with the default free start, with and without the mass of the vapor"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.Condenser liquidOnly(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.withInternals.Cylinder_wInternalPipe (
        orientation="Horizontal",
        length=5,
        r_inner=1.5,
        nTubes=1800,
        r_tube_inner=0.008,
        th_tube=0.002,
        th_wall=0.001),
    p_start=0.1e5,
    level_start=0.5,
    alphaInt_WExt=0.001, R_b_coolant=1e3) annotation (Placement(transformation(extent={{-10,60},{10,80}})));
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
    p_start=0.12e5,
    level_start=0.3,
    alphaInt_WExt=0.001, R_b_coolant=1e3) annotation (Placement(transformation(extent={{-10,20},{10,40}})));
  TRANSFORM.Fluid.Volumes.Condenser2 condenser2(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.withInternals.Cylinder_wInternalPipe (
        orientation="Horizontal",
        length=6,
        r_inner=1.2,
        nTubes=1000,
        r_tube_inner=0.01,
        th_tube=0.002,
        th_wall=0.001),
    use_VaporMass=true,
    p_start=0.2e5,
    level_start=0.4,
    alphaInt_WExt=0.001) annotation (Placement(transformation(extent={{-10,-20},{10,0}})));
  TRANSFORM.Fluid.Volumes.Deaerator deaerator(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.Cylinder (length=10, r_inner=1, th_wall=0.01),
    use_VaporMass=true,
    p_start=3e5,
    level_start=0.2,
    d_wall=8000,
    cp_wall=500,
    alpha_internal=0) annotation (Placement(transformation(extent={{-10,-60},{10,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h steam[4](
    redeclare each package Medium = Medium,
    each m_flow=1,
    h={2.4e6,2.45e6,2.5e6,2.9e6},
    each nPorts=1) annotation (Placement(transformation(extent={{-60,20},{-40,40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h drain[4](
    redeclare each package Medium = Medium,
    each m_flow=-0.5,
    each h=3e5,
    each nPorts=1) annotation (Placement(transformation(extent={{-60,-80},{-40,-60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h coolant[3](
    redeclare each package Medium = Medium,
    each m_flow=30,
    each h=1e5,
    each nPorts=1) annotation (Placement(transformation(extent={{80,40},{60,60}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph coolant_out[3](
    redeclare each package Medium = Medium,
    each p=1e5,
    each h=1e5,
    each nPorts=1) annotation (Placement(transformation(extent={{80,-20},{60,0}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={liquidOnly.medium.p/1e5,liquidOnly.m,condenser.medium.p/1e5,condenser.m,
        condenser2.medium.p/1e5,deaerator.medium.p/1e5}) annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(steam[1].ports[1], liquidOnly.portSteamFeed) annotation (Line(points={{-40,30},{-30,30},{-30,77},{-7,77}}, color={0,127,255}));
  connect(drain[1].ports[1], liquidOnly.portFluidDrain) annotation (Line(points={{-40,-70},{-20,-70},{-20,60},{0,60},{0,62}}, color={0,127,255}));
  connect(coolant[1].ports[1], liquidOnly.portCoolant_a) annotation (Line(points={{60,50},{40,50},{40,74},{11,74}}, color={0,127,255}));
  connect(liquidOnly.portCoolant_b, coolant_out[1].ports[1]) annotation (Line(points={{11,68},{50,68},{50,-10},{60,-10}}, color={0,127,255}));
  connect(steam[2].ports[1], condenser.portSteamFeed) annotation (Line(points={{-40,30},{-30,30},{-30,37},{-7,37}}, color={0,127,255}));
  connect(drain[2].ports[1], condenser.portFluidDrain) annotation (Line(points={{-40,-70},{-20,-70},{-20,20},{0,20},{0,22}}, color={0,127,255}));
  connect(coolant[2].ports[1], condenser.portCoolant_a) annotation (Line(points={{60,50},{40,50},{40,34},{11,34}}, color={0,127,255}));
  connect(condenser.portCoolant_b, coolant_out[2].ports[1]) annotation (Line(points={{11,28},{50,28},{50,-10},{60,-10}}, color={0,127,255}));
  connect(steam[3].ports[1], condenser2.portSteamFeed) annotation (Line(points={{-40,30},{-30,30},{-30,-3},{-7,-3}}, color={0,127,255}));
  connect(drain[3].ports[1], condenser2.portFluidDrain) annotation (Line(points={{-40,-70},{-20,-70},{-20,-20},{0,-20},{0,-18}}, color={0,127,255}));
  connect(coolant[3].ports[1], condenser2.portCoolant_a) annotation (Line(points={{60,50},{40,50},{40,-6},{11,-6}}, color={0,127,255}));
  connect(condenser2.portCoolant_b, coolant_out[3].ports[1]) annotation (Line(points={{11,-12},{50,-12},{50,-10},{60,-10}}, color={0,127,255}));
  connect(steam[4].ports[1], deaerator.feed) annotation (Line(points={{-40,30},{-30,30},{-30,-43},{-7,-43}}, color={0,127,255}));
  connect(drain[4].ports[1], deaerator.drain) annotation (Line(points={{-40,-70},{-20,-70},{-20,-60},{0,-60},{0,-58}}, color={0,127,255}));
  annotation (experiment(StopTime=100, Interval=1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the default start (<code>DynamicFreeInitial</code>) of <code>TRANSFORM.Fluid.Volumes.Condenser</code>, <code>Condenser2</code> and
<code>Deaerator</code>. Each vessel starts at <code>p_start</code> and <code>level_start</code>, takes in 1 kg/s of steam and gives off 0.5 kg/s of
saturated liquid; next to no heat goes to the tubes.</p>
<p>x[1], x[2]: pressure (bar) and mass (kg) of a condenser in which only the liquid counts. x[3], x[4]: the same with <code>use_VaporMass=true</code>.
x[5], x[6]: pressure (bar) of a <code>Condenser2</code> and a <code>Deaerator</code> with <code>use_VaporMass=true</code>.</p>
<p>Status: validated (reference: mass and energy balance of saturated liquid, and of saturated liquid and vapor in the volume of the vessel, from the volumes at the start, solved
outside Modelica with IAPWS-IF97; pressures met within 0.2 %, masses within 0.01 %).</p>
</html>"));
end Vessels_FreeStart;
