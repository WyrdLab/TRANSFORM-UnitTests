within TRANSFORMTest.Fluid.ClosureRelations;
model UpstreamScheme_TwoPhaseForced
  "TwoPhase_Developed_2Region_NumStable with mean properties (useUpstreamScheme = false) in a heated vertical pipe with forced flow, at 10 and 20 volumes"
  extends TRANSFORM.Icons.Example;
  // Two identical vertical pipes (2 m, 1 cm, flow upwards), one with 10 volumes and one with 20,
  // each with the two-phase flow model and useUpstreamScheme = false. Water at 70 bar enters at
  // 540 K (about 19 K below saturation) from a mass flow source and leaves to a fixed pressure.
  // The heat ramps from 0 to 15 kW (100-300 s), so the water boils in the upper part; then the
  // flow ramps from 0.05 to 0.02 kg/s (500-700 s), so the boiling moves down and the outlet
  // quality rises to about 0.4. The pressure drop over each pipe is its static head with the mean
  // density of neighbouring volumes plus friction with their mean properties.
  //   unitTests.x: the inlet pressure (the outlet pressure is fixed) and the outlet volume's
  //   density, of each pipe.
  // Not checked: the momentum-balance form with dynamic momentum (from_dp = false), reversing flow.
  package Medium = Modelica.Media.Water.StandardWater;
  inner TRANSFORM.Fluid.System system(p_start=p_out, T_start=T_in);
  parameter SI.Pressure p_out = 70e5 "Outlet pressure";
  parameter SI.Temperature T_in = 540 "Inlet temperature";
  parameter SI.MassFlowRate m_flow = 0.05 "Mass flow rate before the flow ramp";
  parameter SI.Power Q_total = 15e3 "Heat into each pipe after the heat ramp";
  parameter SI.Length length = 2 "Pipe length";
  parameter SI.Diameter D = 0.01 "Pipe diameter";
  parameter SI.Density d_in = Medium.density_pT(p_out, T_in) "Inlet density, for the start pressure";
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe10(
    redeclare package Medium = Medium,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        dimension=D, length=length, angle=1.5707963267949, nV=10),
    redeclare model FlowModel =
        TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.TwoPhase_Developed_2Region_NumStable
        (useUpstreamScheme=false),
    use_HeatTransfer=true,
    p_a_start=p_out + d_in*Modelica.Constants.g_n*length,
    p_b_start=p_out,
    T_a_start=T_in,
    m_flow_a_start=m_flow,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "10 volumes"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=90, origin={-30,0})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe20(
    redeclare package Medium = Medium,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        dimension=D, length=length, angle=1.5707963267949, nV=20),
    redeclare model FlowModel =
        TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.TwoPhase_Developed_2Region_NumStable
        (useUpstreamScheme=false),
    use_HeatTransfer=true,
    p_a_start=p_out + d_in*Modelica.Constants.g_n*length,
    p_b_start=p_out,
    T_a_start=T_in,
    m_flow_a_start=m_flow,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "20 volumes"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=90, origin={30,0})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source10(redeclare package Medium = Medium,
    use_m_flow_in=true, T=T_in, nPorts=1) "Inlet flow into pipe10"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=90, origin={-30,-50})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source20(redeclare package Medium = Medium,
    use_m_flow_in=true, T=T_in, nPorts=1) "Inlet flow into pipe20"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=90, origin={30,-50})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Medium,
    p=p_out, T=T_in, nPorts=2)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, origin={0,50})));
  Modelica.Blocks.Sources.Ramp m_flow_set(height=-0.6*m_flow, offset=m_flow,
    duration=200, startTime=500) "Flow ramp: 0.05 to 0.02 kg/s"
    annotation (Placement(transformation(extent={{-60,-90},{-40,-70}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow heat10[pipe10.nV](
    each use_port=true) "Heat into each volume of pipe10"
    annotation (Placement(transformation(extent={{-70,-10},{-50,10}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow heat20[pipe20.nV](
    each use_port=true) "Heat into each volume of pipe20"
    annotation (Placement(transformation(extent={{70,-10},{50,10}})));
  Modelica.Blocks.Sources.Ramp Q_set10(height=Q_total/pipe10.nV, duration=200, startTime=100)
    "Heat per volume of pipe10"
    annotation (Placement(transformation(extent={{-100,-10},{-80,10}})));
  Modelica.Blocks.Sources.Ramp Q_set20(height=Q_total/pipe20.nV, duration=200, startTime=100)
    "Heat per volume of pipe20"
    annotation (Placement(transformation(extent={{100,-10},{80,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={pipe10.mediums[1].p,
        pipe20.mediums[1].p, pipe10.mediums[pipe10.nV].d, pipe20.mediums[pipe20.nV].d})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source10.ports[1], pipe10.port_a);
  connect(source20.ports[1], pipe20.port_a);
  connect(pipe10.port_b, outlet.ports[1]);
  connect(pipe20.port_b, outlet.ports[2]);
  connect(m_flow_set.y, source10.m_flow_in);
  connect(m_flow_set.y, source20.m_flow_in);
  connect(heat10.port, pipe10.heatPorts[:, 1]);
  connect(heat20.port, pipe20.heatPorts[:, 1]);
  for i in 1:pipe10.nV loop
    connect(Q_set10.y, heat10[i].Q_flow_ext);
  end for;
  for i in 1:pipe20.nV loop
    connect(Q_set20.y, heat20[i].Q_flow_ext);
  end for;
  annotation (experiment(StopTime=1000, __Dymola_NumberOfIntervals=1000, Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: <code>TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.TwoPhase_Developed_2Region_NumStable</code>
with <code>useUpstreamScheme = false</code> (mean properties of neighbouring volumes) in a heated vertical
pipe with forced, boiling flow, at 10 and 20 volumes. Regression-locked only: no outside reference.</p>
</html>"));
end UpstreamScheme_TwoPhaseForced;
