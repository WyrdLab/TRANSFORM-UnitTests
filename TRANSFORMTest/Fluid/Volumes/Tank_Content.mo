within TRANSFORMTest.Fluid.Volumes;
model Tank_Content "Tanks of water under a rising pressure, of humid air, and with a trace substance from a source, the port and a flow"
  extends TRANSFORM.Icons.Example;
  // The pressure of the gas over the water rises from 1 to 101 bar while heat is generated in it. The trace substance is counted in kg, with a molar mass of 0.2 kg/mol.
  package Air = Modelica.Media.IdealGases.MixtureGases.AirSteam "Steam and air, two independent mass fractions";
  package Tracer = Modelica.Media.Water.ConstantPropertyLiquidWater (extraPropertiesNames={"tracer"}, C_nominal={1e-3});
  import Modelica.Fluid.Types.Dynamics;
  replaceable model Shape = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.Volume_withLevel.Cylinder (length=4, r_inner=0.5);
  TRANSFORM.Fluid.Volumes.Tank water(
    redeclare package Medium = Modelica.Media.Water.StandardWater,
    nPorts=1,
    heights={0},
    redeclare model Geometry = Shape,
    p_surface=1e5 + 1e4*time,
    Q_gen=2e5,
    level_start=1,
    T_start=300,
    massDynamics=Dynamics.FixedInitial) annotation (Placement(transformation(extent={{-80,10},{-40,50}})));
  TRANSFORM.Fluid.Volumes.Tank air(
    redeclare package Medium = Air,
    nPorts=1,
    heights={0},
    redeclare model Geometry = Shape,
    p_start=2e5,
    level_start=1,
    T_start=300,
    X_start={0.004,0.996},
    massDynamics=Dynamics.FixedInitial) annotation (Placement(transformation(extent={{-20,10},{20,50}})));
  TRANSFORM.Fluid.Volumes.Tank tracer(
    redeclare package Medium = Tracer,
    nPorts=1,
    heights={0},
    redeclare model Geometry = Shape,
    use_TraceMassPort=true,
    MMs={0.2},
    mC_gen={3e-4},
    level_start=1,
    C_start={1e-3},
    massDynamics=Dynamics.FixedInitial) annotation (Placement(transformation(extent={{40,10},{80,50}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T waterFlow(redeclare package Medium = Modelica.Media.Water.StandardWater, m_flow=1, T=330, nPorts=1)
    annotation (Placement(transformation(extent={{-90,-30},{-70,-10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T airFlow(redeclare package Medium = Air, m_flow=1e-3, T=300, X={0.012,0.988}, nPorts=1)
    annotation (Placement(transformation(extent={{-30,-30},{-10,-10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T tracerFlow(redeclare package Medium = Tracer, m_flow=1, T=293.15, C={2e-3}, nPorts=1)
    annotation (Placement(transformation(extent={{30,-30},{50,-10}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Mass.MassFlow moles(n_flow={5e-3}) annotation (Placement(transformation(extent={{0,-60},{20,-40}})));
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  inner TRANSFORM.Fluid.System system annotation (Placement(transformation(extent={{-70,80},{-50,100}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={water.T,water.level,air.Xi[1],air.level,tracer.C[1],tracer.traceMassPort.C[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(waterFlow.ports[1], water.ports[1]) annotation (Line(points={{-70,-20},{-60,-20},{-60,10}}, color={0,127,255}));
  connect(airFlow.ports[1], air.ports[1]) annotation (Line(points={{-10,-20},{0,-20},{0,10}}, color={0,127,255}));
  connect(tracerFlow.ports[1], tracer.ports[1]) annotation (Line(points={{50,-20},{60,-20},{60,10}}, color={0,127,255}));
  connect(moles.port, tracer.traceMassPort) annotation (Line(points={{20,-50},{26,-50},{26,22},{44,22}}, color={0,140,72}));
  annotation (experiment(StopTime=1000, Interval=2, Tolerance=1e-08, __Dymola_Algorithm="Dassl"));
end Tank_Content;
