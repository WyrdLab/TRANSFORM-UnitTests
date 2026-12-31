within TRANSFORMTest.Fluid.ClosureRelations;
model TubeBank_StartAtRest "Water and air at rest between the hot tubes of a bank, then with flow"
  extends TRANSFORM.Icons.Example;
  package Water = Modelica.Media.Water.StandardWater;
  package Air = Modelica.Media.Air.DryAirNasa;
  parameter SI.Temperature T_in=300;
  parameter SI.Length D=0.026 "Tube diameter";
  Real share=min(1, max(0, (time - 20)/20)) "Share of the full flow";
  SI.ReynoldsNumber Re=2*time - 100 "Reynolds number in front of a bank, for the functions alone";
  SI.NusseltNumber Nu_plain=TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.ExternalFlow.Nu_Grimison_FlowAcrossTubeBanks(Re=Re, Pr=1, D=D, S_T=1.5*D, S_L=1.5*D);
  SI.NusseltNumber Nu_finned=TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.ExternalFlow.Nu_BriggsYoung_FlowAcrossFinnedTubeBanks(Re=Re, Pr=1, D=D, D_fin=0.05, th_fin=0.0004, pitch_fin=0.003, S_T=0.06, S_L=0.052);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T inlet_water(redeclare package Medium = Water, use_m_flow_in=true, T=T_in, nPorts=1) annotation (Placement(transformation(extent={{-60,20},{-40,40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T inlet_air(redeclare package Medium = Air, use_m_flow_in=true, T=T_in, nPorts=1) annotation (Placement(transformation(extent={{-60,-40},{-40,-20}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface water(
    redeclare package Medium = Water,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (dimension=0.05, length=3, nV=3, surfaceArea={1}),
    redeclare model HeatTransfer = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.FlowAcrossTubeBundles_Grimison (D=D, S_T=1.5*D, S_L=1.5*D),
    use_HeatTransfer=true,
    p_a_start=2e5,
    T_a_start=T_in,
    m_flow_a_start=0) annotation (Placement(transformation(extent={{-10,20},{10,40}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface air(
    redeclare package Medium = Air,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (dimension=0.05, length=3, nV=3, surfaceArea={0.2}),
    redeclare model HeatTransfer = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.FlowAcrossFinnedTubeBundles_BriggsYoung (D=D, D_fin=0.05, th_fin=0.0004, pitch_fin=0.003, S_T=0.06, S_L=0.052, lambda_fin=200),
    use_HeatTransfer=true,
    p_a_start=2e5,
    T_a_start=T_in,
    m_flow_a_start=0) annotation (Placement(transformation(extent={{-10,-40},{10,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet_water(redeclare package Medium = Water, p=2e5, T=T_in, nPorts=1) annotation (Placement(transformation(extent={{60,20},{40,40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet_air(redeclare package Medium = Air, p=2e5, T=T_in, nPorts=1) annotation (Placement(transformation(extent={{60,-40},{40,-20}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall_water[3](each T=360) annotation (Placement(transformation(extent={{-40,50},{-20,70}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall_air[3](each T=360) annotation (Placement(transformation(extent={{-40,-10},{-20,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={water.heatTransfer.alphas[1, 1]*D/water.heatTransfer.mediaProps[1].lambda/water.heatTransfer.Prs[1]^(1/3),
        air.heatTransfer.alphas_fin[1]*D/air.heatTransfer.mediaProps[1].lambda/air.heatTransfer.Prs[1]^(1/3),
        water.mediums[3].T, air.mediums[3].T, Nu_plain, Nu_finned}) annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  inlet_water.m_flow_in = share;
  inlet_air.m_flow_in = 0.05*share;
  connect(inlet_water.ports[1], water.port_a) annotation (Line(points={{-40,30},{-10,30}}, color={0,127,255}));
  connect(water.port_b, outlet_water.ports[1]) annotation (Line(points={{10,30},{40,30}}, color={0,127,255}));
  connect(inlet_air.ports[1], air.port_a) annotation (Line(points={{-40,-30},{-10,-30}}, color={0,127,255}));
  connect(air.port_b, outlet_air.ports[1]) annotation (Line(points={{10,-30},{40,-30}}, color={0,127,255}));
  connect(wall_water.port, water.heatPorts[:, 1]) annotation (Line(points={{-20,60},{0,60},{0,35}}, color={191,0,0}));
  connect(wall_air.port, air.heatPorts[:, 1]) annotation (Line(points={{-20,0},{0,0},{0,-25}}, color={191,0,0}));
  annotation (experiment(StopTime=100, __Dymola_NumberOfIntervals=100, Tolerance=1e-06, __Dymola_Algorithm="Dassl"), Documentation(info="<html>
<p>Validation test for <code>Nu_BriggsYoung_FlowAcrossFinnedTubeBanks</code> and the pipe model <code>FlowAcrossTubeBundles_Grimison</code> near zero flow. Water flows across
plain tubes and air across finned ones, both at 60 K below the tube wall. Both are at rest for 20 s, where the fluid that expands is the only flow, then the flow rises to its full
value in 20 s. With an infinite slope of the correlations at zero flow the run needs so many steps that it does not come to its end.</p>
<p>x[1], x[2]: <code>alpha*D/(lambda*Pr^(1/3))</code> in the first volume of water and of air, where the first instant is a fluid at rest. x[3], x[4]: temperature at the outlet of water
and of air. x[5], x[6]: the functions alone for plain and finned tubes, with a Reynolds number in front of the bank from -100 to 100.</p>
<p>Status: validated (reference: at rest the correlations at a Reynolds number of 50 in the narrowest gap; with full flow the balances of the three volumes, solved outside Modelica).</p>
</html>"));
end TubeBank_StartAtRest;
