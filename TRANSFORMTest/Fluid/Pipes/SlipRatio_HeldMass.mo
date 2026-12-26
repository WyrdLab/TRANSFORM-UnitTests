within TRANSFORMTest.Fluid.Pipes;
model SlipRatio_HeldMass "Mass and energy held in boiling pipes whose steam moves faster than the water"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  package Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D;
  package Heat = TRANSFORM.Fluid.ClosureRelations.InternalVolumeHeatGeneration.Models.DistributedVolume_1D;
  package Loss = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D;
  model Slip2 = TRANSFORM.Fluid.ClosureRelations.VoidFraction.Homogeneous_wSlipVelocity (S=2);
  // The slip ratio rises from 1 to 1.8
  model SlipVar = TRANSFORM.Fluid.ClosureRelations.VoidFraction.Homogeneous_wSlipVelocity (S=1 + 0.8*min(1, time/20));
  parameter SI.MassFlowRate m_flow=2 "Inlet flow";
  parameter SI.SpecificEnthalpy h_in=1.25e6 "Inlet enthalpy, slightly subcooled";
  SI.Power Q=4e4*(1 + min(1, time/10)) "Heat of each volume";
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe(
    redeclare package Medium = Medium, use_slipMass=true, calc_Wb=false,
    redeclare model Geometry = Geometry.StraightPipe (dimension=0.05, length=4, nV=4),
    redeclare model FlowModel = Loss.TwoPhase_Developed_2Region_NumStable (redeclare model VoidFraction = Slip2),
    redeclare model InternalHeatGen = Heat.GenericHeatGeneration (Q_gens=fill(Q, 4)),
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    p_a_start=70e5, p_b_start=70e5, use_Ts_start=false, h_a_start=1.27e6, h_b_start=1.35e6, m_flow_a_start=m_flow)
    annotation (Placement(transformation(extent={{-10,30},{10,50}})));
  TRANSFORM.Fluid.Pipes.GenericPipe lumped(
    redeclare package Medium = Medium, use_slipMass=true, useLumpedPressure=true,
    redeclare model Geometry = Geometry.StraightPipe (dimension=0.05, length=4, nV=4),
    redeclare model FlowModel = Loss.TwoPhase_Developed_2Region_NumStable (redeclare model VoidFraction = SlipVar),
    redeclare model InternalHeatGen = Heat.GenericHeatGeneration (Q_gens=fill(Q, 4)),
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial, massDynamics=Modelica.Fluid.Types.Dynamics.DynamicFreeInitial,
    p_a_start=70e5, p_b_start=70e5, use_Ts_start=false, h_a_start=1.27e6, h_b_start=1.35e6, m_flow_a_start=m_flow)
    annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h source[2](redeclare each package Medium = Medium, each m_flow=m_flow, each h=h_in, each nPorts=1)
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph sink[2](redeclare each package Medium = Medium, each p=70e5, each h=1.4e6, each nPorts=1)
    annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  SI.Mass M[2]={sum(pipe.ms),sum(lumped.ms)} "Mass held";
  SI.Energy U[2]={sum(pipe.Us),sum(lumped.Us)} "Energy held";
  SI.Mass M_in[2](each min=-Modelica.Constants.inf, each start=0, each fixed=true) "Mass that entered less that left";
  SI.Energy U_in[2](each start=0, each fixed=true, each nominal=1e6) "Energy that entered less that left";
  parameter SI.Mass M_0[2](each fixed=false);
  parameter SI.Energy U_0[2](each fixed=false);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={M[1],U[1]/1e6,M_0[2] + M_in[2] - M[2] + 1,(U_0[2] + U_in[2] - U[2])/1e6 + 1,M_0[1] + M_in[1] - M[1] + 1,M[2]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
initial equation
  M_0 = M;
  U_0 = U;
equation
  der(M_in) = {pipe.port_a.m_flow + pipe.port_b.m_flow,lumped.port_a.m_flow + lumped.port_b.m_flow};
  der(U_in) = {pipe.port_a.m_flow*h_in + pipe.port_b.m_flow*actualStream(pipe.port_b.h_outflow) + 4*Q,
    lumped.port_a.m_flow*h_in + lumped.port_b.m_flow*actualStream(lumped.port_b.h_outflow) + 4*Q + sum(lumped.Wb_flows)};
  connect(source[1].ports[1], pipe.port_a) annotation (Line(points={{-40,0},{-26,0},{-26,40},{-10,40}}, color={0,127,255}));
  connect(pipe.port_b, sink[1].ports[1]) annotation (Line(points={{10,40},{26,40},{26,0},{40,0}}, color={0,127,255}));
  connect(source[2].ports[1], lumped.port_a) annotation (Line(points={{-40,0},{-26,0},{-26,-40},{-10,-40}}, color={0,127,255}));
  connect(lumped.port_b, sink[2].ports[1]) annotation (Line(points={{10,-40},{26,-40},{26,0},{40,0}}, color={0,127,255}));
  annotation (experiment(StopTime=60, Interval=0.5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>use_slipMass = true</code>: water at 70 bar boils in two pipes, one with a slip ratio of 2, one with a slip ratio that rises from 1 to 1.8 and one pressure.</p>
<p>x[1], x[2]: mass and energy (MJ) held in the first pipe. x[3], x[4]: 1 plus the error of the mass (kg) and energy (MJ) balance of the second pipe over the whole transient.
x[5]: 1 plus the error of the mass balance of the first pipe. x[6]: mass held in the second pipe.</p>
<p>Status: validated (reference: energy balance of each volume, void fraction from the slip ratio and saturated water and steam of IAPWS-IF97, calculated outside Modelica, at the end; the
balances hold at any time).</p>
</html>"));
end SlipRatio_HeldMass;
