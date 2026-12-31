within TRANSFORMTest.Fluid.Volumes;
model Tank_PortHeights "Pressure at three heights, heat and a trace substance in a tank that fills"
  extends TRANSFORM.Icons.Example;
  // The level rises past the port at 1.5 m. Balances by hand: with a constant heat capacity, energy and trace substance are mixed.
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater (extraPropertiesNames={"dye"}, C_nominal={1e-3});
  import Modelica.Fluid.Types.Dynamics;
  TRANSFORM.Fluid.Volumes.Tank tank(
    redeclare package Medium = Medium,
    nPorts=4,
    heights={0,1.5,4,0.5},
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.Volume_withLevel.Cylinder (length=5, r_inner=0.5),
    p_surface=3e5,
    p_start=3e5,
    level_start=1,
    T_start=293.15,
    C_start={1e-3},
    use_HeatPort=true,
    use_outputs=true,
    massDynamics=Dynamics.FixedInitial) annotation (Placement(transformation(extent={{-20,0},{20,40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T upper(redeclare package Medium = Medium, m_flow=2, T=333.15, C={5e-3}, nPorts=1)
    "Enters above the level" annotation (Placement(transformation(extent={{-80,-40},{-60,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T outlet(redeclare package Medium = Medium, m_flow=-0.5, T=293.15, nPorts=1)
    "Leaves below the level" annotation (Placement(transformation(extent={{80,-40},{60,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T closed[2](redeclare each package Medium = Medium, each m_flow=0, each T=293.15, each nPorts=1)
    "No flow: only the pressure" annotation (Placement(transformation(extent={{-80,-80},{-60,-60}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow heater(Q_flow=5e4) annotation (Placement(transformation(extent={{-80,10},{-60,30}})));
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  inner TRANSFORM.Fluid.System system annotation (Placement(transformation(extent={{-70,80},{-50,100}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={tank.level_out,tank.T_out,tank.C[1],tank.ports[1].p,tank.ports[2].p,tank.ports[3].p})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(upper.ports[1], tank.ports[3]) annotation (Line(points={{-60,-30},{0,-30},{0,0}}, color={0,127,255}));
  connect(outlet.ports[1], tank.ports[4]) annotation (Line(points={{60,-30},{0,-30},{0,0}}, color={0,127,255}));
  for i in 1:2 loop
    connect(closed[i].ports[1], tank.ports[i]) annotation (Line(points={{-60,-70},{0,-70},{0,0}}, color={0,127,255}));
  end for;
  connect(heater.port, tank.heatPort) annotation (Line(points={{-60,20},{-16,20}}, color={191,0,0}));
  annotation (experiment(StopTime=1000, Interval=2, Tolerance=1e-08, __Dymola_Algorithm="Dassl"));
end Tank_PortHeights;
