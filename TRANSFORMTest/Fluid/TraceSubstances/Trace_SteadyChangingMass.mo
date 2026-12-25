within TRANSFORMTest.Fluid.TraceSubstances;
model Trace_SteadyChangingMass "Volumes, a pipe, vessels and tanks with a steady trace balance whose mass changes"
  extends TRANSFORM.Icons.Example;
  // A steady trace balance alone, 0 = sum(m_flow*C), leaves out what the changing mass holds: 0.03 kg/s with C = 1 in and
  // 0.01 kg/s out would give C = 3. The flows are given, so the mass and the concentrations follow without the fluid state.
  import Modelica.Fluid.Types.Dynamics;
  package Air = Modelica.Media.Air.SimpleAir (extraPropertiesNames={"Trace"}, C_nominal={0.1});
  package Water = Modelica.Media.Water.StandardWater (extraPropertiesNames={"Trace"}, C_nominal={0.1});
  model Vessel "Vessel with a level"
    extends TRANSFORM.Fluid.Volumes.BaseClasses.PartialVolume_wlevel(redeclare package Medium = Air, p_start=1e5, T_start=300,
      C_start={0.25}, level_start=1, level=1, traceDynamics=Dynamics.SteadyState);
    parameter SI.MassFlowRate m_flow_in=0.03;
    parameter TRANSFORM.Units.ExtraProperty C_in=1 "Concentration of the inflow";
    parameter SI.MassFlowRate m_flow_out=0.01;
  equation
    V = 2;
    mb = m_flow_in - m_flow_out;
    Ub = m_flow_in*Medium.specificEnthalpy_pTX(1e5, 300, Medium.X_default) - m_flow_out*medium.h;
    mXib = zeros(Medium.nXi);
    mCb = {m_flow_in*C_in - m_flow_out*C[1]};
  end Vessel;
  model Vessel_old "Vessel with a level, older base class"
    extends TRANSFORM.Fluid.Volumes.BaseClasses.PartialVolume_wlevelold(redeclare package Medium = Water, p_start=1e5, T_start=500,
      C_start={0.25}, level_start=1, V=2, traceDynamics=Dynamics.SteadyState);
    parameter SI.MassFlowRate m_flow_in=0.02;
    parameter TRANSFORM.Units.ExtraProperty C_in=1 "Concentration of the inflow";
    parameter SI.MassFlowRate m_flow_out=0.01;
  equation
    level = 1;
    mb = m_flow_in - m_flow_out;
    Ub = m_flow_in*Medium.specificEnthalpy_pTX(1e5, 500, Medium.X_default) - m_flow_out*medium.h;
    mXib = zeros(Medium.nXi);
    mCb = {m_flow_in*C_in - m_flow_out*C[1]};
  end Vessel_old;
  model TwoVessel "Vessel with a liquid and a vapor side"
    extends TRANSFORM.Fluid.Volumes.BaseClasses.PartialTwoVolume_wlevel(redeclare package Medium = Air, p_liquid_start=1e5,
      p_vapor_start=1e5, T_liquid_start=300, T_vapor_start=300, C_liquid_start={0.25}, C_vapor_start={2}, level_start=1,
      level=1, V_vapor=1, traceDynamics=Dynamics.SteadyState);
    parameter SI.MassFlowRate m_flow_in=0.03;
    parameter TRANSFORM.Units.ExtraProperty C_in=1 "Concentration of the inflow";
    parameter SI.MassFlowRate m_flow_out=0.02;
  equation
    V_liquid = 2;
    {mb_liquid,mb_vapor} = fill(m_flow_in - m_flow_out, 2);
    {Ub_liquid,Ub_vapor} = m_flow_in*Medium.specificEnthalpy_pTX(1e5, 300, Medium.X_default) .- m_flow_out*{medium_liquid.h,medium_vapor.h};
    mXib_liquid = zeros(Medium.nXi);
    mXib_vapor = zeros(Medium.nXi);
    mCb_liquid = {m_flow_in*C_in - m_flow_out*C_liquid[1]};
    mCb_vapor = {m_flow_in*C_in - m_flow_out*C_vapor[1]};
  end TwoVessel;
  model TwoVessel_new "Vessel with a liquid and a vapor side, newer base class"
    extends TRANSFORM.Fluid.Volumes.BaseClasses.PartialTwoVolume_wlevelnew(redeclare package Medium = Water, p_liquid_start=1e5,
      p_vapor_start=1e5, T_liquid_start=500, T_vapor_start=500, C_liquid_start={0.25}, C_vapor_start={2}, level_start=1,
      level=1, traceDynamics=Dynamics.SteadyState);
    parameter SI.MassFlowRate m_flow_in=0.02;
    parameter TRANSFORM.Units.ExtraProperty C_in=1 "Concentration of the inflow";
    parameter SI.MassFlowRate m_flow_out=0.015;
  equation
    V_liquid = 2;
    V_vapor = 1;
    {mb_liquid,mb_vapor} = fill(m_flow_in - m_flow_out, 2);
    {Ub_liquid,Ub_vapor} = m_flow_in*Medium.specificEnthalpy_pTX(1e5, 500, Medium.X_default) .- m_flow_out*{medium_liquid.h,medium_vapor.h};
    mXib_liquid = zeros(Medium.nXi);
    mXib_vapor = zeros(Medium.nXi);
    mCb_liquid = {m_flow_in*C_in - m_flow_out*C_liquid[1]};
    mCb_vapor = {m_flow_in*C_in - m_flow_out*C_vapor[1]};
  end TwoVessel_new;
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  inner TRANSFORM.Fluid.System system annotation (Placement(transformation(extent={{-70,80},{-50,100}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volume(
    redeclare package Medium = Air,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=2),
    p_start=1e5,
    T_start=300,
    C_start={0.25},
    traceDynamics=Dynamics.SteadyState) "Filled, then emptied" annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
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
    Cs_start={{0.25},{2}},
    massDynamics=Dynamics.FixedInitial,
    traceDynamics=Dynamics.SteadyState) "More flows in than out" annotation (Placement(transformation(extent={{40,40},{60,60}})));
  Vessel vessel annotation (Placement(transformation(extent={{-60,0},{-40,20}})));
  Vessel_old vessel_old annotation (Placement(transformation(extent={{-20,0},{0,20}})));
  TwoVessel twoVessel annotation (Placement(transformation(extent={{20,0},{40,20}})));
  TwoVessel_new twoVessel_new annotation (Placement(transformation(extent={{60,0},{80,20}})));
  TRANSFORM.Fluid.Volumes.ExpansionTank tank(
    redeclare package Medium = Water,
    A=1,
    level_start=1,
    T_start=300,
    C_start={0.25},
    massDynamics=Dynamics.FixedInitial,
    traceDynamics=Dynamics.SteadyState) "The flow at port_b reverses" annotation (Placement(transformation(extent={{-60,-50},{-40,-30}})));
  TRANSFORM.Fluid.Volumes.DumpTank dumpTank(
    redeclare package Medium = Water,
    A=1,
    level_start=1,
    T_start=300,
    C_start={2},
    energyDynamics=Dynamics.FixedInitial,
    massDynamics=Dynamics.FixedInitial,
    traceDynamics=Dynamics.SteadyState) "More flows in than out" annotation (Placement(transformation(extent={{40,-50},{60,-30}})));
  TRANSFORM.Fluid.Volumes.ExpansionTank_1Port tank_1Port(
    redeclare package Medium = Water,
    A=1,
    level_start=1,
    T_start=300,
    C_start={0.25},
    massDynamics=Dynamics.FixedInitial,
    traceDynamics=Dynamics.SteadyState) "Only emptied" annotation (Placement(transformation(extent={{-10,-80},{10,-60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T volume_in(redeclare package Medium = Air, use_m_flow_in=true, T=300, C={1}, nPorts=1)
    annotation (Placement(transformation(extent={{-90,40},{-70,60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T volume_out(redeclare package Medium = Air, m_flow=-0.01, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-10,40},{-30,60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T pipe_in(redeclare package Medium = Air, m_flow=0.04, T=300, C={1}, nPorts=1)
    annotation (Placement(transformation(extent={{10,40},{30,60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T pipe_out(redeclare package Medium = Air, m_flow=-0.03, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{90,40},{70,60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T tank_in(redeclare package Medium = Water, m_flow=30, T=300, C={1}, nPorts=1)
    annotation (Placement(transformation(extent={{-90,-50},{-70,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T tank_out(redeclare package Medium = Water, use_m_flow_in=true, T=300, C={0.4}, nPorts=1)
    annotation (Placement(transformation(extent={{-10,-50},{-30,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T dumpTank_in(redeclare package Medium = Water, m_flow=25, T=300, C={1}, nPorts=1)
    annotation (Placement(transformation(extent={{10,-50},{30,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T dumpTank_out(redeclare package Medium = Water, m_flow=-10, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{90,-50},{70,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T tank_1Port_out(redeclare package Medium = Water, m_flow=-5, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-40,-100},{-20,-80}})));
  Modelica.Blocks.Sources.Step m_flow_volume(height=-0.03, offset=0.03, startTime=50) annotation (Placement(transformation(extent={{-120,48},{-100,68}})));
  Modelica.Blocks.Sources.Step m_flow_tank(height=30, offset=-10, startTime=50) annotation (Placement(transformation(extent={{30,-28},{10,-8}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={volume.C[1],pipe.Cs[2, 1],vessel.C[1],vessel_old.C[1],twoVessel.C_liquid[1],
        twoVessel_new.C_vapor[1],tank.C[1],dumpTank.C[1],tank_1Port.C[1]}) annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(m_flow_volume.y, volume_in.m_flow_in) annotation (Line(points={{-99,58},{-90,58}}, color={0,0,127}));
  connect(volume_in.ports[1], volume.port_a) annotation (Line(points={{-70,50},{-56,50}}, color={0,127,255}));
  connect(volume.port_b, volume_out.ports[1]) annotation (Line(points={{-44,50},{-30,50}}, color={0,127,255}));
  connect(pipe_in.ports[1], pipe.port_a) annotation (Line(points={{30,50},{40,50}}, color={0,127,255}));
  connect(pipe.port_b, pipe_out.ports[1]) annotation (Line(points={{60,50},{70,50}}, color={0,127,255}));
  connect(tank_in.ports[1], tank.port_a) annotation (Line(points={{-70,-40},{-64,-40},{-64,-46},{-57,-46}}, color={0,127,255}));
  connect(tank.port_b, tank_out.ports[1]) annotation (Line(points={{-43,-46},{-36,-46},{-36,-40},{-30,-40}}, color={0,127,255}));
  connect(m_flow_tank.y, tank_out.m_flow_in) annotation (Line(points={{9,-18},{0,-18},{0,-32},{-10,-32}}, color={0,0,127}));
  connect(dumpTank_in.ports[1], dumpTank.port_a) annotation (Line(points={{30,-40},{36,-40},{36,-26},{50,-26},{50,-31.6}}, color={0,127,255}));
  connect(dumpTank.port_b, dumpTank_out.ports[1]) annotation (Line(points={{50,-48.4},{50,-54},{64,-54},{64,-40},{70,-40}}, color={0,127,255}));
  connect(tank_1Port_out.ports[1], tank_1Port.port) annotation (Line(points={{-20,-90},{0,-90},{0,-78.4}}, color={0,127,255}));
  annotation (experiment(StopTime=100, Interval=1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>traceDynamics=SteadyState</code> while the mass balance is dynamic, for the classes that have a trace balance of their own
and hold fluid; the older pipe base <code>PartialDistributedVolumeold</code>, which no model uses, is not covered. The flows are given; what enters has the concentration 1, at a start value of 0.25 or 2.</p>
<p>x[1]: <code>SimpleVolume</code>, air, 0.03 kg/s in and 0.01 kg/s out; after 50 s only the flow out remains and the concentration stays. x[2]: second volume of
a pipe of air with two volumes, 0.04 kg/s in, 0.03 kg/s out. x[3] to x[6]: vessels on <code>PartialVolume_wlevel</code>, <code>PartialVolume_wlevelold</code>,
<code>PartialTwoVolume_wlevel</code> (liquid side) and <code>PartialTwoVolume_wlevelnew</code> (vapor side). x[7]: <code>ExpansionTank</code>, 30 kg/s in and
10 kg/s out; after 50 s 20 kg/s with the concentration 0.4 flow in at the outlet. x[8]: <code>DumpTank</code>, 25 kg/s in, 10 kg/s out.
x[9]: <code>ExpansionTank_1Port</code> that is only emptied.</p>
<p>Status: validated (reference: <code>d(m*C)/dt = sum(m_flow*C)</code> with <code>dm/dt = sum(m_flow)</code>, solved outside Modelica).</p>
</html>"));
end Trace_SteadyChangingMass;
