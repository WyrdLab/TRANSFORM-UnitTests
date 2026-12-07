within TRANSFORMTest.Fluid.ClosureRelations;
model ReynoldsRelation_Pipe
  "SinglePhase_ReynoldsRelation_NumStable with steady momentum (from_dp = true) in horizontal pipes against Hagen-Poiseuille and Blasius, at 2, 5 and 10 volumes"
  // Six horizontal pipes (1 m, 1 cm) of water at 300 K between two fixed pressures, steady
  // momentum, so the flow model computes the flow from the pressure difference. The pressure
  // difference ramps from +dp_max to -dp_max (10-30 s), so the flow reverses.
  // Each flow segment carries fL/D+K = A + B*Re^(-C), whatever its length. Neither port exposes
  // a volume's state (exposeState_a = false; exposeState_b = false is the default), so a fixed
  // pressure does not meet a pressure state: the pipe has nV + 1 flow segments, and A and B are
  // the whole-pipe values over nV + 1.
  //   Laminar pipes (A = 0, B = 64*L/D/(nV+1), C = 1), dp_max = 20 Pa (Re up to about 860):
  //   gap of the flow to Hagen-Poiseuille, m = dp*rho*A*D^2/(32*mu*L), over the largest flow,
  //   with the density and viscosity of the pipe's first volume (the pipes are isothermal).
  //   Turbulent pipes (A = K/(nV+1), B = 0.316*L/D/(nV+1), C = 0.25, K = 1.5), dp_max = 2 kPa
  //   (Re up to about 11000): gap of (K + 0.316*Re^(-0.25)*L/D)*m*|m|/(2*rho*A^2), at the
  //   model's flow, to the imposed pressure difference, over dp_max.
  //   unitTests.x[1..3]: laminar, upstream properties, 2, 5 and 10 volumes
  //   unitTests.x[4]: laminar, mean properties (useUpstreamScheme = false), 5 volumes
  //   unitTests.x[5]: turbulent, upstream properties, 5 volumes; 0 while |dp| < dp_band, where the
  //   flow model joins the two flow directions over its regularization band
  //   unitTests.x[6]: turbulent, mean properties, 10 volumes
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  inner TRANSFORM.Fluid.System system(p_start=p_out, T_start=T);
  parameter SI.Pressure p_out = 2e5 "Outlet pressure";
  parameter SI.Temperature T = 300 "Temperature";
  parameter SI.Length length = 1 "Pipe length";
  parameter SI.Diameter D = 0.01 "Pipe diameter";
  parameter SI.Area crossArea = Modelica.Constants.pi*D^2/4 "Cross-sectional area";
  parameter Real K = 1.5 "Constant loss coefficient of the turbulent pipes";
  parameter SI.PressureDifference dp_max_lam = 20 "Largest pressure difference, laminar pipes";
  parameter SI.PressureDifference dp_max_turb = 2000 "Largest pressure difference, turbulent pipes";
  parameter SI.PressureDifference dp_band = 10
    "Pressure differences below which the turbulent pipe with upstream properties is not scored: there its flow model joins the two flow directions over a band of dp_small (1 Pa) on purpose";
  parameter SI.MassFlowRate m_max_lam = dp_max_lam*Medium.density_pT(p_out, T)*crossArea*D^2/(32*
    Medium.dynamicViscosity(Medium.setState_pT(p_out, T))*length) "Hagen-Poiseuille flow at dp_max_lam";
  SI.PressureDifference dp_lam = inletLam.p_in - p_out "Pressure difference, laminar pipes";
  SI.PressureDifference dp_turb = inletTurb.p_in - p_out "Pressure difference, turbulent pipes";
  SI.PressureDifference dp_turb5 = dp_turbulent(turb5.port_a.m_flow, turb5.mediums[1].state, D, length, crossArea, K) "Blasius and K at the flow of turb5";
  SI.PressureDifference dp_turb10_mean = dp_turbulent(turb10_mean.port_a.m_flow, turb10_mean.mediums[1].state, D, length, crossArea, K)
    "Blasius and K at the flow of turb10_mean";
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface lam2(
    redeclare package Medium = Medium,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        dimension=D, length=length, nV=2),
    exposeState_a=false,
    redeclare model FlowModel =
        TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_ReynoldsRelation_NumStable
        (A=0, B=64*length/(D*3), C=1),
    p_a_start=p_out,
    p_b_start=p_out,
    T_a_start=T,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyState) "laminar, 2 volumes"
    annotation (Placement(transformation(extent={{-10,50},{10,70}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface lam5(
    redeclare package Medium = Medium,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        dimension=D, length=length, nV=5),
    exposeState_a=false,
    redeclare model FlowModel =
        TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_ReynoldsRelation_NumStable
        (A=0, B=64*length/(D*6), C=1),
    p_a_start=p_out,
    p_b_start=p_out,
    T_a_start=T,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyState) "laminar, 5 volumes"
    annotation (Placement(transformation(extent={{-10,26},{10,46}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface lam10(
    redeclare package Medium = Medium,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        dimension=D, length=length, nV=10),
    exposeState_a=false,
    redeclare model FlowModel =
        TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_ReynoldsRelation_NumStable
        (A=0, B=64*length/(D*11), C=1),
    p_a_start=p_out,
    p_b_start=p_out,
    T_a_start=T,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyState) "laminar, 10 volumes"
    annotation (Placement(transformation(extent={{-10,2},{10,22}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface lam5_mean(
    redeclare package Medium = Medium,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        dimension=D, length=length, nV=5),
    exposeState_a=false,
    redeclare model FlowModel =
        TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_ReynoldsRelation_NumStable
        (A=0, B=64*length/(D*6), C=1, useUpstreamScheme=false),
    p_a_start=p_out,
    p_b_start=p_out,
    T_a_start=T,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyState) "laminar, 5 volumes, mean properties"
    annotation (Placement(transformation(extent={{-10,-22},{10,-2}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface turb5(
    redeclare package Medium = Medium,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        dimension=D, length=length, nV=5),
    exposeState_a=false,
    redeclare model FlowModel =
        TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_ReynoldsRelation_NumStable
        (A=K/6, B=0.316*length/(D*6), C=0.25),
    p_a_start=p_out,
    p_b_start=p_out,
    T_a_start=T,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyState) "Blasius and K, 5 volumes"
    annotation (Placement(transformation(extent={{-10,-46},{10,-26}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface turb10_mean(
    redeclare package Medium = Medium,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        dimension=D, length=length, nV=10),
    exposeState_a=false,
    redeclare model FlowModel =
        TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_ReynoldsRelation_NumStable
        (A=K/11, B=0.316*length/(D*11), C=0.25, useUpstreamScheme=false),
    p_a_start=p_out,
    p_b_start=p_out,
    T_a_start=T,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyState) "Blasius and K, 10 volumes, mean properties"
    annotation (Placement(transformation(extent={{-10,-70},{10,-50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inletLam(redeclare package Medium = Medium,
    use_p_in=true, T=T, nPorts=4) "Inlet of the laminar pipes"
    annotation (Placement(transformation(extent={{-60,30},{-40,50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inletTurb(redeclare package Medium = Medium,
    use_p_in=true, T=T, nPorts=2) "Inlet of the turbulent pipes"
    annotation (Placement(transformation(extent={{-60,-70},{-40,-50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Medium,
    p=p_out, T=T, nPorts=6)
    annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  Modelica.Blocks.Sources.Ramp p_lam(height=-2*dp_max_lam, offset=p_out + dp_max_lam,
    duration=20, startTime=10) "Inlet pressure of the laminar pipes"
    annotation (Placement(transformation(extent={{-100,30},{-80,50}})));
  Modelica.Blocks.Sources.Ramp p_turb(height=-2*dp_max_turb, offset=p_out + dp_max_turb,
    duration=20, startTime=10) "Inlet pressure of the turbulent pipes"
    annotation (Placement(transformation(extent={{-100,-70},{-80,-50}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={
    (lam2.port_a.m_flow - m_laminar(dp_lam, lam2.mediums[1].state, D, length, crossArea))/m_max_lam,
    (lam5.port_a.m_flow - m_laminar(dp_lam, lam5.mediums[1].state, D, length, crossArea))/m_max_lam,
    (lam10.port_a.m_flow - m_laminar(dp_lam, lam10.mediums[1].state, D, length, crossArea))/m_max_lam,
    (lam5_mean.port_a.m_flow - m_laminar(dp_lam, lam5_mean.mediums[1].state, D, length, crossArea))/m_max_lam,
    noEvent(if abs(dp_turb) > dp_band then (dp_turb5 - dp_turb)/dp_max_turb else 0),
    (dp_turb10_mean - dp_turb)/dp_max_turb})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
protected
  function m_laminar "Hagen-Poiseuille flow through the whole pipe"
    input SI.PressureDifference dp;
    input Medium.ThermodynamicState state "State that gives the density and viscosity";
    input SI.Diameter D;
    input SI.Length length;
    input SI.Area crossArea;
    output SI.MassFlowRate m_flow;
  algorithm
    m_flow := dp*Medium.density(state)*crossArea*D^2/(32*Medium.dynamicViscosity(state)*length);
  end m_laminar;
  function dp_turbulent "Blasius friction and a constant loss K over the whole pipe"
    input SI.MassFlowRate m_flow;
    input Medium.ThermodynamicState state "State that gives the density and viscosity";
    input SI.Diameter D;
    input SI.Length length;
    input SI.Area crossArea;
    input Real K "Constant loss coefficient";
    output SI.PressureDifference dp;
  protected
    SI.ReynoldsNumber Re = D*abs(m_flow)/(crossArea*Medium.dynamicViscosity(state));
  algorithm
    dp := if Re > 0 then (K + 0.316*Re^(-0.25)*length/D)*m_flow*abs(m_flow)/(2*Medium.density(state)*crossArea^2) else 0;
  end dp_turbulent;
equation
  connect(p_lam.y, inletLam.p_in);
  connect(p_turb.y, inletTurb.p_in);
  connect(inletLam.ports[1], lam2.port_a);
  connect(lam2.port_b, outlet.ports[1]);
  connect(inletLam.ports[2], lam5.port_a);
  connect(lam5.port_b, outlet.ports[2]);
  connect(inletLam.ports[3], lam10.port_a);
  connect(lam10.port_b, outlet.ports[3]);
  connect(inletLam.ports[4], lam5_mean.port_a);
  connect(lam5_mean.port_b, outlet.ports[4]);
  connect(inletTurb.ports[1], turb5.port_a);
  connect(turb5.port_b, outlet.ports[5]);
  connect(inletTurb.ports[2], turb10_mean.port_a);
  connect(turb10_mean.port_b, outlet.ports[6]);
  annotation (experiment(StopTime=40, __Dymola_NumberOfIntervals=1000, Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: <code>TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_ReynoldsRelation_NumStable</code>
with steady momentum (<code>from_dp = true</code>: flow from the pressure difference) in horizontal water pipes whose
pressure difference reverses, with upstream properties (2, 5 and 10 volumes) and mean properties
(<code>useUpstreamScheme = false</code>). Validated: the laminar pipes against Hagen-Poiseuille flow, the turbulent
pipes against the Blasius friction factor plus a constant loss, both computed in the test.</p>
</html>"));
end ReynoldsRelation_Pipe;
