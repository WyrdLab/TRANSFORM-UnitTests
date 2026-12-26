within TRANSFORMTest.Fluid.Volumes;
model Condensers_BoilingPoint "Condensers whose tubes pass slowly through the boiling point of the coolant, and one with wet coolant"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  package Steel = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_7990_cp_500;
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.Condenser2 passing(
    redeclare package Medium = Medium,
    redeclare package MaterialWall = Steel,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.withInternals.Cylinder_wInternalPipe (
        orientation="Horizontal",
        length=5,
        r_inner=1.5,
        nTubes=1000,
        r_tube_inner=0.008,
        th_tube=0.002,
        th_wall=0.001),
    p_start=0.95e5,
    level_start=0.3,
    T_start_wall=371.3,
    p_start_coolant=1.05e5,
    T_start_coolant=360,
    alphaInt_WExt=2000) "The tubes pass the boiling point at 129 s" annotation (Placement(transformation(extent={{-10,40},{10,60}})));
  TRANSFORM.Fluid.Volumes.Condenserold passingOld(
    redeclare package Medium = Modelica.Media.Water.WaterIF97_ph,
    redeclare package CoolMedium = Medium,
    redeclare package MaterialWall = Steel,
    p_start=1.02e5,
    level_start=0.25,
    Twall_start=373.3,
    diameter=1.6,
    length=4,
    V_hotwell=0.8,
    A_hotwell=1.6,
    N_tubes=900,
    d_inner=0.014,
    d_outer=0.018,
    alpha=1200) "The tubes pass the boiling point at about 100 s" annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.Volumes.Condenser2 wet(
    redeclare package Medium = Medium,
    redeclare package MaterialWall = Steel,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.withInternals.Cylinder_wInternalPipe (
        orientation="Horizontal",
        length=5,
        r_inner=1.2,
        nTubes=1000,
        r_tube_inner=0.01,
        th_tube=0.0015,
        th_wall=0.001),
    p_start=1.5e5,
    level_start=0.4,
    T_start_wall=380,
    p_start_coolant=1.05e5,
    T_start_coolant=373,
    alphaInt_WExt=1500) "The coolant flows in wet" annotation (Placement(transformation(extent={{-10,-60},{10,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h steam[3](
    redeclare each package Medium = Medium,
    m_flow={0.1,0.03,0.2},
    h={2.6e6,2.5e6,2.55e6},
    each nPorts=1) annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h drain[3](
    redeclare each package Medium = Medium,
    m_flow=-steam.m_flow,
    each h=4e5,
    each nPorts=1) annotation (Placement(transformation(extent={{-60,-80},{-40,-60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h coolant[3](
    redeclare each package Medium = Medium,
    m_flow={0.05,0.03,2},
    h={Medium.specificEnthalpy_pT(1.05e5, 360),Medium.specificEnthalpy_pT(1.05e5, 350),6e5},
    each nPorts=1) annotation (Placement(transformation(extent={{80,40},{60,60}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph outlet[3](
    redeclare each package Medium = Medium,
    each use_p_in=true,
    each h=4e5,
    each nPorts=1) annotation (Placement(transformation(extent={{80,-60},{60,-40}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={passing.medium.p/1e5,passing.Q_cool/1e4,passingOld.medium.p/1e5,passingOld.Q_cool/1e4,wet.medium.p/1e5,
        wet.Q_cool/1e5}) annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  outlet.p_in = {1.05e5,1.05e5,1.05e5 + 5e3*sin(time/7)};
  connect(steam[1].ports[1], passing.portSteamFeed) annotation (Line(points={{-40,50},{-30,50},{-30,57},{-7,57}}, color={0,127,255}));
  connect(steam[2].ports[1], passingOld.feed) annotation (Line(points={{-40,50},{-30,50},{-30,7},{-7,7}}, color={0,127,255}));
  connect(steam[3].ports[1], wet.portSteamFeed) annotation (Line(points={{-40,50},{-30,50},{-30,-43},{-7,-43}}, color={0,127,255}));
  connect(drain[1].ports[1], passing.portFluidDrain) annotation (Line(points={{-40,-70},{-20,-70},{-20,30},{0,30},{0,40}}, color={0,127,255}));
  connect(drain[2].ports[1], passingOld.drain) annotation (Line(points={{-40,-70},{-20,-70},{-20,-20},{0,-20},{0,-8}}, color={0,127,255}));
  connect(drain[3].ports[1], wet.portFluidDrain) annotation (Line(points={{-40,-70},{0,-70},{0,-60}}, color={0,127,255}));
  connect(coolant[1].ports[1], passing.portCoolant_a) annotation (Line(points={{60,50},{40,50},{40,54},{11,54}}, color={0,127,255}));
  connect(coolant[2].ports[1], passingOld.feed_cool) annotation (Line(points={{60,50},{40,50},{40,4},{11,4}}, color={0,127,255}));
  connect(coolant[3].ports[1], wet.portCoolant_a) annotation (Line(points={{60,50},{40,50},{40,-46},{11,-46}}, color={0,127,255}));
  connect(passing.portCoolant_b, outlet[1].ports[1]) annotation (Line(points={{11,48},{30,48},{30,-50},{60,-50}}, color={0,127,255}));
  connect(passingOld.drain_cool, outlet[2].ports[1]) annotation (Line(points={{11,-2},{30,-2},{30,-50},{60,-50}}, color={0,127,255}));
  connect(wet.portCoolant_b, outlet[3].ports[1]) annotation (Line(points={{11,-52},{30,-52},{30,-50},{60,-50}}, color={0,127,255}));
  annotation (experiment(StopTime=200, Interval=1, Tolerance=1e-07, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the coolant side of <code>TRANSFORM.Fluid.Volumes.Condenser2</code> and <code>Condenserold</code> at the boiling point of the coolant. In the first two condensers a little more heat flows in than the coolant takes up, so
that the tubes pass slowly through the 374 K at which the coolant of 1.05 bar boils: the heat flow rate has to rise from there on without a step. In the third the coolant flows in wet and its pressure goes up and down.</p>
<p>x[1], x[2]: pressure (bar) and heat flow rate to the coolant (1e4 W) of a <code>Condenser2</code>. x[3], x[4]: the same for a <code>Condenserold</code>. x[5], x[6]: the same for the <code>Condenser2</code> with wet coolant,
heat flow rate in 1e5 W.</p>
<p>Status: validated (reference: energy balances of the shell and the tube wall, coolant that heats up along the tube and then boils at a constant temperature, with one heat transfer coefficient from the VDI Heat Atlas, laminar, solved
outside Modelica with IAPWS-IF97).</p>
</html>"));
end Condensers_BoilingPoint;
