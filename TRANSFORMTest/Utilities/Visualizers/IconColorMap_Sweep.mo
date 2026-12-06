within TRANSFORMTest.Utilities.Visualizers;
model IconColorMap_Sweep
  "Fluid temperatures that sweep the whole icon color map, with colors off and on"
  extends TRANSFORM.Icons.Example;
  package Medium = TRANSFORM.Media.Fluids.DOWTHERM.LinearDOWTHERM_A_95C;
  Modelica.Blocks.Sources.Ramp T_in(
    height=100,
    duration=100,
    offset=283.15) "Inflow temperature, across systemTF.val_min to val_max"
    annotation (Placement(transformation(extent={{-100,-4},{-88,8}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(
    redeclare package Medium = Medium,
    use_T_in=true,
    m_flow=1,
    nPorts=1) annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volume_off(
    redeclare package Medium = Medium,
    p_start=1.2e5,
    T_start=283.15,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume
        (V=0.01)) "Colors off (systemTF.showColors = false)"
    annotation (Placement(transformation(extent={{-50,-10},{-30,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance_1(
    redeclare package Medium = Medium,
    R=1e4) annotation (Placement(transformation(extent={{-20,-10},{0,10}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe_off(
    redeclare package Medium = Medium,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.GenericPipe
        (nV=2, dimensions=fill(0.1, 2), dlengths=fill(0.5, 2)),
    p_a_start=1.1e5,
    p_b_start=1.1e5,
    T_a_start=283.15,
    T_b_start=283.15,
    m_flow_a_start=1) "Colors off (systemTF.showColors = false)"
    annotation (Placement(transformation(extent={{10,-10},{30,10}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volume_on(
    redeclare package Medium = Medium,
    showColors=true,
    p_start=1.1e5,
    T_start=283.15,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume
        (V=0.01)) "Colors on"
    annotation (Placement(transformation(extent={{40,-10},{60,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance_2(
    redeclare package Medium = Medium,
    R=1e4) annotation (Placement(transformation(extent={{66,-10},{86,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(
    redeclare package Medium = Medium,
    p=1e5,
    T=283.15,
    nPorts=1) annotation (Placement(transformation(extent={{110,-10},{90,10}})));
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{80,40},{100,60}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={volume_off.medium.T,
        pipe_off.mediums[2].T,volume_on.medium.T,volume_on.dynColor[1],
        volume_on.dynColor[2],volume_on.dynColor[3]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(T_in.y, source.T_in)
    annotation (Line(points={{-87.4,2},{-82,2},{-82,4}}, color={0,0,127}));
  connect(source.ports[1], volume_off.port_a)
    annotation (Line(points={{-60,0},{-46,0}}, color={0,127,255}));
  connect(volume_off.port_b, resistance_1.port_a)
    annotation (Line(points={{-34,0},{-17,0}}, color={0,127,255}));
  connect(resistance_1.port_b, pipe_off.port_a)
    annotation (Line(points={{-3,0},{10,0}}, color={0,127,255}));
  connect(pipe_off.port_b, volume_on.port_a)
    annotation (Line(points={{30,0},{44,0}}, color={0,127,255}));
  connect(volume_on.port_b, resistance_2.port_a)
    annotation (Line(points={{56,0},{69,0}}, color={0,127,255}));
  connect(resistance_2.port_b, sink.ports[1])
    annotation (Line(points={{83,0},{90,0}}, color={0,127,255}));
  annotation (experiment(StopTime=150, __Dymola_NumberOfIntervals=150),
    Documentation(info="<html>
<p>Regression test for <code>TRANSFORM.Utilities.Visualizers.IconColorMap</code> in a volume and a
pipe. The inflow temperature rises through the whole color map range of <code>systemTF</code>
(<code>val_min</code> to <code>val_max</code>), so the color index of each icon passes all its
values. <code>volume_off</code> and <code>pipe_off</code> have colors off (the default),
<code>volume_on</code> has them on. The fluid temperatures and the color of <code>volume_on</code>
are compared with their baselines.</p>
</html>"));
end IconColorMap_Sweep;
