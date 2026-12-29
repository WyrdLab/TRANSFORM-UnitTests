within TRANSFORMTest.Fluid.ClosureRelations;
model Dryout_Limits "Region models after dryout: water near saturation above 165 bar, highest wall temperature, laminar vapor, hot wall at high pressure"
  extends TRANSFORM.Icons.Example;
  package Medium = TRANSFORM.Media.Fluids.Water.Water_ph;
  package HM = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
  package HS = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D;
  Real x=0.7 + 0.18*time "Thermodynamic quality";
  function mixture "State at a pressure and a quality"
    input SI.Pressure p;
    input Real x;
    output Medium.ThermodynamicState state;
  protected
    Medium.SaturationProperties sat=Medium.setSat_p(p);
  algorithm
    state := Medium.setState_ph(p, (1 - x)*Medium.bubbleEnthalpy(sat) + x*Medium.dewEnthalpy(sat));
  end mixture;
  // At the first pressure Modelica.Media.Water.StandardWater finds no density 1 K above saturation, where the coefficient after dryout is taken for the second wall
  parameter SI.Pressure p[3]={16747150,70e5,155e5};
  parameter SI.Length D=0.01;
  Medium.ThermodynamicState state[3]={mixture(p[i], x) for i in 1:3};
  SI.Temperature T[3]={Medium.temperature(state[i]) for i in 1:3};
  HM.Alphas_TwoPhase_3Region cold(
    redeclare package Medium = Medium,
    nSurfaces=2,
    states={state[1]},
    vs={1000/Medium.density(state[1])},
    dimensions={D},
    crossAreas={0.25*Modelica.Constants.pi*D^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas=[0.01,0.01],
    Ts_start={620}) "One wall 20 K colder than the fluid, one 10 mK hotter" annotation (Placement(transformation(extent={{-60,70},{-40,90}})));
  HM.Alphas_TwoPhase_3Region limited(
    redeclare package Medium = Medium,
    T_wall_max=800,
    states={state[2]},
    vs={1000/Medium.density(state[2])},
    dimensions={D},
    crossAreas={0.25*Modelica.Constants.pi*D^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas=[0.01],
    Ts_start={560}) "Wall at 1000 K, properties up to 800 K" annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
  HS.Alphas_TwoPhase_5Region limited_single(
    redeclare package Medium = Medium,
    T_wall_max=800,
    states={state[2]},
    vs={1000/Medium.density(state[2])},
    dimensions={D},
    crossAreas={0.25*Modelica.Constants.pi*D^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas={0.01},
    Ts_start={560}) "The same with one surface" annotation (Placement(transformation(extent={{-60,10},{-40,30}})));
  TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Alphas_TwoPhase_5Region limited_wall(
    redeclare package Medium = Medium,
    nHT=1,
    T_wall_max=800,
    states={state[2]},
    Ts_wall={1000},
    Ts_fluid={T[2]},
    vs={1000/Medium.density(state[2])},
    dimensions={D},
    crossAreas={0.25*Modelica.Constants.pi*D^2},
    dlengths={1},
    roughnesses={1e-5}) "The same at a wall without a pipe";
  HM.Alphas_TwoPhase_5Region slow(
    redeclare package Medium = Medium,
    x_CHF={0.4},
    states={state[2]},
    vs={8/Medium.density(state[2])},
    dimensions={D},
    crossAreas={0.25*Modelica.Constants.pi*D^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas=[0.01],
    Ts_start={560}) "Laminar vapor, wall 100 K hotter" annotation (Placement(transformation(extent={{-60,-20},{-40,0}})));
  HS.Alphas_TwoPhase_5Region slow_single(
    redeclare package Medium = Medium,
    x_CHF={0.4},
    states={state[2]},
    vs={8/Medium.density(state[2])},
    dimensions={D},
    crossAreas={0.25*Modelica.Constants.pi*D^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas={0.01},
    Ts_start={560}) "The same with one surface" annotation (Placement(transformation(extent={{-60,-50},{-40,-30}})));
  HS.Alphas_TwoPhase_5Region hot_single(
    redeclare package Medium = Medium,
    states={state[3]},
    vs={2500/Medium.density(state[3])},
    dimensions={D},
    crossAreas={0.25*Modelica.Constants.pi*D^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas={0.01},
    Ts_start={615}) "Wall 200 K hotter at 155 bar" annotation (Placement(transformation(extent={{-60,-80},{-40,-60}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall[7](each use_port=true) annotation (Placement(transformation(extent={{20,-10},{0,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={cold.alphas[1, 1],limited.alphas[1, 1],limited_single.alphas[1],limited_wall.alphas[1],slow.alphas[1, 1],slow_single.alphas[1],hot_single.alphas[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  wall.T_ext = {T[1] - 20,1000,1000,T[2] + 100,T[2] + 100,T[3] + 200,T[1] + 0.01};
  connect(wall[1].port, cold.heatPorts[1, 1]) annotation (Line(points={{0,0},{-20,0},{-20,80},{-40,80}}, color={191,0,0}));
  connect(wall[2].port, limited.heatPorts[1, 1]) annotation (Line(points={{0,0},{-20,0},{-20,50},{-40,50}}, color={191,0,0}));
  connect(wall[3].port, limited_single.heatPorts[1]) annotation (Line(points={{0,0},{-20,0},{-20,20},{-40,20}}, color={191,0,0}));
  connect(wall[4].port, slow.heatPorts[1, 1]) annotation (Line(points={{0,0},{-20,0},{-20,-10},{-40,-10}}, color={191,0,0}));
  connect(wall[5].port, slow_single.heatPorts[1]) annotation (Line(points={{0,0},{-20,0},{-20,-40},{-40,-40}}, color={191,0,0}));
  connect(wall[6].port, hot_single.heatPorts[1]) annotation (Line(points={{0,0},{-20,0},{-20,-70},{-40,-70}}, color={191,0,0}));
  connect(wall[7].port, cold.heatPorts[1, 2]) annotation (Line(points={{0,0},{-20,0},{-20,80},{-40,80}}, color={191,0,0}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the default coefficient after dryout in the region models, tube of 10 mm, while the quality of water rises from 0.7 to 0.88.</p>
<p>x[1]: 167.5 bar, 1000 kg/(m2.s), wall 20 K colder than the fluid, where condensation acts, and a second wall 10 mK above saturation. At this pressure <code>Modelica.Media.Water.StandardWater</code> would stop the run. x[2] to x[4]: 70 bar, 1000 kg/(m2.s), wall
at 1000 K with <code>T_wall_max</code> = 800 K, in a model with several surfaces, in one with a single surface and at a wall without a pipe. x[5], x[6]: 70 bar, 8 kg/(m2.s), where laminar vapor gives the larger
coefficient. x[7]: 155 bar, 2500 kg/(m2.s), wall 200 K hotter than the fluid.</p>
<p>Status: validated (reference: the correlations of Chen, Kon'kov, Shah, and Groeneveld and Delorme and their joins written out outside Modelica with the steam properties of CoolProp; x[5], x[6] a Nusselt number of 4.36 by hand).</p>
</html>"));
end Dryout_Limits;
