within TRANSFORMTest.Fluid.ClosureRelations;
model WallHeat_ZeroFlow "Heat flow with an added resistance, and Gnielinski's correlation, while the flow stops and turns"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Air.SimpleAir;
  package HM = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
  parameter SI.Temperature T=300;
  parameter SI.Length D=0.03;
  parameter SI.Length length=2;
  parameter Medium.ThermodynamicState state=Medium.setState_pTX(1e5, T, Medium.X_default);
  SI.Velocity v=if time < 1 then 25*(1 - time) elseif time < 2 then 0 else -25*(time - 2) "Forward, at rest, backward";
  HM.Nus_DittusBoelter_Simple dittusBoelter(
    redeclare package Medium = Medium,
    R_add=0.3,
    states={state},
    vs={v},
    dimensions={D},
    crossAreas={0.25*Modelica.Constants.pi*D^2},
    dlengths={length},
    roughnesses={1e-5},
    surfaceAreas=[Modelica.Constants.pi*D*length],
    Ts_start={T}) annotation (Placement(transformation(extent={{-40,20},{-20,40}})));
  HM.Nus_SinglePhase_2Region_modelBased gnielinski(
    redeclare package Medium = Medium,
    redeclare model Nus_region2 = HM.BaseClasses.SinglePhase.Nu_Gnielinski,
    R_add=0.1,
    states={state},
    vs={v},
    dimensions={D},
    crossAreas={0.25*Modelica.Constants.pi*D^2},
    dlengths={length},
    roughnesses={1e-5},
    surfaceAreas=[Modelica.Constants.pi*D*length],
    Ts_start={T}) annotation (Placement(transformation(extent={{-40,-40},{-20,-20}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall[2](each T=T + 40) annotation (Placement(transformation(extent={{20,-10},{40,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={dittusBoelter.Q_flows[1, 1],gnielinski.Q_flows[1, 1],gnielinski.Nus[1, 1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(wall[1].port, dittusBoelter.heatPorts[1, 1]) annotation (Line(points={{40,0},{0,0},{0,30},{-20,30}}, color={191,0,0}));
  connect(wall[2].port, gnielinski.heatPorts[1, 1]) annotation (Line(points={{40,0},{0,0},{0,-30},{-20,-30}}, color={191,0,0}));
  annotation (experiment(StopTime=3, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>R_add</code> and for <code>Nu_Gnielinski</code>: air in a pipe of 30 mm x 2 m with a wall 40 K hotter, 25 m/s
forward, at rest from 1 to 2 s, then 25 m/s backward.</p>
<p>x[1]: heat flow with <code>Nus_DittusBoelter_Simple</code> and an added resistance of 0.3 K/W; zero at rest. x[2]: heat flow with Gnielinski's
correlation and 0.1 K/W. x[3]: its Nusselt number; at rest the constant value of laminar flow.</p>
<p>Status: validated (reference: the two correlations and the two resistances in series, by hand).</p>
</html>"));
end WallHeat_ZeroFlow;
