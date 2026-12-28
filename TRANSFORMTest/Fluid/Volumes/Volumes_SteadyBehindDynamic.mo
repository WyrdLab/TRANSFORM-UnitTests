within TRANSFORMTest.Fluid.Volumes;
model Volumes_SteadyBehindDynamic "A volume and a pipe with steady balances behind a volume that stores mass and energy"
  extends TRANSFORM.Icons.Example;
  import Modelica.Fluid.Types.Dynamics;
  package Medium = Modelica.Media.Water.StandardWater;
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(redeclare package Medium = Medium, use_T_in=true, m_flow=1, nPorts=1)
    annotation (Placement(transformation(extent={{-90,-10},{-70,10}})));
  Modelica.Blocks.Sources.Step T_in(height=20, offset=330, startTime=5)
    annotation (Placement(transformation(extent={{-100,30},{-80,50}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume dynamicVolume(redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.01),
    p_start=1.3e5, T_start=330) annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance1(redeclare package Medium = Medium, R=1e4)
    annotation (Placement(transformation(extent={{-34,-10},{-14,10}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume steadyVolume(redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.01),
    energyDynamics=Dynamics.SteadyState, massDynamics=Dynamics.SteadyState,
    p_start=1.2e5, T_start=330) annotation (Placement(transformation(extent={{-8,-10},{12,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance2(redeclare package Medium = Medium, R=1e4)
    annotation (Placement(transformation(extent={{18,-10},{38,10}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface steadyPipe(redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (nV=3, dimension=0.05, length=3),
    use_HeatTransfer=true,
    redeclare model InternalHeatGen = TRANSFORM.Fluid.ClosureRelations.InternalVolumeHeatGeneration.Models.DistributedVolume_1D.GenericHeatGeneration (Q_gen=2e4),
    energyDynamics=Dynamics.SteadyState, massDynamics=Dynamics.SteadyState, momentumDynamics=Dynamics.SteadyState,
    p_a_start=1.1e5, p_b_start=1.09e5, T_a_start=330, m_flow_a_start=1) annotation (Placement(transformation(extent={{44,-10},{64,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(redeclare package Medium = Medium, p=1e5, T=330, nPorts=1)
    annotation (Placement(transformation(extent={{92,-10},{72,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={dynamicVolume.medium.T,steadyVolume.medium.T,steadyPipe.mediums[3].T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(T_in.y, source.T_in);
  connect(source.ports[1], dynamicVolume.port_a);
  connect(dynamicVolume.port_b, resistance1.port_a);
  connect(resistance1.port_b, steadyVolume.port_a);
  connect(steadyVolume.port_b, resistance2.port_a);
  connect(resistance2.port_b, steadyPipe.port_a);
  connect(steadyPipe.port_b, sink.ports[1]);
  annotation (experiment(StopTime=60, Interval=0.5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of volumes and pipes with <code>energyDynamics</code> and <code>massDynamics = SteadyState</code> behind a volume that stores mass and energy.
Water flows in at 1 kg/s; after 5 s it is 20 K warmer. The first volume follows with its time constant of about 10 s, and the two steady ones follow it at once.</p>
<p>x[1]: temperature in the first volume. x[2]: that in the steady volume behind it, the same. x[3]: that at the end of the steady pipe, which is heated with 3 times 20 kW.</p>
<p>Status: validated (reference: mass and energy balance of the first volume, integrated outside Modelica, and the heat per kilogram in the pipe).</p>
</html>"));
end Volumes_SteadyBehindDynamic;
