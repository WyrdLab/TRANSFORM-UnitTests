within TRANSFORMTest.Fluid.Volumes;
model Volumes_SteadyEnergy "Volumes, a pipe and vessels with a steady energy or species balance whose mass changes"
  extends TRANSFORM.Icons.Example;
  import Modelica.Fluid.Types.Dynamics;
  package Water = Modelica.Media.Water.StandardWater;
  package Air = Modelica.Media.Air.SimpleAir;
  package MoistAir = Modelica.Media.Air.MoistAir;
  model Vessel "Vessel with a level"
    extends TRANSFORM.Fluid.Volumes.BaseClasses.PartialVolume_wlevel(redeclare package Medium = Air, p_start=1e5, T_start=300,
      level_start=1, level=1, energyDynamics=Dynamics.SteadyState, massDynamics=Dynamics.DynamicFreeInitial);
    parameter SI.MassFlowRate m_flow_in=0.02;
    parameter SI.MassFlowRate m_flow_out=0.015;
    parameter SI.Temperature T_in=330;
    parameter SI.HeatFlowRate Q=400;
  equation
    V = 2;
    mb = m_flow_in - m_flow_out;
    Ub = m_flow_in*Medium.specificEnthalpy_pTX(1e5, T_in, Medium.X_default) - m_flow_out*medium.h + Q;
    mXib = zeros(Medium.nXi);
    mCb = zeros(Medium.nC);
  end Vessel;
  model TwoVessel "Vessel with a liquid and a vapor side"
    extends TRANSFORM.Fluid.Volumes.BaseClasses.PartialTwoVolume_wlevel(redeclare package Medium = MoistAir, p_liquid_start=1e5,
      p_vapor_start=1e5, T_liquid_start=300, T_vapor_start=300, X_liquid_start={0.003,0.997}, X_vapor_start={0.003,0.997},
      level_start=1, level=1, V_vapor=1, energyDynamics=Dynamics.SteadyState, massDynamics=Dynamics.DynamicFreeInitial,
      substanceDynamics=Dynamics.SteadyState);
    parameter SI.MassFlowRate m_flow_in=0.03;
    parameter SI.MassFlowRate m_flow_out=0.01;
    parameter SI.MassFraction X_in[2]={0.012,0.988} "Composition of the inflow";
  equation
    V_liquid = 2;
    {mb_liquid,mb_vapor} = fill(m_flow_in - m_flow_out, 2);
    {Ub_liquid,Ub_vapor} = m_flow_in*Medium.specificEnthalpy_pTX(1e5, 300, X_in) .- m_flow_out*{medium_liquid.h,medium_vapor.h};
    mXib_liquid = m_flow_in*X_in[1:1] - m_flow_out*medium_liquid.Xi;
    mXib_vapor = m_flow_in*X_in[1:1] - m_flow_out*medium_vapor.Xi;
    mCb_liquid = zeros(Medium.nC);
    mCb_vapor = zeros(Medium.nC);
  end TwoVessel;
  parameter SI.Time t_change=50 "The flow into the volume of air stops";
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume water(
    redeclare package Medium = Water,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.2),
    p_start=1e6,
    T_start=300,
    Q_gen=5e4,
    energyDynamics=Dynamics.SteadyState,
    massDynamics=Dynamics.FixedInitial) "Heated; more flows in than out" annotation (Placement(transformation(extent={{-10,40},{10,60}})));
  TRANSFORM.Fluid.Volumes.MixingVolume air(
    redeclare package Medium = Air,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=2),
    nPorts_a=1,
    nPorts_b=1,
    p_start=1e5,
    T_start=300,
    energyDynamics=Dynamics.SteadyState,
    massDynamics=Dynamics.DynamicFreeInitial) "Filled, then emptied; no heat" annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe(
    redeclare package Medium = Air,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        nV=2,
        dimension=0.3,
        length=20),
    exposeState_b=true,
    p_a_start=1e5,
    p_b_start=1e5,
    T_a_start=300,
    T_b_start=300,
    energyDynamics=Dynamics.SteadyState,
    massDynamics=Dynamics.FixedInitial) "More flows in than out; no heat" annotation (Placement(transformation(extent={{-10,-60},{10,-40}})));
  Vessel vessel "Heated; more flows in than out" annotation (Placement(transformation(extent={{-60,-94},{-40,-74}})));
  TwoVessel twoVessel "Filled with moister air" annotation (Placement(transformation(extent={{40,-94},{60,-74}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T water_in(redeclare package Medium = Water, m_flow=2, T=320, nPorts=1)
    annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T water_out(redeclare package Medium = Water, m_flow=-1.99, T=320, nPorts=1)
    annotation (Placement(transformation(extent={{60,40},{40,60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T air_in(redeclare package Medium = Air, use_m_flow_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T air_out(redeclare package Medium = Air, m_flow=-0.01, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T pipe_in(redeclare package Medium = Air, m_flow=0.04, T=310, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-60},{-40,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T pipe_out(redeclare package Medium = Air, m_flow=-0.03, T=310, nPorts=1)
    annotation (Placement(transformation(extent={{60,-60},{40,-40}})));
  Modelica.Blocks.Sources.Step m_flow_air(height=-0.03, offset=0.03, startTime=t_change)
    annotation (Placement(transformation(extent={{-94,-2},{-74,18}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={water.medium.T,water.medium.p/1e5,air.medium.T,air.medium.p/1e5,pipe.mediums[1].T,
        pipe.mediums[2].T,pipe.mediums[2].p/1e5,vessel.medium.T,twoVessel.medium_liquid.Xi[1]*100}) annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(water_in.ports[1], water.port_a) annotation (Line(points={{-40,50},{-6,50}}, color={0,127,255}));
  connect(water.port_b, water_out.ports[1]) annotation (Line(points={{6,50},{40,50}}, color={0,127,255}));
  connect(m_flow_air.y, air_in.m_flow_in) annotation (Line(points={{-73,8},{-60,8}}, color={0,0,127}));
  connect(air_in.ports[1], air.port_a[1]) annotation (Line(points={{-40,0},{-6,0}}, color={0,127,255}));
  connect(air.port_b[1], air_out.ports[1]) annotation (Line(points={{6,0},{40,0}}, color={0,127,255}));
  connect(pipe_in.ports[1], pipe.port_a) annotation (Line(points={{-40,-50},{-10,-50}}, color={0,127,255}));
  connect(pipe.port_b, pipe_out.ports[1]) annotation (Line(points={{10,-50},{40,-50}}, color={0,127,255}));
  annotation (experiment(StopTime=100, Interval=1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>energyDynamics=SteadyState</code> while the mass balance is dynamic: the volumes built on
<code>TRANSFORM.Fluid.Volumes.BaseClasses.PartialVolume</code> and <code>PartialVolume_wlevel</code> and the pipes; and for
<code>substanceDynamics=SteadyState</code> in <code>PartialTwoVolume_wlevel</code>, the only class where it can differ from <code>massDynamics</code>.</p>
<p>x[1], x[2]: temperature and pressure (bar) of 0.2 m3 of water, 2 kg/s at 320 K in, 1.99 kg/s out, 50 kW. x[3], x[4]: the same for 2 m3 of air
without heat, 0.03 kg/s in at the temperature of the start and 0.01 kg/s out; after 50 s only the flow out remains. x[5] to x[7]: temperatures and pressure of a
pipe of air with two volumes, 0.04 kg/s in at 310 K and 0.03 kg/s out. x[8]: temperature of a vessel with 2 m3 of air, 0.02 kg/s in at 330 K, 0.015 kg/s out, 400 W.
x[9]: mass fraction of water in percent of 2 m3 of moist air that starts at 0.3, 0.03 kg/s in with 1.2, 0.01 kg/s out.</p>
<p>Status: validated (reference: <code>dm/dt = sum(m_flow)</code>, <code>d(m*u)/dt = sum(m_flow*h) + Q</code> and <code>d(m*X)/dt = sum(m_flow*X)</code>, solved outside Modelica).</p>
</html>"));
end Volumes_SteadyEnergy;
