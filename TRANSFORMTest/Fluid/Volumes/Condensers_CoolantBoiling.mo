within TRANSFORMTest.Fluid.Volumes;
model Condensers_CoolantBoiling "Condensers whose tubes are hotter than the boiling point of the coolant"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  package Steel = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_7990_cp_500;
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.Condenser2 liquid(
    redeclare package Medium = Medium,
    redeclare package MaterialWall = Steel,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.withInternals.Cylinder_wInternalPipe (
        orientation="Horizontal",
        length=5,
        length_tube=1,
        r_inner=1.5,
        nTubes=1800,
        r_tube_inner=0.008,
        th_tube=0.002,
        th_wall=0.001),
    p_start=2.4e5,
    level_start=0.5,
    T_start_wall=394,
    p_start_coolant=1.05e5,
    T_start_coolant=360,
    alphaInt_WExt=2500) "The coolant leaves as liquid" annotation (Placement(transformation(extent={{-10,40},{10,60}})));
  TRANSFORM.Fluid.Volumes.Condenserold stopping(
    redeclare package Medium = Modelica.Media.Water.WaterIF97_ph,
    redeclare package CoolMedium = Medium,
    redeclare package MaterialWall = Steel,
    p_start=2e5,
    level_start=0.25,
    Twall_start=386,
    diameter=1.6,
    length=4,
    V_hotwell=0.8,
    A_hotwell=1.6,
    N_tubes=900,
    d_inner=0.014,
    d_outer=0.018,
    alpha=1200) "The coolant leaves wet and stops" annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.Volumes.Condenser2 boiling(
    redeclare package Medium = Medium,
    redeclare package MaterialWall = Steel,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.withInternals.Cylinder_wInternalPipe (
        orientation="Horizontal",
        length=5,
        length_tube=5,
        r_inner=1.2,
        nTubes=1000,
        r_tube_inner=0.01,
        th_tube=0.0015,
        th_wall=0.001),
    p_start=1.2e5,
    level_start=0.4,
    T_start_wall=365,
    p_start_coolant=1.05e5,
    T_start_coolant=345,
    alphaInt_WExt=1500) "Starts to boil during the run" annotation (Placement(transformation(extent={{-10,-60},{10,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h steam[3](
    redeclare each package Medium = Medium,
    m_flow={0.35,0.3,0.6},
    h={2.6e6,2.5e6,2.55e6},
    each nPorts=1) annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h drain[3](
    redeclare each package Medium = Medium,
    m_flow=-steam.m_flow,
    each h=4e5,
    each nPorts=1) annotation (Placement(transformation(extent={{-60,-80},{-40,-60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T coolant[3](
    redeclare each package Medium = Medium,
    each use_m_flow_in=true,
    T={355,350,340},
    each nPorts=1) annotation (Placement(transformation(extent={{80,40},{60,60}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet[3](
    redeclare each package Medium = Medium,
    each p=1.05e5,
    each T=350,
    each nPorts=1) annotation (Placement(transformation(extent={{80,-60},{60,-40}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={liquid.medium.p/1e5,liquid.Tcool_out,stopping.medium.p/1e5,stopping.Q_cool/1e5,boiling.medium.p/1e5,
        boiling.Q_cool/1e5}) annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  coolant.m_flow_in = {12,1.5*max(0, 1 - time/120),3};
  connect(steam[1].ports[1], liquid.portSteamFeed) annotation (Line(points={{-40,50},{-30,50},{-30,57},{-7,57}}, color={0,127,255}));
  connect(steam[2].ports[1], stopping.feed) annotation (Line(points={{-40,50},{-30,50},{-30,7},{-7,7}}, color={0,127,255}));
  connect(steam[3].ports[1], boiling.portSteamFeed) annotation (Line(points={{-40,50},{-30,50},{-30,-43},{-7,-43}}, color={0,127,255}));
  connect(drain[1].ports[1], liquid.portFluidDrain) annotation (Line(points={{-40,-70},{-20,-70},{-20,30},{0,30},{0,40}}, color={0,127,255}));
  connect(drain[2].ports[1], stopping.drain) annotation (Line(points={{-40,-70},{-20,-70},{-20,-20},{0,-20},{0,-8}}, color={0,127,255}));
  connect(drain[3].ports[1], boiling.portFluidDrain) annotation (Line(points={{-40,-70},{0,-70},{0,-60}}, color={0,127,255}));
  connect(coolant[1].ports[1], liquid.portCoolant_a) annotation (Line(points={{60,50},{40,50},{40,54},{11,54}}, color={0,127,255}));
  connect(coolant[2].ports[1], stopping.feed_cool) annotation (Line(points={{60,50},{40,50},{40,4},{11,4}}, color={0,127,255}));
  connect(coolant[3].ports[1], boiling.portCoolant_a) annotation (Line(points={{60,50},{40,50},{40,-46},{11,-46}}, color={0,127,255}));
  connect(liquid.portCoolant_b, outlet[1].ports[1]) annotation (Line(points={{11,48},{30,48},{30,-50},{60,-50}}, color={0,127,255}));
  connect(stopping.drain_cool, outlet[2].ports[1]) annotation (Line(points={{11,-2},{30,-2},{30,-50},{60,-50}}, color={0,127,255}));
  connect(boiling.portCoolant_b, outlet[3].ports[1]) annotation (Line(points={{11,-52},{30,-52},{30,-50},{60,-50}}, color={0,127,255}));
  annotation (experiment(StopTime=200, Interval=1, Tolerance=1e-07, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the coolant side of <code>TRANSFORM.Fluid.Volumes.Condenser2</code> and <code>Condenserold</code> with coolant of 1.05 bar, which boils at 374 K, in tubes that are hotter. Steam flows into three condensers and as much
water leaves. In the first, short tubes heat the coolant from 355 to about 365 K. In the second the coolant leaves wet, stops at 120 s and boils dry on the way. In the third the shell gets hotter until the coolant boils.</p>
<p>x[1], x[2]: pressure (bar) of the first condenser and outlet temperature of its coolant. x[3], x[4]: pressure (bar) and heat flow rate to the coolant (1e5 W) of the second. x[5], x[6]: the same for the third.</p>
<p>Status: validated (reference: energy balances of the shell and the tube wall, coolant that heats up along the tube and then boils at a constant temperature, with one heat transfer coefficient from the VDI Heat Atlas, laminar, solved
outside Modelica with IAPWS-IF97).</p>
</html>"));
end Condensers_CoolantBoiling;
