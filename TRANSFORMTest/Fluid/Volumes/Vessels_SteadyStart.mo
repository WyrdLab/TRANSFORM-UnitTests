within TRANSFORMTest.Fluid.Volumes;
model Vessels_SteadyStart "Condensers and deaerator that start in the steady state, without the mass of the vapor"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  package Steel = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_7990_cp_500;
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.Condenser condenser(
    redeclare package Medium = Medium,
    redeclare package MaterialWall = Steel,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.withInternals.Cylinder_wInternalPipe (
        orientation="Horizontal",
        length=5,
        r_inner=1.5,
        nTubes=1800,
        r_tube_inner=0.008,
        th_tube=0.002,
        th_wall=0.001),
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    energyDynamicsWall=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    p_start=10000,
    level_start=0.3,
    T_start_wall=305,
    alphaInt_WExt=1000) annotation (Placement(transformation(extent={{-10,40},{10,60}})));
  TRANSFORM.Fluid.Volumes.Condenser2 condenser2(
    redeclare package Medium = Medium,
    redeclare package MaterialWall = Steel,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.withInternals.Cylinder_wInternalPipe (
        orientation="Horizontal",
        length=5,
        r_inner=1.5,
        nTubes=1800,
        r_tube_inner=0.008,
        th_tube=0.002,
        th_wall=0.001),
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    energyDynamicsWall=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    p_start=12000,
    level_start=0.45,
    T_start_wall=305,
    alphaInt_WExt=1500) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.Volumes.Deaerator deaerator(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.Cylinder (length=10, r_inner=1, th_wall=0.01),
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    p_start=3e5,
    level_start=0.2,
    d_wall=8000,
    cp_wall=500) annotation (Placement(transformation(extent={{-10,-60},{10,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h steam[2](
    redeclare each package Medium = Medium,
    m_flow={0.6,0.8},
    h={2.4e6,2.5e6},
    each nPorts=1) annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h drain[3](
    redeclare each package Medium = Medium,
    m_flow={-0.35,-1.1,-3},
    each h=2e5,
    each nPorts=1) annotation (Placement(transformation(extent={{-60,-80},{-40,-60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h feedwater(
    redeclare package Medium = Medium,
    m_flow=10,
    h=4e5,
    nPorts=1) annotation (Placement(transformation(extent={{-60,0},{-40,20}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h heating(
    redeclare package Medium = Medium,
    m_flow=1,
    h=2.8e6,
    nPorts=1) annotation (Placement(transformation(extent={{80,-90},{60,-70}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T coolant[2](
    redeclare each package Medium = Medium,
    m_flow={12,14},
    T={290,295},
    each nPorts=1) annotation (Placement(transformation(extent={{80,40},{60,60}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet[2](
    redeclare each package Medium = Medium,
    each p=2e5,
    each T=300,
    each nPorts=1) annotation (Placement(transformation(extent={{80,-50},{60,-30}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={condenser.medium.p/1e4,condenser.level,condenser2.medium.p/1e4,condenser2.level,deaerator.medium.p/1e5,
        deaerator.level}) annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(steam[1].ports[1], condenser.portSteamFeed) annotation (Line(points={{-40,50},{-30,50},{-30,57},{-7,57}}, color={0,127,255}));
  connect(steam[2].ports[1], condenser2.portSteamFeed) annotation (Line(points={{-40,50},{-30,50},{-30,7},{-7,7}}, color={0,127,255}));
  connect(feedwater.ports[1], deaerator.feed) annotation (Line(points={{-40,10},{-34,10},{-34,-43},{-7,-43}}, color={0,127,255}));
  connect(heating.ports[1], deaerator.steam) annotation (Line(points={{60,-80},{20,-80},{20,-43},{7,-43}}, color={0,127,255}));
  connect(drain[1].ports[1], condenser.portFluidDrain) annotation (Line(points={{-40,-70},{-20,-70},{-20,30},{0,30},{0,40}}, color={0,127,255}));
  connect(drain[2].ports[1], condenser2.portFluidDrain) annotation (Line(points={{-40,-70},{-20,-70},{-20,-20},{0,-20},{0,-10}}, color={0,127,255}));
  connect(drain[3].ports[1], deaerator.drain) annotation (Line(points={{-40,-70},{0,-70},{0,-58}}, color={0,127,255}));
  connect(coolant[1].ports[1], condenser.portCoolant_a) annotation (Line(points={{60,50},{40,50},{40,54},{11,54}}, color={0,127,255}));
  connect(coolant[2].ports[1], condenser2.portCoolant_a) annotation (Line(points={{60,50},{40,50},{40,4},{11,4}}, color={0,127,255}));
  connect(condenser.portCoolant_b, outlet[1].ports[1]) annotation (Line(points={{11,48},{30,48},{30,-40},{60,-40}}, color={0,127,255}));
  connect(condenser2.portCoolant_b, outlet[2].ports[1]) annotation (Line(points={{11,-2},{30,-2},{30,-40},{60,-40}}, color={0,127,255}));
  annotation (experiment(StopTime=100, Interval=1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>SteadyStateInitial</code> of <code>TRANSFORM.Fluid.Volumes.Condenser</code>, <code>Condenser2</code> and <code>Deaerator</code>, in which only the liquid counts. The amount of water
changes: it grows in the first and the third vessel and falls in the second. The pressure of the start has to stay all the same. It is not that of <code>p_start</code>. The level starts at <code>level_start</code>.</p>
<p>x[1], x[2]: pressure (0.1 bar) and level of a <code>Condenser</code>. x[3], x[4]: the same for a <code>Condenser2</code>. x[5], x[6]: pressure (bar) and level of a <code>Deaerator</code>.</p>
<p>Status: validated (reference: steady energy balance of the shell, the tube wall and the coolant with the laminar heat transfer coefficient of the VDI Heat Atlas, solved outside Modelica with IAPWS-IF97).</p>
</html>"));
end Vessels_SteadyStart;
