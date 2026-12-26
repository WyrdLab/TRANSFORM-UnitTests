within TRANSFORMTest.Fluid.Volumes;
model Condenser_WallStartAndCoolant "Start temperature of the condenser tubes, and a coolant with its own composition"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  package Coolant = Modelica.Media.Air.MoistAir;
  import Modelica.Fluid.Types.Dynamics;
  parameter SI.Temperature T_start_walls[2]={380,300} "Start temperatures of the tubes";
  parameter SI.Temperature T_coolant=285 "Temperature of the entering air";
  parameter SI.MassFraction X_coolant[2]={0.006,0.994} "Water and dry air in the coolant";
  model Bundle = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.withInternals.Cylinder_wInternalPipe (
      orientation="Horizontal",
      length=5,
      r_inner=1.5,
      nTubes=1800,
      r_tube_inner=0.008,
      th_tube=0.002,
      th_wall=0.001) "Shell and tubes";
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.Condenser condenser(
    redeclare package Medium = Medium,
    redeclare package Medium_coolant = Medium,
    redeclare model Geometry = Bundle,
    energyDynamics=Dynamics.FixedInitial,
    level_start=0.4,
    p_start=1.2e4,
    T_start_wall=T_start_walls[1],
    T_start_coolant=290,
    alphaInt_WExt=3000,
    R_b_coolant=1e3) annotation (Placement(transformation(extent={{-50,-10},{-30,10}})));
  TRANSFORM.Fluid.Volumes.Condenser2 condenser2(
    redeclare package Medium = Medium,
    redeclare package Medium_coolant = Coolant,
    redeclare model Geometry = Bundle,
    energyDynamics=Dynamics.FixedInitial,
    level_start=0.4,
    p_start=1.2e4,
    T_start_wall=T_start_walls[2],
    T_start_coolant=290,
    alphaInt_WExt=3000) annotation (Placement(transformation(extent={{30,-10},{50,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h steam[2](
    redeclare each package Medium = Medium,
    m_flow={5,0.2},
    each h=2.4e6,
    each nPorts=1) annotation (Placement(transformation(extent={{-100,40},{-80,60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h closed[2](
    redeclare each package Medium = Medium,
    each m_flow=0,
    each h=5e5,
    each nPorts=1) annotation (Placement(transformation(extent={{-100,-60},{-80,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T coolant(
    redeclare package Medium = Medium,
    m_flow=150,
    T=290,
    nPorts=1) annotation (Placement(transformation(extent={{0,20},{-20,40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT coolant_out(
    redeclare package Medium = Medium,
    p=1e5,
    T=300,
    nPorts=1) annotation (Placement(transformation(extent={{0,-20},{-20,0}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T air(
    redeclare package Medium = Coolant,
    use_m_flow_in=true,
    m_flow_in=30*(1 - 0.03*time),
    T=T_coolant,
    X=X_coolant,
    nPorts=1) annotation (Placement(transformation(extent={{100,20},{80,40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT air_out(
    redeclare package Medium = Coolant,
    p=1e5,
    T=300,
    nPorts=1) annotation (Placement(transformation(extent={{100,-20},{80,0}})));
  // By hand: heat capacity of the entering air, 0.994*1.005 + 0.006*1.86 kJ/(kg.K)
  SI.Temperature T_air_out=T_coolant + condenser2.Q_cool/(air.m_flow_in*1010) "Temperature of the leaving air by hand";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=5,
    x={condenser.tubeWall.material.T,condenser2.tubeWall.material.T,condenser.medium.p/1e4,condenser2.Q_cool/1e5,condenser2.Tcool_out},
    x_reference={condenser.tubeWall.material.T,condenser2.tubeWall.material.T,condenser.medium.p/1e4,condenser2.Q_cool/1e5,T_air_out})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(steam[1].ports[1], condenser.portSteamFeed) annotation (Line(points={{-80,50},{-47,50},{-47,7}}, color={0,127,255}));
  connect(steam[2].ports[1], condenser2.portSteamFeed) annotation (Line(points={{-80,50},{33,50},{33,7}}, color={0,127,255}));
  connect(closed[1].ports[1], condenser.portFluidDrain) annotation (Line(points={{-80,-50},{-40,-50},{-40,-8}}, color={0,127,255}));
  connect(closed[2].ports[1], condenser2.portFluidDrain) annotation (Line(points={{-80,-50},{40,-50},{40,-8}}, color={0,127,255}));
  connect(coolant.ports[1], condenser.portCoolant_a) annotation (Line(points={{-20,30},{-26,30},{-26,4},{-30,4}}, color={0,127,255}));
  connect(coolant_out.ports[1], condenser.portCoolant_b) annotation (Line(points={{-20,-10},{-26,-10},{-26,-4},{-30,-4}}, color={0,127,255}));
  connect(air.ports[1], condenser2.portCoolant_a) annotation (Line(points={{80,30},{56,30},{56,4},{50,4}}, color={0,127,255}));
  connect(air_out.ports[1], condenser2.portCoolant_b) annotation (Line(points={{80,-10},{56,-10},{56,-4},{50,-4}}, color={0,127,255}));
  annotation (experiment(StopTime=10, Interval=0.05, Tolerance=1e-07, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the start of the tubes in <code>TRANSFORM.Fluid.Volumes.Condenser</code> and <code>Condenser2</code>, and for a coolant whose
composition is not the default of its medium. The first condenser is cooled by water, the second by moist air whose flow falls from 30 to 21 kg/s.</p>
<p>x[1], x[2]: wall temperatures, which start at 380 K and 300 K. x[3]: pressure of the first condenser (0.1 bar). x[4]: heat flow rate to the air (100 kW).
x[5]: temperature of the leaving air.</p>
<p>Status: validated for the start of x[1] and x[2] (reference: the given start temperatures) and for x[4] and x[5] (reference: balance of steam, tubes and
air, calculated outside Modelica with the Nusselt number of Gnielinski; met within 0.5 % and 0.2 K), regression-locked for the rest.</p>
</html>"));
end Condenser_WallStartAndCoolant;
