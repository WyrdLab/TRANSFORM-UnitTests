within TRANSFORMTest.Fluid.Volumes;
model Condenserold_LevelAndHeat "Lying and standing condenser of the class Condenserold: pressure, level and heat to the coolant"
  extends TRANSFORM.Icons.Example;
  package Water = Modelica.Media.Water.WaterIF97_ph;
  package Coolant = Modelica.Media.Water.StandardWater;
  package Steel = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_7990_cp_500;
  parameter SI.Time t_end=1000 "Length of the run";
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.Condenserold lying(
    redeclare package Medium = Water,
    redeclare package CoolMedium = Coolant,
    redeclare package MaterialWall = Steel,
    p_start=2e4,
    level_start=0.25,
    Twall_start=300,
    diameter=1.6,
    length=4,
    V_hotwell=0.8,
    A_hotwell=1.6,
    N_tubes=900,
    d_inner=0.014,
    d_outer=0.018,
    alpha=800) "Lying shell with water above the hotwell" annotation (Placement(transformation(extent={{-50,-10},{-30,10}})));
  TRANSFORM.Fluid.Volumes.Condenserold standing(
    redeclare package Medium = Water,
    redeclare package CoolMedium = Coolant,
    redeclare package MaterialWall = Steel,
    p_start=1.2e4,
    level_start=-0.2,
    Twall_start=305,
    DrumOrientation=1,
    diameter=1.3,
    length=3,
    tubelength=3.5,
    V_hotwell=0.6,
    A_hotwell=1.2,
    N_tubes=600,
    alpha=1100) "Standing shell with a hotwell that fills" annotation (Placement(transformation(extent={{50,-10},{70,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h steam[2](
    redeclare package Medium = Water,
    each use_m_flow_in=true,
    h={2.4e6,2.5e6},
    each nPorts=1) annotation (Placement(transformation(extent={{-80,30},{-60,50}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h condensate[2](
    redeclare package Medium = Water,
    m_flow={-2.7,-0.5},
    each h=2e5,
    each nPorts=1) annotation (Placement(transformation(extent={{-80,-50},{-60,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T coolant[2](
    redeclare package Medium = Coolant,
    m_flow={110,60},
    each use_T_in=true,
    each nPorts=1) annotation (Placement(transformation(extent={{20,30},{0,50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet[2](
    redeclare package Medium = Coolant,
    each p=2e5,
    each T=310,
    each nPorts=1) annotation (Placement(transformation(extent={{20,-50},{0,-30}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=10, x={lying.medium.p/1e3,lying.level,lying.Q_cool/1e6,lying.Tcool_out - lying.Tcool_in,standing.medium.p/1e3,
        standing.level,standing.Q_cool/1e6,standing.Tcool_in - standing.Tcool_out,(standing.drain.p - standing.medium.p)/1e3,
        (lying.drain.p - lying.medium.p)/1e3})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  steam.m_flow_in = {2 + 0.6*time/t_end,1.2 - 0.3*time/t_end};
  coolant.T_in = {290 + 6*time/t_end,295 - 4*time/t_end};
  connect(steam[1].ports[1], lying.feed);
  connect(steam[2].ports[1], standing.feed);
  connect(condensate[1].ports[1], lying.drain);
  connect(condensate[2].ports[1], standing.drain);
  connect(coolant[1].ports[1], lying.feed_cool);
  connect(lying.drain_cool, outlet[1].ports[1]);
  connect(coolant[2].ports[1], standing.drain_cool);
  connect(standing.feed_cool, outlet[2].ports[1]);
  annotation (experiment(StopTime=1000, Interval=5, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>TRANSFORM.Fluid.Volumes.Condenserold</code>. Steam flows into two condensers whose drains take out a given flow, while the steam flow and the inlet temperature of the
coolant change. The lying shell has water above its hotwell and slowly loses some. In the standing shell the hotwell fills and the water rises into the shell; its coolant flows the other way, from
<code>drain_cool</code> to <code>feed_cool</code>.</p>
<p>x[1], x[2]: pressure in kPa and level of the lying condenser. x[3], x[4]: heat flow rate to its coolant in MW and the rise of the coolant temperature. x[5] to x[8]: the same for the standing
condenser. x[9]: static head at its drain in kPa. x[10]: the same for the lying condenser.</p>
<p>Status: validated (reference: mass and energy balance of the shell, the tube wall and the coolant with IAPWS properties and the heat transfer coefficient of the VDI Heat Atlas, solved outside
Modelica).</p>
</html>"));
end Condenserold_LevelAndHeat;
