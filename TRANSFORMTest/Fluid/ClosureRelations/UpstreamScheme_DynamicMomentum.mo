within TRANSFORMTest.Fluid.ClosureRelations;
model UpstreamScheme_DynamicMomentum
  "SinglePhase_Developed_2Region_NumStable with mean properties (useUpstreamScheme = false) and dynamic momentum (from_dp = false) in a heated vertical pipe, at 5 and 10 volumes"
  extends TRANSFORM.Icons.Example;
  // Two identical vertical pipes (2 m, 1 cm, flow upwards), one with 5 volumes and one with 10,
  // each with useUpstreamScheme = false, dynamic momentum (momentumDynamics =
  // SteadyStateInitial) and from_dp = false, so the flow model computes the pressure drop from
  // the flow. from_dp = false is set because its default is true for SteadyStateInitial; the
  // steady start (mass and momentum) avoids a pressure wave at t = 0. Water at 5 bar enters at
  // 300 K from a mass flow source and leaves to a fixed pressure. The heat ramps from 0 to 5 kW
  // (10-30 s), so the water warms to 324 K and its density falls along the pipe; then the flow
  // ramps from 0.05 to 0.02 kg/s (50-70 s; its corners rounded by a first-order filter, 2 s, so
  // they set off no pressure waves) and the outlet reaches 360 K. The pressure drop over
  // each pipe is its static head with the mean density of neighbouring volumes plus friction
  // with their mean properties.
  //   unitTests.x: the inlet pressure (the outlet pressure is fixed) and the pressure of a
  //   middle volume, of each pipe.
  package Medium = Modelica.Media.Water.StandardWater;
  inner TRANSFORM.Fluid.System system(p_start=p_out, T_start=T_in);
  parameter SI.Pressure p_out = 5e5 "Outlet pressure";
  parameter SI.Temperature T_in = 300 "Inlet temperature";
  parameter SI.MassFlowRate m_flow = 0.05 "Mass flow rate before the flow ramp";
  parameter SI.Power Q_total = 5e3 "Heat into each pipe after the heat ramp";
  parameter SI.Length length = 2 "Pipe length";
  parameter SI.Diameter D = 0.01 "Pipe diameter";
  parameter SI.Density d_in = Medium.density_pT(p_out, T_in) "Inlet density, for the start pressure";
  replaceable model FlowModel =
      TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable
      (useUpstreamScheme=false, from_dp=false)
    constrainedby
    TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.PartialDistributedStaggeredFlow
    "Flow model of both pipes";
  parameter Modelica.Fluid.Types.Dynamics momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial
    "Momentum balance of both pipes";
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe5(
    redeclare package Medium = Medium,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        dimension=D, length=length, angle=1.5707963267949, nV=5),
    redeclare model FlowModel = FlowModel,
    use_HeatTransfer=true,
    p_a_start=p_out + d_in*Modelica.Constants.g_n*length,
    p_b_start=p_out,
    T_a_start=T_in,
    m_flow_a_start=m_flow,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    momentumDynamics=momentumDynamics) "5 volumes"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=90, origin={-30,0})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe10(
    redeclare package Medium = Medium,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        dimension=D, length=length, angle=1.5707963267949, nV=10),
    redeclare model FlowModel = FlowModel,
    use_HeatTransfer=true,
    p_a_start=p_out + d_in*Modelica.Constants.g_n*length,
    p_b_start=p_out,
    T_a_start=T_in,
    m_flow_a_start=m_flow,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    momentumDynamics=momentumDynamics) "10 volumes"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=90, origin={30,0})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source5(redeclare package Medium = Medium,
    use_m_flow_in=true, T=T_in, nPorts=1) "Inlet flow into pipe5"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=90, origin={-30,-50})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source10(redeclare package Medium = Medium,
    use_m_flow_in=true, T=T_in, nPorts=1) "Inlet flow into pipe10"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=90, origin={30,-50})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Medium,
    p=p_out, T=T_in, nPorts=2)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, origin={0,50})));
  Modelica.Blocks.Sources.Ramp m_flow_set(height=-0.6*m_flow, offset=m_flow,
    duration=20, startTime=50) "Flow ramp: 0.05 to 0.02 kg/s"
    annotation (Placement(transformation(extent={{-90,-90},{-70,-70}})));
  Modelica.Blocks.Continuous.FirstOrder m_flow_smooth(T=2,
    initType=Modelica.Blocks.Types.Init.SteadyState)
    "Rounds the corners of the flow ramp, which would set off pressure waves"
    annotation (Placement(transformation(extent={{-60,-90},{-40,-70}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow heat5[pipe5.nV](
    each use_port=true) "Heat into each volume of pipe5"
    annotation (Placement(transformation(extent={{-70,-10},{-50,10}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow heat10[pipe10.nV](
    each use_port=true) "Heat into each volume of pipe10"
    annotation (Placement(transformation(extent={{70,-10},{50,10}})));
  Modelica.Blocks.Sources.Ramp Q_set5(height=Q_total/pipe5.nV, duration=20, startTime=10)
    "Heat per volume of pipe5"
    annotation (Placement(transformation(extent={{-100,-10},{-80,10}})));
  Modelica.Blocks.Sources.Ramp Q_set10(height=Q_total/pipe10.nV, duration=20, startTime=10)
    "Heat per volume of pipe10"
    annotation (Placement(transformation(extent={{100,-10},{80,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={pipe5.mediums[1].p,
        pipe10.mediums[1].p, pipe5.mediums[3].p, pipe10.mediums[5].p})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source5.ports[1], pipe5.port_a);
  connect(source10.ports[1], pipe10.port_a);
  connect(pipe5.port_b, outlet.ports[1]);
  connect(pipe10.port_b, outlet.ports[2]);
  connect(m_flow_set.y, m_flow_smooth.u);
  connect(m_flow_smooth.y, source5.m_flow_in);
  connect(m_flow_smooth.y, source10.m_flow_in);
  connect(heat5.port, pipe5.heatPorts[:, 1]);
  connect(heat10.port, pipe10.heatPorts[:, 1]);
  for i in 1:pipe5.nV loop
    connect(Q_set5.y, heat5[i].Q_flow_ext);
  end for;
  for i in 1:pipe10.nV loop
    connect(Q_set10.y, heat10[i].Q_flow_ext);
  end for;
  annotation (experiment(StopTime=100, __Dymola_NumberOfIntervals=1000, Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: <code>TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable</code>
with <code>useUpstreamScheme = false</code> (mean properties of neighbouring volumes) and dynamic momentum
(<code>from_dp = false</code>: pressure drop from the flow) in a heated vertical pipe with forced flow, at 5 and 10
volumes. Regression-locked only: no outside reference.</p>
</html>"));
end UpstreamScheme_DynamicMomentum;
