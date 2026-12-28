within TRANSFORMTest.Fluid.ClosureRelations;
model Dryout_OwnCoefficient "Region models of a boiling pipe with a coefficient after dryout of your own"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  package HM = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
  package HS = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D;
  Real x=0.05 + time "Thermodynamic quality";
  function mixture "State at a pressure and a quality"
    input SI.Pressure p;
    input Real x;
    output Medium.ThermodynamicState state;
  protected
    Medium.SaturationProperties sat=Medium.setSat_p(p);
  algorithm
    state := Medium.setState_ph(p, (1 - x)*Medium.bubbleEnthalpy(sat) + x*Medium.dewEnthalpy(sat));
  end mixture;
  // Pressures 70, 10, 1 and 155 bar, with the same quality
  parameter SI.Pressure p[4]={70e5,10e5,1e5,155e5};
  parameter Real G[4](each unit="kg/(m2.s)")={1200,400,300,2500} "Mass flux";
  parameter SI.Length D[4]={0.012,0.02,0.008,0.009};
  Medium.ThermodynamicState state[4]={mixture(p[i], x) for i in 1:4};
  SI.Temperature T[4]={Medium.temperature(state[i]) for i in 1:4};
  model Three "Coefficient of saturated vapor after dryout"
    extends HM.Alphas_TwoPhase_3Region(alphas_PostCHF=alpha_SinglePhaseVapor);
  end Three;
  model Four "Four regions with the formula of Groeneveld after dryout"
    extends HM.Alphas_TwoPhase_4Region(alphas_PostCHF={{TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.PostCHF.alpha_Groeneveld(
      dimensions[i], crossAreas[i], m_flows[i], mediaProps[i].x_abs, mediaProps[i].mu_vsat, mediaProps[i].rho_lsat, mediaProps[i].rho_vsat, mediaProps[i].lambda_vsat,
      Medium.prandtlNumber(Medium.setState_pT(mediaProps[i].p, min(1073, max(mediaProps[i].sat.Tsat + 2, Ts_wall[i, j]))))) for j in 1:nSurfaces} for i in 1:nHT});
  end Four;
  model Five "Coefficient of saturated vapor after dryout"
    extends HM.Alphas_TwoPhase_5Region(alphas_PostCHF=alpha_SinglePhase_Vapor);
  end Five;
  model ThreeSingle "Coefficient of saturated vapor after dryout"
    extends HS.Alphas_TwoPhase_3Region(alphas_PostCHF=alpha_SinglePhaseVapor);
  end ThreeSingle;
  model FiveSingle "Coefficient of saturated vapor after dryout"
    extends HS.Alphas_TwoPhase_5Region(alphas_PostCHF=alpha_SinglePhase_Vapor);
  end FiveSingle;
  Three three(
    redeclare package Medium = Medium,
    nSurfaces=2,
    x_low=0,
    states={state[1]},
    vs={G[1]/Medium.density(state[1])},
    dimensions={D[1]},
    crossAreas={0.25*Modelica.Constants.pi*D[1]^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas=[0.01,0.01],
    Ts_start={560}) "One wall 40 K hotter, one 20 K colder than the fluid" annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
  Four four(
    redeclare package Medium = Medium,
    x_low=0,
    states={state[1]},
    vs={G[1]/Medium.density(state[1])},
    dimensions={D[1]},
    crossAreas={0.25*Modelica.Constants.pi*D[1]^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas=[0.01],
    Ts_start={560}) "Wall 200 K hotter" annotation (Placement(transformation(extent={{-60,10},{-40,30}})));
  Five five(
    redeclare package Medium = Medium,
    x_low=0,
    states={state[2]},
    vs={-G[2]/Medium.density(state[2])},
    dimensions={D[2]},
    crossAreas={0.25*Modelica.Constants.pi*D[2]^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas=[0.01],
    Ts_start={450}) "Reversed flow, wall 30 K hotter" annotation (Placement(transformation(extent={{-60,-20},{-40,0}})));
  ThreeSingle three_single(
    redeclare package Medium = Medium,
    x_low=0,
    states={state[3]},
    vs={G[3]/Medium.density(state[3])},
    dimensions={D[3]},
    crossAreas={0.25*Modelica.Constants.pi*D[3]^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas={0.01},
    Ts_start={370}) "Model with one surface, wall 15 K hotter" annotation (Placement(transformation(extent={{-60,-50},{-40,-30}})));
  FiveSingle five_single(
    redeclare package Medium = Medium,
    x_low=0,
    states={state[4]},
    vs={G[4]/Medium.density(state[4])},
    dimensions={D[4]},
    crossAreas={0.25*Modelica.Constants.pi*D[4]^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas={0.01},
    Ts_start={615}) "Model with one surface, wall 10 K hotter" annotation (Placement(transformation(extent={{-60,-80},{-40,-60}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall[6](each use_port=true) annotation (Placement(transformation(extent={{20,-10},{0,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={three.alphas[1, 1],three.alphas[1, 2],four.alphas[1, 1],five.alphas[1, 1],three_single.alphas[1],five_single.alphas[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  wall.T_ext = {T[1] + 40,T[1] - 20,T[1] + 200,T[2] + 30,T[3] + 15,T[4] + 10};
  connect(wall[1:2].port, three.heatPorts[1, :]) annotation (Line(points={{0,0},{-20,0},{-20,50},{-40,50}}, color={191,0,0}));
  connect(wall[3].port, four.heatPorts[1, 1]) annotation (Line(points={{0,0},{-20,0},{-20,20},{-40,20}}, color={191,0,0}));
  connect(wall[4].port, five.heatPorts[1, 1]) annotation (Line(points={{0,0},{-20,0},{-20,-10},{-40,-10}}, color={191,0,0}));
  connect(wall[5].port, three_single.heatPorts[1]) annotation (Line(points={{0,0},{-20,0},{-20,-40},{-40,-40}}, color={191,0,0}));
  connect(wall[6].port, five_single.heatPorts[1]) annotation (Line(points={{0,0},{-20,0},{-20,-70},{-40,-70}}, color={191,0,0}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>alphas_PostCHF</code> as an input of the region models, while the quality of water rises from 0.05 to 1.05. The models with three and five regions get the
coefficient of saturated vapor at the velocity of the mixture after dryout, that with four regions the formula of Groeneveld.</p>
<p>x[1], x[2]: 70 bar and 1200 kg/(m2.s), three regions, with a wall 40 K above and 20 K below the fluid. x[3]: the same fluid, four regions, wall 200 K above it. x[4]: 10 bar,
reversed flow, five regions. x[5], x[6]: the models with one surface at 1 and 155 bar.</p>
<p>Status: validated (reference: the correlations of Chen, Kon'kov, Dittus and Boelter, and Groeneveld and their joins written out outside Modelica with the steam properties of CoolProp).</p>
</html>"));
end Dryout_OwnCoefficient;
