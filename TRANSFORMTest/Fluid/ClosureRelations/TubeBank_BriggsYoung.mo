within TRANSFORMTest.Fluid.ClosureRelations;
model TubeBank_BriggsYoung "Coefficient of finned tube banks in cross flow: narrowest gap in the row and on the diagonal, reversed flow"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Air.SimpleAir;
  parameter SI.Temperature T=310;
  parameter Medium.ThermodynamicState state=Medium.setState_pTX(1.2e5, T, Medium.X_default);
  SI.Velocity v=4 - 7*time "Forward, then backward";
  TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.FlowAcrossFinnedTubeBundles_BriggsYoung bank[2](
    redeclare each package Medium = Medium,
    each states={state},
    each vs={v},
    dimensions={{0.5},{0.03}},
    each crossAreas={0.1},
    each surfaceAreas=[0.5],
    each dlengths={1},
    each roughnesses={1e-5},
    each Ts_start={T},
    D={0.0254,0.020},
    D_fin={0.0572,0.044},
    th_fin={0.0004,0.0006},
    pitch_fin={0.0023,0.0031},
    S_T={0.060,0.080},
    S_L={0.052,0.024},
    lambda_fin={200,45}) "Narrowest gap in the row, and on the diagonal" annotation (Placement(transformation(extent={{-40,-10},{-20,10}})));
  TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.FlowAcrossFinnedTubeBundles_BriggsYoung rest(
    redeclare package Medium = Medium,
    nHT=2,
    states=fill(state, 2),
    vs={0,2},
    dimensions=fill(0.5, 2),
    crossAreas=fill(0.1, 2),
    surfaceAreas=fill(0.5, 2, 1),
    dlengths=fill(1, 2),
    roughnesses=fill(1e-5, 2),
    Ts_start=fill(T, 2),
    D=0.0254,
    D_fin=0.0572,
    th_fin=0.0004,
    pitch_fin=0.0023,
    S_T=0.060,
    S_L=0.052,
    lambda_fin=200) "Two segments, the first with air at rest" annotation (Placement(transformation(extent={{-40,-50},{-20,-30}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall_rest[2](each T=T + 20) annotation (Placement(transformation(extent={{20,-50},{40,-30}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall[2](each T=T + 20) annotation (Placement(transformation(extent={{20,-10},{40,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={bank[1].alphas_fin[1],bank[1].alphas[1, 1],bank[1].Q_flows[1, 1],bank[2].alphas_fin[1],bank[2].alphas[1, 1],bank[2].Q_flows[1, 1],rest.alphas_fin[1],rest.alphas[2, 1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(wall.port, bank.heatPorts[1, 1]) annotation (Line(points={{40,0},{-20,0}}, color={191,0,0}));
  connect(wall_rest.port, rest.heatPorts[:, 1]) annotation (Line(points={{40,-40},{-20,-40}}, color={191,0,0}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>FlowAcrossFinnedTubeBundles_BriggsYoung</code>: air at 310 K across two staggered banks of finned tubes, 4 m/s forward to
3 m/s backward. In the first bank the narrowest gap is in the row, with thin fins that conduct well. In the second it is on the diagonal, with thicker fins
that conduct less. The third has the dimensions of the first and two segments, with air at rest and at 2 m/s.</p>
<p>x[1], x[4]: coefficient on the fins. x[2], x[5]: coefficient for the outside of the tubes without fins. x[3], x[6]: heat flow from a wall 20 K
warmer. x[7]: coefficient on the fins in air at rest, where the correlation is held at a Reynolds number of 50 in the narrowest gap. x[8]: coefficient for the outside of the tubes at 2 m/s.</p>
<p>Status: validated (reference: the correlation of Briggs and Young and the efficiency of a ring fin, calculated outside Modelica).</p>
</html>"));
end TubeBank_BriggsYoung;
