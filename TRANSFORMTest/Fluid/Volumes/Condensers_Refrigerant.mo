within TRANSFORMTest.Fluid.Volumes;
model Condensers_Refrigerant "Condensers cooled by a refrigerant that boils in the tubes"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  package Coolant = Modelica.Media.R134a.R134a_ph;
  package Steel = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_7990_cp_500;
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.Condenser2 condenser2(
    redeclare package Medium = Medium,
    redeclare package Medium_coolant = Coolant,
    redeclare package MaterialWall = Steel,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.withInternals.Cylinder_wInternalPipe (
        orientation="Horizontal",
        length=5,
        r_inner=1.5,
        nTubes=1000,
        r_tube_inner=0.008,
        th_tube=0.002,
        th_wall=0.001),
    p_start=7e3,
    level_start=0.3,
    T_start_wall=309,
    p_start_coolant=7e5,
    T_start_coolant=290,
    alphaInt_WExt=2000) annotation (Placement(transformation(extent={{-10,40},{10,60}})));
  TRANSFORM.Fluid.Volumes.Condenserold condenserold(
    redeclare package Medium = Modelica.Media.Water.WaterIF97_ph,
    redeclare package CoolMedium = Coolant,
    redeclare package MaterialWall = Steel,
    p_start=3.2e3,
    level_start=0.25,
    Twall_start=297,
    diameter=1.6,
    length=4,
    V_hotwell=0.8,
    A_hotwell=1.6,
    N_tubes=900,
    d_inner=0.014,
    d_outer=0.018,
    alpha=1200) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h steam[2](
    redeclare each package Medium = Medium,
    m_flow={0.07,0.065},
    h={2.4e6,2.5e6},
    each nPorts=1) annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h drain[2](
    redeclare each package Medium = Medium,
    m_flow=-steam.m_flow,
    each h=2e5,
    each nPorts=1) annotation (Placement(transformation(extent={{-60,-80},{-40,-60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T coolant[2](
    redeclare each package Medium = Coolant,
    m_flow={1,4},
    T={290,288},
    each nPorts=1) annotation (Placement(transformation(extent={{80,40},{60,60}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph outlet[2](
    redeclare each package Medium = Coolant,
    each p=7e5,
    each h=2.3e5,
    each nPorts=1) annotation (Placement(transformation(extent={{80,-60},{60,-40}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={condenser2.medium.p/1e4,condenser2.Q_cool/1e5,condenserold.medium.p/1e4,condenserold.Q_cool/1e5})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(steam[1].ports[1], condenser2.portSteamFeed) annotation (Line(points={{-40,50},{-30,50},{-30,57},{-7,57}}, color={0,127,255}));
  connect(steam[2].ports[1], condenserold.feed) annotation (Line(points={{-40,50},{-30,50},{-30,7},{-7,7}}, color={0,127,255}));
  connect(drain[1].ports[1], condenser2.portFluidDrain) annotation (Line(points={{-40,-70},{-20,-70},{-20,30},{0,30},{0,40}}, color={0,127,255}));
  connect(drain[2].ports[1], condenserold.drain) annotation (Line(points={{-40,-70},{-20,-70},{-20,-20},{0,-20},{0,-8}}, color={0,127,255}));
  connect(coolant[1].ports[1], condenser2.portCoolant_a) annotation (Line(points={{60,50},{40,50},{40,54},{11,54}}, color={0,127,255}));
  connect(coolant[2].ports[1], condenserold.feed_cool) annotation (Line(points={{60,50},{40,50},{40,4},{11,4}}, color={0,127,255}));
  connect(condenser2.portCoolant_b, outlet[1].ports[1]) annotation (Line(points={{11,48},{30,48},{30,-50},{60,-50}}, color={0,127,255}));
  connect(condenserold.drain_cool, outlet[2].ports[1]) annotation (Line(points={{11,-2},{30,-2},{30,-50},{60,-50}}, color={0,127,255}));
  annotation (experiment(StopTime=100, Interval=1, Tolerance=1e-07, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>TRANSFORM.Fluid.Volumes.Condenser2</code> and <code>Condenserold</code> with R134a of 7 bar as the coolant. It flows in as liquid, boils at 300 K in the tubes and leaves wet. The medium gives no state for a
pressure and a temperature within 1 K of the boiling point, so the condensers may not ask for one.</p>
<p>x[1], x[2]: pressure (0.1 bar) and heat flow rate to the coolant (1e5 W) of the <code>Condenser2</code>. x[3], x[4]: the same for the <code>Condenserold</code>.</p>
<p>Status: validated (reference: energy balances of the shell and the tube wall, coolant that heats up along the tube and then boils at a constant temperature, with one heat transfer coefficient from the VDI Heat Atlas, laminar, solved
outside Modelica with IAPWS-IF97 and the R134a properties of CoolProp).</p>
</html>"));
end Condensers_Refrigerant;
