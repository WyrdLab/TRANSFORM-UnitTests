within TRANSFORMTest.Fluid.ClosureRelations;
model TwoPhaseFriction_Homogeneous
  "Friction of boiling water and steam: homogeneous model, from liquid to superheated steam"
  extends TRANSFORM.Icons.Example;
  import F = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.TwoPhase.LaminarTurbulent_MSLDetailed;
  import TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.Utilities.homogeneousViscosity;
  package Medium = Modelica.Media.Water.StandardWater;
  parameter SI.Length D=0.012 "Pipe diameter";
  parameter SI.Area A=Modelica.Constants.pi*D^2/4 "Flow area";
  parameter SI.MassFlowRate m_flow=1000*A "Mass flow rate, 1000 kg/(m2.s)";
  // functions, with fixed properties (water near 70 bar)
  parameter SI.Density rho_l=740 "Liquid density";
  parameter SI.Density rho_v=36.5 "Vapor density";
  parameter SI.DynamicViscosity mu_l=9.1e-5 "Liquid viscosity";
  parameter SI.DynamicViscosity mu_v=1.9e-5 "Vapor viscosity";
  Real x=time "Quality at port_a";
  SI.Density rho=1/(x/rho_v + (1 - x)/rho_l) "Mixture density";
  SI.DynamicViscosity mu=homogeneousViscosity(
      x,
      mu_l,
      mu_v,
      noEvent(if x < 0.5 then mu_l else mu_v)) "Mixture viscosity";
  Real x_b=1 - time "Quality at port_b, upstream of the reversed flow";
  SI.Density rho_b=1/(x_b/rho_v + (1 - x_b)/rho_l) "Mixture density at port_b";
  SI.DynamicViscosity mu_b=homogeneousViscosity(
      x_b,
      mu_l,
      mu_v,
      noEvent(if x_b < 0.5 then mu_l else mu_v)) "Mixture viscosity at port_b";
  F.dp_IN_con con(
    length=1,
    diameter_a=D,
    diameter_b=D,
    crossArea_a=A,
    crossArea_b=A,
    roughness_a=2.5e-5,
    roughness_b=2.5e-5,
    Re_turbulent=4000);
  F.dp_IN_var var(
    rho_a=rho,
    rho_b=rho_b,
    rho_lsat_a=rho_l,
    rho_lsat_b=rho_l,
    rho_vsat_a=rho_v,
    rho_vsat_b=rho_v,
    mu_a=mu,
    mu_b=mu_b,
    mu_lsat_a=mu_l,
    mu_lsat_b=mu_l,
    mu_vsat_a=mu_v,
    mu_vsat_b=mu_v,
    x_abs_a=x,
    x_abs_b=x_b);
  SI.PressureDifference dps[4]={F.dp_DP(con, var, m_flow, 1e-6),F.dp_DP(con, var, -m_flow, 1e-6),
      F.dp_DP_staticHead(con, var, m_flow, 1e-6, 0),F.dp_DP_staticHead(con, var, -m_flow, 1e-6, 0)}
    "Pressure drop from the flow rate, forward and reversed, without and with static head form";
  SI.MassFlowRate m_flows[4]={F.dp_MFLOW(con, var, 1e4, 1e-3),F.dp_MFLOW(con, var, -1e4, 1e-3),
      F.dp_MFLOW_staticHead(con, var, 1e4, 1e-3, 0),F.dp_MFLOW_staticHead(con, var, -1e4, 1e-3, 0)}
    "Flow rate at 10 kPa, in the same order";
  // the flow model in a pipe at 70 bar; its inlet enthalpy sets the state
  model Pipe
    parameter SI.SpecificEnthalpy h=1e6;
    parameter Boolean upstream=true "= false for mean properties and pressure drop from flow";
    TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h source(
      redeclare package Medium = Medium,
      m_flow=m_flow,
      h=h,
      nPorts=1);
    TRANSFORM.Fluid.BoundaryConditions.Boundary_ph sink(
      redeclare package Medium = Medium,
      p=70e5,
      h=h,
      nPorts=1);
    parameter SI.MassFlowRate m_flow=0.1;
    TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe(
      redeclare package Medium = Medium,
      redeclare model FlowModel =
          TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.TwoPhase_Developed_2Region_NumStable_alternate (
            useUpstreamScheme=upstream, from_dp=upstream),
      redeclare model Geometry =
          TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
            dimension=0.012,
            length=1,
            nV=3),
      p_a_start=70e5,
      p_b_start=70e5,
      use_Ts_start=false,
      h_a_start=h,
      h_b_start=h,
      m_flow_a_start=m_flow,
      exposeState_a=true,
      exposeState_b=false);
    SI.PressureDifference dp=pipe.port_a.p - pipe.port_b.p;
  equation
    connect(source.ports[1], pipe.port_a);
    connect(pipe.port_b, sink.ports[1]);
  end Pipe;
  Pipe boiling(h=1.85e6, m_flow=-m_flow) "Quality near 0.4, reversed flow";
  Pipe steam(h=3.0e6, m_flow=m_flow, upstream=false) "Superheated steam";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=10, x=cat(
        1,
        dps,
        m_flows,
        {boiling.dp,steam.dp}))
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the two-phase friction functions <code>LaminarTurbulent_MSLDetailed</code>, for
<code>homogeneousViscosity</code> and for the flow model <code>TwoPhase_Developed_2Region_NumStable_alternate</code>, at 1000 kg/(m2.s) in a
12 mm pipe.</p>
<p>x[1] to x[4]: pressure drop per meter of <code>dp_DP</code> forward and reversed and of <code>dp_DP_staticHead</code> forward and reversed,
for a quality of 0 to 1 (1 to 0 for the reversed flow). x[5] to x[8]: flow rate at 10 kPa per meter of <code>dp_MFLOW</code> and
<code>dp_MFLOW_staticHead</code> in the same order. x[9], x[10]: pressure drop of a pipe of 1 m at 70 bar with boiling water in reversed
flow and with superheated steam and mean properties.</p>
<p>Status: validated (reference: friction with the density and viscosity of the homogeneous mixture and the Swamee-Jain and Colebrook-White
equations, written out outside Modelica; for x[9] and x[10] with the water properties of CoolProp).</p>
</html>"));
end TwoPhaseFriction_Homogeneous;
