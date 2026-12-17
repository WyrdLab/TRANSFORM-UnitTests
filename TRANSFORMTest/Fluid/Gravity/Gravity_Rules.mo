within TRANSFORMTest.Fluid.Gravity;
model Gravity_Rules
  "Which gravity a component takes when systemTF is not the only place that sets one"
  extends TRANSFORM.Icons.Example;
  // The model has the gravity of the moon. A value set on a component wins; a systemTF inside a
  // subsystem hides the one at the top; the old name g still sets g_n_start; a drum or deaerator that
  // sets only its own g_n_start keeps that gravity during the run, also when systemTF.g_n differs from it.
  package Medium = TRANSFORM.Media.Fluids.DOWTHERM.LinearDOWTHERM_A_95C;
  package Water = Modelica.Media.Water.StandardWater;
  parameter SI.Acceleration g_moon=1.62;
  parameter SI.Acceleration g_mars=3.71;
  parameter SI.Length h=2 "Height of every column";
  parameter SI.Pressure p=1e5;
  parameter SI.Temperature T=368.15;
  inner TRANSFORM.Fluid.SystemTF systemTF(g_n_start=g_moon)
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  model Column "Liquid column without its own systemTF"
    replaceable package Medium = Modelica.Media.Interfaces.PartialMedium;
    parameter SI.Length h "Height";
    parameter SI.Pressure p "Pressure at the top";
    parameter SI.Temperature T;
    TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(redeclare package Medium = Medium, m_flow=0.1, T=T, nPorts=1) annotation (Placement(transformation(extent={{-70,-10},{-50,10}})));
    TRANSFORM.Fluid.FittingsAndResistances.ElevationChange elevation(redeclare package Medium = Medium, dheight=h) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
    TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(redeclare package Medium = Medium, p=p, T=T, nPorts=1)
      annotation (Placement(transformation(extent={{70,-10},{50,10}})));
    SI.PressureDifference dp=elevation.port_a.p - elevation.port_b.p;
  equation
    connect(source.ports[1], elevation.port_a) annotation (Line(points={{-50,0},{-7,0}}, color={0,127,255}));
    connect(elevation.port_b, sink.ports[1]) annotation (Line(points={{7,0},{50,0}}, color={0,127,255}));
  end Column;
  model ColumnWithSystem "Liquid column with its own systemTF"
    extends Column;
    inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  end ColumnWithSystem;
  model Vessels "Drum and deaerator that set only g_n_start, under a systemTF that sets only g_n"
    replaceable package Medium = Modelica.Media.Interfaces.PartialTwoPhaseMedium;
    parameter SI.Acceleration g "Gravity of the vessels at all times";
    inner TRANSFORM.Fluid.SystemTF systemTF(g_n=g*(1 + time/10)) annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
    TRANSFORM.Fluid.Volumes.BoilerDrum drum(
      redeclare package Medium = Medium,
      redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.Cylinder (length=4, r_inner=1, th_wall=0.01),
      energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
      p_vapor_start=70e5,
      Twall_start=Medium.saturationTemperature(70e5),
      d_wall=8000,
      cp_wall=500,
      g_n_start=g) annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
    TRANSFORM.Fluid.Volumes.Deaerator deaerator(
      redeclare package Medium = Medium,
      redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.Cylinder (length=4, r_inner=1, th_wall=0.01),
      energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
      p_start=5e5,
      level_start=2,
      use_T_start=false,
      d_wall=8000,
      cp_wall=500,
      Twall_start=Medium.saturationTemperature(5e5),
      g_n_start=g) annotation (Placement(transformation(extent={{40,-10},{60,10}})));
    Real x[2]={(drum.riserPort.p - drum.medium_vapor.p)/(drum.medium_liquid.d*g*drum.level) - 1,
        (deaerator.drain.p - deaerator.medium.p)/(Medium.bubbleDensity(Medium.setSat_p(deaerator.medium.p))*g*deaerator.level) - 1}
      "Error of the static head";
  end Vessels;
  Vessels vessels(redeclare package Medium = Water, g=g_moon) "Their systemTF has another gravity at the start and during the run" annotation (Placement(transformation(extent={{50,-10},{70,10}})));
  Column own(redeclare package Medium = Medium, h=h, p=p, T=T, elevation(g_n=g_mars)) "Gravity set on the component" annotation (Placement(transformation(extent={{-70,30},{-50,50}})));
  ColumnWithSystem nested(redeclare package Medium = Medium, h=h, p=p, T=T) "Its own systemTF, at its defaults" annotation (Placement(transformation(extent={{-10,30},{10,50}})));
  ColumnWithSystem oldName(redeclare package Medium = Medium, h=h, p=p, T=T, systemTF(g=g_mars)) "The old name g of g_n_start" annotation (Placement(transformation(extent={{50,30},{70,50}})));
  TRANSFORM.Fluid.Volumes.BoilerDrum drum(
    redeclare package Medium = Water,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.Cylinder (length=4, r_inner=1, th_wall=0.01),
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    p_vapor_start=70e5,
    Twall_start=Water.saturationTemperature(70e5),
    d_wall=8000,
    cp_wall=500,
    g_n_start=g_mars) "Only g_n_start set on the component" annotation (Placement(transformation(extent={{-70,-50},{-50,-30}})));
  TRANSFORM.Fluid.Volumes.Deaerator deaerator(
    redeclare package Medium = Water,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.Cylinder (length=4, r_inner=1, th_wall=0.01),
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    p_start=5e5,
    level_start=2,
    use_T_start=false,
    d_wall=8000,
    cp_wall=500,
    Twall_start=Water.saturationTemperature(5e5),
    g_n_start=g_mars) "Only g_n_start set on the component" annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T pumpSource(redeclare package Medium = Medium, m_flow=rho*V_flow, T=T, nPorts=1)
    annotation (Placement(transformation(extent={{30,-50},{50,-30}})));
  TRANSFORM.Fluid.Machines.Pump_Controlled pump(
    redeclare package Medium = Medium,
    N_nominal=1500,
    redeclare model FlowChar =
        TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.PerformanceCurve (
        head_curve={0,head,2*head}, V_flow_curve={1.5*V_flow,V_flow,0}),
    p_a_start=p,
    p_b_start=p + rho*Modelica.Constants.g_n*head,
    m_flow_nominal=rho*V_flow,
    dp_nominal=rho*Modelica.Constants.g_n*head) "Its head curve is in meters at the gravity of the earth"
    annotation (Placement(transformation(extent={{60,-50},{80,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT pumpSink(redeclare package Medium = Medium, p=10*p, T=T, nPorts=1)
    annotation (Placement(transformation(extent={{80,-90},{60,-70}})));
  parameter SI.Height head=30 "Head of the pump at V_flow";
  parameter SI.VolumeFlowRate V_flow=0.001;
  final parameter SI.Density rho=Medium.density(Medium.setState_pTX(p, T)) "Density of the liquid";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={own.dp/(rho*g_mars*h) - 1,
      nested.dp/(rho*Modelica.Constants.g_n*h) - 1,
      oldName.dp/(rho*g_mars*h) - 1,
      (drum.riserPort.p - drum.medium_vapor.p)/(drum.medium_liquid.d*g_mars*drum.level) - 1,
      (deaerator.drain.p - deaerator.medium.p)/(Water.bubbleDensity(Water.setSat_p(deaerator.medium.p))*g_mars*deaerator.level) - 1,
      (pump.port_b.p - pump.port_a.p)/(rho*Modelica.Constants.g_n*head) - 1,
      vessels.x[1],
      vessels.x[2]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(pumpSource.ports[1], pump.port_a) annotation (Line(points={{50,-40},{60,-40}}, color={0,127,255}));
  connect(pump.port_b, pumpSink.ports[1]) annotation (Line(points={{80,-40},{90,-40},{90,-60},{54,-60},{54,-80},{60,-80}}, color={0,127,255}));
  annotation (experiment(StopTime=10, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: which gravity a component takes when <code>TRANSFORM.Fluid.SystemTF</code> is not the only place that sets one.</p>
</html>"));
end Gravity_Rules;
