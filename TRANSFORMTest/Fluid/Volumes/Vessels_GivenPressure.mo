within TRANSFORMTest.Fluid.Volumes;
model Vessels_GivenPressure "Deaerators and condensers joined directly to a boundary that holds the pressure"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  import Modelica.Fluid.Types.Dynamics;
  parameter SI.Pressure p=2e5 "Pressure of the deaerators";
  parameter SI.Pressure p_2=1.5e4 "Pressure of condenser2";
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.Deaerator standing(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.Cylinder (
        length=4, r_inner=0.9, th_wall=0.02),
    energyDynamics=Dynamics.FixedInitial,
    massDynamics=Dynamics.DynamicFreeInitial,
    p_start=p,
    level_start=0.7,
    d_wall=8000,
    cp_wall=500,
    alpha_internal=0,
    Twall_start=380) annotation (Placement(transformation(extent={{-60,0},{-40,20}})));
  TRANSFORM.Fluid.Volumes.Deaerator lying(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.Cylinder (
        orientation="Horizontal", length=5, r_inner=1.1, th_wall=0.02),
    energyDynamics=Dynamics.FixedInitial,
    massDynamics=Dynamics.DynamicFreeInitial,
    p_start=p,
    level_start=0.6,
    d_wall=8000,
    cp_wall=500,
    alpha_internal=0,
    Twall_start=380) annotation (Placement(transformation(extent={{-10,0},{10,20}})));
  TRANSFORM.Fluid.Volumes.Condenser condenser(
    redeclare package Medium = Medium,
    redeclare package Medium_coolant = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.withInternals.Cylinder_wInternalPipe (
        orientation="Horizontal", length=5, r_inner=1.5, nTubes=1800, r_tube_inner=0.008, th_tube=0.002, th_wall=0.001),
    energyDynamics=Dynamics.FixedInitial,
    massDynamics=Dynamics.DynamicFreeInitial,
    level_start=0.4,
    p_start=1.2e4,
    T_start_coolant=290,
    alphaInt_WExt=3000,
    R_b_coolant=1e3) annotation (Placement(transformation(extent={{50,0},{70,20}})));
  TRANSFORM.Fluid.Volumes.Condenser2 condenser2(
    redeclare package Medium = Medium,
    redeclare package Medium_coolant = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.withInternals.Cylinder_wInternalPipe (
        orientation="Horizontal", length=6, r_inner=1.3, nTubes=900, r_tube_inner=0.008, th_tube=0.002, th_wall=0.001),
    energyDynamics=Dynamics.FixedInitial,
    massDynamics=Dynamics.DynamicFreeInitial,
    level_start=0.5,
    p_start=p_2,
    T_start_coolant=290,
    alphaInt_WExt=1e-6) "Condenses only on the water that enters at its drain" annotation (Placement(transformation(extent={{50,-60},{70,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph steam[4](
    redeclare each package Medium = Medium,
    p={p,p,1.2e4,p_2},
    h={2.75e6,2.75e6,2.4e6,2.5e6},
    each nPorts=1) annotation (Placement(transformation(extent={{-100,40},{-80,60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h feed[3](
    redeclare each package Medium = Medium,
    m_flow={4,4,7},
    h={4e5,4e5,9e4},
    each nPorts=1) annotation (Placement(transformation(extent={{-100,0},{-80,20}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h closed[3](
    redeclare each package Medium = Medium,
    each m_flow=0,
    each h=5e5,
    each nPorts=1) annotation (Placement(transformation(extent={{-100,-60},{-80,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T coolant[2](
    redeclare each package Medium = Medium,
    m_flow={150,60},
    each T=290,
    each nPorts=1) annotation (Placement(transformation(extent={{100,20},{80,40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT coolant_out(
    redeclare package Medium = Medium,
    p=1e5,
    T=300,
    nPorts=2) annotation (Placement(transformation(extent={{100,-20},{80,0}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={standing.level,lying.level,standing.steam.m_flow,condenser.level,condenser.portSteamFeed.m_flow,
        condenser2.level})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(steam[1].ports[1], standing.steam) annotation (Line(points={{-80,50},{-43,50},{-43,17}}, color={0,127,255}));
  connect(steam[2].ports[1], lying.steam) annotation (Line(points={{-80,50},{7,50},{7,17}}, color={0,127,255}));
  connect(steam[3].ports[1], condenser.portSteamFeed) annotation (Line(points={{-80,50},{53,50},{53,17}}, color={0,127,255}));
  connect(feed[1].ports[1], standing.feed) annotation (Line(points={{-80,10},{-70,10},{-70,17},{-57,17}}, color={0,127,255}));
  connect(feed[2].ports[1], lying.feed) annotation (Line(points={{-80,10},{-70,10},{-70,30},{-7,30},{-7,17}}, color={0,127,255}));
  connect(closed[1].ports[1], standing.drain) annotation (Line(points={{-80,-50},{-50,-50},{-50,2}}, color={0,127,255}));
  connect(closed[2].ports[1], lying.drain) annotation (Line(points={{-80,-50},{0,-50},{0,2}}, color={0,127,255}));
  connect(closed[3].ports[1], condenser.portFluidDrain) annotation (Line(points={{-80,-50},{60,-50},{60,2}}, color={0,127,255}));
  connect(steam[4].ports[1], condenser2.portSteamFeed) annotation (Line(points={{-80,50},{30,50},{30,-30},{53,-30},{53,-43}}, color={0,127,255}));
  connect(feed[3].ports[1], condenser2.portFluidDrain) annotation (Line(points={{-80,10},{-70,10},{-70,-70},{60,-70},{60,-58}}, color={0,127,255}));
  connect(coolant[2].ports[1], condenser2.portCoolant_a) annotation (Line(points={{80,30},{76,30},{76,-46},{70,-46}}, color={0,127,255}));
  connect(coolant_out.ports[2], condenser2.portCoolant_b) annotation (Line(points={{80,-10},{78,-10},{78,-54},{70,-54}}, color={0,127,255}));
  connect(coolant[1].ports[1], condenser.portCoolant_a) annotation (Line(points={{80,30},{74,30},{74,14},{70,14}}, color={0,127,255}));
  connect(coolant_out.ports[1], condenser.portCoolant_b) annotation (Line(points={{80,-10},{74,-10},{74,6},{70,6}}, color={0,127,255}));
  annotation (experiment(StopTime=600, Interval=2, Tolerance=1e-07, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test of <code>TRANSFORM.Fluid.Volumes.Deaerator</code>, <code>Condenser</code> and <code>Condenser2</code> with the steam port joined directly to a boundary, so that the
pressure is given and only the amount of liquid can change.</p>
<p>x[1], x[2]: level of a standing and of a lying deaerator at 2 bar. Each takes in 4 kg/s of water of 400 kJ/kg; as much steam of 2750 kJ/kg flows in
as heats this water to saturation. x[3]: this steam flow. x[4], x[5]: level and steam flow of a condenser with a given steam pressure.
x[6]: level of a lying <code>Condenser2</code> at 0.15 bar without heat to its tubes: 7 kg/s of cold water enter through its drain, and steam condenses on them.</p>
<p>Status: validated for x[1] to x[3] and x[6] (reference: mass and energy balance of saturated liquid outside Modelica, IAPWS-IF97: 1.7468 m, 0.8580 m,
0.1861 kg/s and 0.8329 m at 600 s, the levels met within 0.01 %, the steam flow within 0.05 %), regression-locked for x[4] and x[5].</p>
</html>"));
end Vessels_GivenPressure;
