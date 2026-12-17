within TRANSFORMTest.Fluid.Gravity;
model Gravity_Vessels
  "Pressure at the bottom of steam vessels under the gravity of systemTF"
  extends TRANSFORM.Icons.Example;
  // The pressure at the bottom of each vessel is that of the steam plus rho*g*level. The inlet of the
  // separator lies half its height, 1 m, below its middle.
  package Medium = Modelica.Media.Water.StandardWater;
  parameter SI.Acceleration g_start=1.62 "Gravity at the start, that of the moon";
  parameter SI.Time t_end=10 "End of the run";
  SI.Acceleration g=g_start*(1 + time/t_end) "Gravity during the run, doubled at the end";
  inner TRANSFORM.Fluid.SystemTF systemTF(g_n_start=g_start, g_n=g)
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  import Modelica.Fluid.Types.Dynamics;
  TRANSFORM.Fluid.Volumes.BoilerDrum drum(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.Cylinder (length=4, r_inner=1, th_wall=0.01),
    energyDynamics=Dynamics.FixedInitial,
    p_vapor_start=70e5,
    Twall_start=Medium.saturationTemperature(70e5),
    d_wall=8000,
    cp_wall=500,
    portPosition_downcomer=0.2) annotation (Placement(transformation(extent={{-70,20},{-50,40}})));
  TRANSFORM.Fluid.Volumes.Deaerator deaerator(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.Cylinder (length=4, r_inner=1, th_wall=0.01),
    energyDynamics=Dynamics.FixedInitial,
    p_start=5e5,
    level_start=2,
    use_T_start=false,
    d_wall=8000,
    cp_wall=500,
    Twall_start=Medium.saturationTemperature(5e5)) annotation (Placement(transformation(extent={{30,20},{50,40}})));
  TRANSFORM.Fluid.Volumes.Condenser condenser(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.withInternals.Cylinder_wInternalPipe (
        orientation="Horizontal", length=5, r_inner=1.5, nTubes=1800, r_tube_inner=0.008, th_tube=0.002, th_wall=0.001),
    energyDynamics=Dynamics.FixedInitial,
    use_T_start=false,
    level_start=0.5,
    alphaInt_WExt=1000,
    p_start=1e4,
    p_start_coolant=101325) annotation (Placement(transformation(extent={{-70,-50},{-50,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h coolant(
    redeclare package Medium = Medium,
    m_flow=30,
    h=5e4,
    nPorts=1) annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph coolantSink(
    redeclare package Medium = Medium,
    p=101325,
    h=1e5,
    nPorts=1) annotation (Placement(transformation(extent={{-10,-90},{10,-70}})));
  TRANSFORM.Fluid.Volumes.MoistureSeparator separator(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=1, dheight=2),
    energyDynamics=TRANSFORM.Types.Dynamics.FixedInitial,
    p_start=70e5,
    use_T_start=false,
    h_start=2.5e6) annotation (Placement(transformation(extent={{30,-50},{50,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph liquidSink(
    redeclare package Medium = Medium,
    p=70e5,
    h=1e6,
    nPorts=1) annotation (Placement(transformation(extent={{80,-90},{60,-70}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={(drum.riserPort.p - drum.medium_vapor.p)/(drum.medium_liquid.d*g*drum.level) - 1,
      (deaerator.drain.p - deaerator.medium.p)/(Medium.bubbleDensity(Medium.setSat_p(deaerator.medium.p))*g*deaerator.level) - 1,
      (condenser.portFluidDrain.p - condenser.medium.p)/(Medium.bubbleDensity(Medium.setSat_p(condenser.medium.p))*g*condenser.level) - 1,
      (drum.downcomerPort.p - drum.medium_vapor.p)/(drum.medium_liquid.d*g*(drum.level - 0.2)) - 1,
      (separator.port_a.p - separator.medium.p)/(separator.medium.d*g*1) - 1})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(coolant.ports[1], condenser.portCoolant_a) annotation (Line(points={{10,-40},{14,-40},{14,-24},{-44,-24},{-44,-40},{-50,-40}}, color={0,127,255}));
  connect(condenser.portCoolant_b, coolantSink.ports[1]) annotation (Line(points={{-50,-45},{-40,-45},{-40,-64},{16,-64},{16,-80},{10,-80}}, color={0,127,255}));
  connect(separator.port_Liquid, liquidSink.ports[1]) annotation (Line(points={{36,-44},{36,-80},{60,-80}}, color={0,127,255}));
  annotation (experiment(StopTime=10, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: the boiler drum, the deaerator, the condenser and the moisture separator take gravity from <code>TRANSFORM.Fluid.SystemTF</code>, also when it changes in time.</p>
</html>"));
end Gravity_Vessels;
