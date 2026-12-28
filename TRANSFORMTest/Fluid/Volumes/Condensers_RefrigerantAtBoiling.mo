within TRANSFORMTest.Fluid.Volumes;
model Condensers_RefrigerantAtBoiling "Condensers cooled by a refrigerant that flows in close to its boiling point"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  package Coolant = Modelica.Media.R134a.R134a_ph;
  package Steel = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_7990_cp_500;
  parameter SI.Pressure p_cool[2]={7e5,15e5};
  parameter SI.SpecificEnthalpy h_l[2]=Coolant.bubbleEnthalpy(Coolant.setSat_p(p_cool)) "Coolant at its boiling point";
  SI.SpecificEnthalpy h_in[2]={h_l[1] - 4500 + 9000*time,h_l[2] - 85800} "Coolant: from 3 K below the boiling point to a quality of 0.026; about 60 K below it";
  SI.Pressure p_in[2]={p_cool[1],p_cool[2]*(0.93 + 0.14*time)} "Coolant: constant; its boiling point passes the temperature of the wall";
  parameter SI.Temperature T_wall[2]={312,Coolant.saturationTemperature(p_cool[2])} "Tube walls at the start";
  parameter SI.Pressure p_shell[2]={7e3,Medium.saturationPressure(T_wall[2] + 1)} "Shells at the start";
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.Condenser2 condenser2[2](
    redeclare each package Medium = Medium,
    redeclare each package Medium_coolant = Coolant,
    redeclare each package MaterialWall = Steel,
    redeclare each model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.withInternals.Cylinder_wInternalPipe (
        orientation="Horizontal",
        length=5,
        r_inner=1.5,
        nTubes=1000,
        r_tube_inner=0.008,
        th_tube=0.002,
        th_wall=0.001),
    p_start=p_shell,
    each level_start=0.3,
    T_start_wall=T_wall,
    p_start_coolant={p_cool[1],0.93*p_cool[2]},
    each T_start_coolant=290,
    each alphaInt_WExt=2000) annotation (Placement(transformation(extent={{-10,40},{10,60}})));
  TRANSFORM.Fluid.Volumes.Condenserold condenserold[2](
    redeclare each package Medium = Modelica.Media.Water.WaterIF97_ph,
    redeclare each package CoolMedium = Coolant,
    redeclare each package MaterialWall = Steel,
    p_start=p_shell,
    each level_start=0.25,
    Twall_start=T_wall,
    each diameter=1.6,
    each length=4,
    each V_hotwell=0.8,
    each A_hotwell=1.6,
    each N_tubes=900,
    each d_inner=0.014,
    each d_outer=0.018,
    each alpha=1200) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h steam[4](
    redeclare each package Medium = Medium,
    m_flow={0.07,0.065,0.07,0.065},
    h={2.4e6,2.5e6,2.4e6,2.5e6},
    each nPorts=1) annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h drain[4](
    redeclare each package Medium = Medium,
    m_flow=-steam.m_flow,
    each h=2e5,
    each nPorts=1) annotation (Placement(transformation(extent={{-60,-80},{-40,-60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h coolant[4](
    redeclare each package Medium = Coolant,
    m_flow={1,4,1,4},
    each use_h_in=true,
    each nPorts=1) annotation (Placement(transformation(extent={{80,40},{60,60}})));
  Modelica.Blocks.Sources.RealExpression h_coolant[4](y={h_in[1],h_in[1],h_in[2],h_in[2]}) annotation (Placement(transformation(extent={{80,70},{60,90}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph outlet[4](
    redeclare each package Medium = Coolant,
    each use_p_in=true,
    each h=2.4e5,
    each nPorts=1) annotation (Placement(transformation(extent={{80,-60},{60,-40}})));
  Modelica.Blocks.Sources.RealExpression p_coolant[4](y={p_in[1],p_in[1],p_in[2],p_in[2]}) annotation (Placement(transformation(extent={{100,-90},{80,-70}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={condenser2[1].Q_cool/1e5,condenserold[1].Q_cool/1e5,condenser2[2].Q_cool/1e5,condenserold[2].Q_cool/1e5})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(h_coolant.y, coolant.h_in) annotation (Line(points={{59,80},{50,80},{50,66},{90,66},{90,54},{80,54}}, color={0,0,127}));
  connect(p_coolant.y, outlet.p_in) annotation (Line(points={{79,-80},{76,-80},{76,-60},{90,-60},{90,-42},{82,-42}}, color={0,0,127}));
  connect(steam[1].ports[1], condenser2[1].portSteamFeed) annotation (Line(points={{-40,50},{-30,50},{-30,57},{-7,57}}, color={0,127,255}));
  connect(steam[2].ports[1], condenserold[1].feed) annotation (Line(points={{-40,50},{-30,50},{-30,7},{-7,7}}, color={0,127,255}));
  connect(drain[1].ports[1], condenser2[1].portFluidDrain) annotation (Line(points={{-40,-70},{-20,-70},{-20,30},{0,30},{0,40}}, color={0,127,255}));
  connect(drain[2].ports[1], condenserold[1].drain) annotation (Line(points={{-40,-70},{-20,-70},{-20,-20},{0,-20},{0,-8}}, color={0,127,255}));
  connect(coolant[1].ports[1], condenser2[1].portCoolant_a) annotation (Line(points={{60,50},{40,50},{40,54},{11,54}}, color={0,127,255}));
  connect(coolant[2].ports[1], condenserold[1].feed_cool) annotation (Line(points={{60,50},{40,50},{40,4},{11,4}}, color={0,127,255}));
  connect(condenser2[1].portCoolant_b, outlet[1].ports[1]) annotation (Line(points={{11,48},{30,48},{30,-50},{60,-50}}, color={0,127,255}));
  connect(condenserold[1].drain_cool, outlet[2].ports[1]) annotation (Line(points={{11,-2},{30,-2},{30,-50},{60,-50}}, color={0,127,255}));
  connect(steam[3].ports[1], condenser2[2].portSteamFeed) annotation (Line(points={{-40,50},{-30,50},{-30,57},{-7,57}}, color={0,127,255}));
  connect(steam[4].ports[1], condenserold[2].feed) annotation (Line(points={{-40,50},{-30,50},{-30,7},{-7,7}}, color={0,127,255}));
  connect(drain[3].ports[1], condenser2[2].portFluidDrain) annotation (Line(points={{-40,-70},{-20,-70},{-20,30},{0,30},{0,40}}, color={0,127,255}));
  connect(drain[4].ports[1], condenserold[2].drain) annotation (Line(points={{-40,-70},{-20,-70},{-20,-20},{0,-20},{0,-8}}, color={0,127,255}));
  connect(coolant[3].ports[1], condenser2[2].portCoolant_a) annotation (Line(points={{60,50},{40,50},{40,54},{11,54}}, color={0,127,255}));
  connect(coolant[4].ports[1], condenserold[2].feed_cool) annotation (Line(points={{60,50},{40,50},{40,4},{11,4}}, color={0,127,255}));
  connect(condenser2[2].portCoolant_b, outlet[3].ports[1]) annotation (Line(points={{11,48},{30,48},{30,-50},{60,-50}}, color={0,127,255}));
  connect(condenserold[2].drain_cool, outlet[4].ports[1]) annotation (Line(points={{11,-2},{30,-2},{30,-50},{60,-50}}, color={0,127,255}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-07, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>TRANSFORM.Fluid.Volumes.Condenser2</code> and <code>Condenserold</code> with R134a of 7 bar as the coolant that flows in at 3 K below the boiling point, comes closer and is wet from 0.5 s on, and with R134a of about 15 bar that flows in 60 K below the boiling point, which passes the temperature of the wall. The medium gives
no state for a pressure and a temperature within 1 K of the boiling point.</p>
<p>x[1]: heat flow rate to the coolant of the <code>Condenser2</code> in 1e5 W. x[2]: the same of the <code>Condenserold</code>. x[3], x[4]: the same two at 15 bar.</p>
<p>Status: validated (reference: coolant that heats up along the tube and then boils at a constant temperature beside a wall of constant temperature, laminar heat transfer coefficient of the VDI Heat Atlas, calculated outside Modelica with
the R134a properties of CoolProp).</p>
</html>"));
end Condensers_RefrigerantAtBoiling;
