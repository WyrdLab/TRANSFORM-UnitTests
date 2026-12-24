within TRANSFORMTest.Fluid.ClosureRelations;
model TubeBank_Grimison "Coefficient of tube banks in cross flow: dimension of the geometry, pitches outside the tables, reversed flow"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Air.SimpleAir;
  parameter SI.Temperature T=300;
  parameter SI.Length D=0.02 "Outer diameter of the tubes";
  parameter Medium.ThermodynamicState state=Medium.setState_pTX(1e5, T, Medium.X_default);
  SI.Velocity v=8 - 16*time "Forward, then backward";
  TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.FlowAcrossTubeBundles_Grimison bank[5](
    redeclare each package Medium = Medium,
    each states={state},
    each vs={v},
    dimensions={{0.05},{0.03},{0.02},{0.05},{0.05}},
    each crossAreas={0.1},
    each surfaceAreas=[0.5],
    each dlengths={1},
    each roughnesses={1e-5},
    each Ts_start={T},
    each D=D,
    S_T={1.6*D,5*D,2*D,4*D,2*D},
    S_L={1.4*D,5*D,2*D,0.55*D,D},
    nRows={12,12,4,12,12},
    tubesAligned={false,true,true,false,true}) "Staggered, aligned and wide, aligned with 4 rows, staggered and flat, aligned and touching" annotation (Placement(transformation(extent={{-40,-10},{-20,10}})));
  TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D.FlowAcrossTubeBundles_Grimison bank_1D[3](
    redeclare each package Medium = Medium,
    each states={state},
    each vs={v},
    each dimensions={0.05},
    each crossAreas={0.1},
    each surfaceAreas={0.5},
    each dlengths={1},
    each roughnesses={1e-5},
    each Ts_start={T},
    each D=D,
    S_T={1.6*D,4*D,5*D},
    S_L={1.4*D,0.55*D,5*D},
    each nRows=12,
    tubesAligned={false,false,true}) "Model with one surface" annotation (Placement(transformation(extent={{-40,-50},{-20,-30}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall[5](each T=T + 20) annotation (Placement(transformation(extent={{20,-10},{40,10}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall_1D[3](each T=T + 20) annotation (Placement(transformation(extent={{20,-50},{40,-30}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={bank[1].alphas[1, 1],bank[2].alphas[1, 1],bank[3].alphas[1, 1],bank[4].alphas[1, 1],bank_1D[1].alphas[1],bank_1D[2].alphas[1],bank_1D[3].alphas[1],bank[5].alphas[1, 1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(wall.port, bank.heatPorts[1, 1]) annotation (Line(points={{40,0},{-20,0}}, color={191,0,0}));
  connect(wall_1D.port, bank_1D.heatPorts[1]) annotation (Line(points={{40,-40},{-20,-40}}, color={191,0,0}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>FlowAcrossTubeBundles_Grimison</code> of <code>DistributedPipe_1D_MultiTransferSurface</code> and
<code>DistributedPipe_1D</code>: air at 300 K across tubes of 20 mm, 8 m/s forward to 8 m/s backward. The characteristic dimension of the geometry
differs from the tube diameter, and three banks have pitches outside the tables of the correlation.</p>
<p>x[1] to x[4]: coefficient for (transverse pitch, longitudinal pitch) in tube diameters of (1.6, 1.4) staggered, (5, 5) aligned,
(2, 2) aligned with 4 rows, and (4, 0.55) staggered. x[5] to x[7]: the first, the last and the second of them with the
other model. x[8]: (2, 1) aligned, the default longitudinal pitch, at which the tubes touch.</p>
<p>Status: validated (reference: Grimison's correlation by hand, with the value at the edge of its tables).</p>
</html>"));
end TubeBank_Grimison;
