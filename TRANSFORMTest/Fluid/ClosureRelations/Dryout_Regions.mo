within TRANSFORMTest.Fluid.ClosureRelations;
model Dryout_Regions "Region models of a boiling pipe: end of boiling, coefficient after it, and a cooled wall"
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
  HM.Alphas_TwoPhase_3Region three(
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
  HM.Alphas_TwoPhase_4Region four(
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
  HM.Alphas_TwoPhase_5Region five(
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
  HS.Alphas_TwoPhase_3Region three_single(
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
  HS.Alphas_TwoPhase_5Region five_single(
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
  // Values after dryout against the look-up table for film boiling, 8 mm, wall 300 K above saturation
  parameter SI.Pressure p_t[3]={70e5,100e5,150e5};
  parameter Real G_t[3](each unit="kg/(m2.s)")={1000,2000,1500};
  parameter Real x_t[3]={0.85,0.8,0.8};
  parameter SI.CoefficientOfHeatTransfer alpha_table[3]={2770.8,6259,4758} "Table value";
  parameter Medium.ThermodynamicState state_t[3]={mixture(p_t[i], x_t[i]) for i in 1:3};
  HM.Alphas_TwoPhase_4Region dry[3](
    redeclare each package Medium = Medium,
    states={{state_t[i]} for i in 1:3},
    vs={{G_t[i]/Medium.density(state_t[i])} for i in 1:3},
    each dimensions={0.008},
    each crossAreas={0.25*Modelica.Constants.pi*0.008^2},
    each dlengths={1},
    each roughnesses={1e-5},
    each surfaceAreas=[0.01],
    each Ts_start={560}) annotation (Placement(transformation(extent={{-60,70},{-40,90}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall_t[3](T={Medium.saturationTemperature(p_t[i]) + 300 for i in 1:3})
    annotation (Placement(transformation(extent={{20,70},{0,90}})));
  // Condensation against the correlation of Shah: 10 bar, 300 kg/(m2.s), 20 mm, quality 0.7
  parameter Medium.ThermodynamicState state_c=mixture(10e5, 0.7);
  parameter SI.CoefficientOfHeatTransfer alpha_Shah=34342 "Value of the correlation";
  HM.Alphas_TwoPhase_5Region condensing(
    redeclare package Medium = Medium,
    states={state_c},
    vs={300/Medium.density(state_c)},
    dimensions={0.02},
    crossAreas={0.25*Modelica.Constants.pi*0.02^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas=[0.01],
    Ts_start={450}) annotation (Placement(transformation(extent={{40,40},{60,60}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall_c(T=Medium.saturationTemperature(10e5) - 15)
    annotation (Placement(transformation(extent={{100,40},{80,60}})));
  // The end of boiling at high quality, 70 bar
  parameter Real G_slow(unit="kg/(m2.s)")=100 "Mass flux for which the correlation gives a quality above 0.9";
  HM.Alphas_TwoPhase_3Region late(
    redeclare package Medium = Medium,
    x_low=0,
    states={state[1]},
    vs={G[1]/Medium.density(state[1])},
    dimensions={D[1]},
    crossAreas={0.25*Modelica.Constants.pi*D[1]^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas=[0.01],
    Ts_start={560},
    x_CHF={0.95}) "Dryout given at 0.95, wall 40 K hotter" annotation (Placement(transformation(extent={{40,10},{60,30}})));
  HM.Alphas_TwoPhase_3Region cold(
    redeclare package Medium = Medium,
    states={state[1]},
    vs={G[1]/Medium.density(state[1])},
    dimensions={D[1]},
    crossAreas={0.25*Modelica.Constants.pi*D[1]^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas=[0.01],
    Ts_start={560},
    dx_CHF=0.15) "Wide change, wall 20 K colder" annotation (Placement(transformation(extent={{40,-10},{60,10}})));
  HS.Alphas_TwoPhase_3Region cold_single(
    redeclare package Medium = Medium,
    states={state[1]},
    vs={G[1]/Medium.density(state[1])},
    dimensions={D[1]},
    crossAreas={0.25*Modelica.Constants.pi*D[1]^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas={0.01},
    Ts_start={560},
    dx_CHF=0.15) "Wide change, wall 20 K colder" annotation (Placement(transformation(extent={{40,-30},{60,-10}})));
  HS.Alphas_TwoPhase_5Region cold_single5(
    redeclare package Medium = Medium,
    states={state[1]},
    vs={G[1]/Medium.density(state[1])},
    dimensions={D[1]},
    crossAreas={0.25*Modelica.Constants.pi*D[1]^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas={0.01},
    Ts_start={560},
    dx_CHF=0.15) "Wide change, wall 20 K colder" annotation (Placement(transformation(extent={{40,-50},{60,-30}})));
  HM.Alphas_TwoPhase_5Region late5(
    redeclare package Medium = Medium,
    x_low=0,
    states={state[1]},
    vs={G[1]/Medium.density(state[1])},
    dimensions={D[1]},
    crossAreas={0.25*Modelica.Constants.pi*D[1]^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas=[0.01],
    Ts_start={560},
    x_CHF={0.95}) "Dryout given at 0.95, wall 40 K hotter" annotation (Placement(transformation(extent={{40,-70},{60,-50}})));
  HM.Alphas_TwoPhase_3Region slow(
    redeclare package Medium = Medium,
    x_low=0,
    states={state[1]},
    vs={G_slow/Medium.density(state[1])},
    dimensions={D[1]},
    crossAreas={0.25*Modelica.Constants.pi*D[1]^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas=[0.01],
    Ts_start={560},
    dx_CHF=0.05) "Correlation above 0.9, wall 40 K hotter" annotation (Placement(transformation(extent={{40,-90},{60,-70}})));
  HS.Alphas_TwoPhase_3Region slow_single(
    redeclare package Medium = Medium,
    x_low=0,
    states={state[1]},
    vs={G_slow/Medium.density(state[1])},
    dimensions={D[1]},
    crossAreas={0.25*Modelica.Constants.pi*D[1]^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas={0.01},
    Ts_start={560},
    dx_CHF=0.05) "Correlation above 0.9, wall 40 K hotter" annotation (Placement(transformation(extent={{40,-110},{60,-90}})));
  HM.Alphas_TwoPhase_4Region slow4(
    redeclare package Medium = Medium,
    x_low=0,
    states={state[1]},
    vs={G_slow/Medium.density(state[1])},
    dimensions={D[1]},
    crossAreas={0.25*Modelica.Constants.pi*D[1]^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas=[0.01],
    Ts_start={560},
    dx_CHF=0.05) "Correlation above 0.9, wall 40 K hotter" annotation (Placement(transformation(extent={{40,-130},{60,-110}})));
  HM.Alphas_TwoPhase_5Region slow5(
    redeclare package Medium = Medium,
    x_low=0,
    states={state[1]},
    vs={G_slow/Medium.density(state[1])},
    dimensions={D[1]},
    crossAreas={0.25*Modelica.Constants.pi*D[1]^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas=[0.01],
    Ts_start={560},
    dx_CHF=0.05) "Correlation above 0.9, wall 40 K hotter" annotation (Placement(transformation(extent={{40,-150},{60,-130}})));
  HS.Alphas_TwoPhase_5Region slow_single5(
    redeclare package Medium = Medium,
    x_low=0,
    states={state[1]},
    vs={G_slow/Medium.density(state[1])},
    dimensions={D[1]},
    crossAreas={0.25*Modelica.Constants.pi*D[1]^2},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas={0.01},
    Ts_start={560},
    dx_CHF=0.05) "Correlation above 0.9, wall 40 K hotter" annotation (Placement(transformation(extent={{40,-170},{60,-150}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall_e[10](each use_port=true)
    annotation (Placement(transformation(extent={{100,-10},{80,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=20, x={three.alphas[1, 1],three.alphas[1, 2],four.alphas[1, 1],five.alphas[1, 1],three_single.alphas[1],five_single.alphas[1],
        dry[1].alphas[1, 1]/alpha_table[1],dry[2].alphas[1, 1]/alpha_table[2],dry[3].alphas[1, 1]/alpha_table[3],condensing.alphas[1, 1]/alpha_Shah,
        late.alphas[1, 1],cold.alphas[1, 1],cold_single.alphas[1],cold_single5.alphas[1],late5.alphas[1, 1],slow.alphas[1, 1],slow_single.alphas[1],
        slow4.alphas[1, 1],slow5.alphas[1, 1],slow_single5.alphas[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  wall.T_ext = {T[1] + 40,T[1] - 20,T[1] + 200,T[2] + 30,T[3] + 15,T[4] + 10};
  wall_e.T_ext = {T[1] + 40,T[1] - 20,T[1] - 20,T[1] - 20,T[1] + 40,T[1] + 40,T[1] + 40,T[1] + 40,T[1] + 40,T[1] + 40};
  connect(wall[1:2].port, three.heatPorts[1, :]) annotation (Line(points={{0,0},{-20,0},{-20,50},{-40,50}}, color={191,0,0}));
  connect(wall[3].port, four.heatPorts[1, 1]) annotation (Line(points={{0,0},{-20,0},{-20,20},{-40,20}}, color={191,0,0}));
  connect(wall[4].port, five.heatPorts[1, 1]) annotation (Line(points={{0,0},{-20,0},{-20,-10},{-40,-10}}, color={191,0,0}));
  connect(wall[5].port, three_single.heatPorts[1]) annotation (Line(points={{0,0},{-20,0},{-20,-40},{-40,-40}}, color={191,0,0}));
  connect(wall[6].port, five_single.heatPorts[1]) annotation (Line(points={{0,0},{-20,0},{-20,-70},{-40,-70}}, color={191,0,0}));
  connect(wall_c.port, condensing.heatPorts[1, 1]) annotation (Line(points={{80,50},{60,50}}, color={191,0,0}));
  connect(wall_t.port, dry.heatPorts[1, 1]) annotation (Line(points={{0,80},{-40,80}}, color={191,0,0}));
  connect(wall_e[1].port, late.heatPorts[1, 1]) annotation (Line(points={{80,0},{70,0},{70,20},{60,20}}, color={191,0,0}));
  connect(wall_e[2].port, cold.heatPorts[1, 1]) annotation (Line(points={{80,0},{70,0},{70,0},{60,0}}, color={191,0,0}));
  connect(wall_e[3].port, cold_single.heatPorts[1]) annotation (Line(points={{80,0},{70,0},{70,-20},{60,-20}}, color={191,0,0}));
  connect(wall_e[4].port, cold_single5.heatPorts[1]) annotation (Line(points={{80,0},{70,0},{70,-40},{60,-40}}, color={191,0,0}));
  connect(wall_e[5].port, late5.heatPorts[1, 1]) annotation (Line(points={{80,0},{70,0},{70,-60},{60,-60}}, color={191,0,0}));
  connect(wall_e[6].port, slow.heatPorts[1, 1]) annotation (Line(points={{80,0},{70,0},{70,-80},{60,-80}}, color={191,0,0}));
  connect(wall_e[7].port, slow_single.heatPorts[1]) annotation (Line(points={{80,0},{70,0},{70,-100},{60,-100}}, color={191,0,0}));
  connect(wall_e[8].port, slow4.heatPorts[1, 1]) annotation (Line(points={{80,0},{70,0},{70,-120},{60,-120}}, color={191,0,0}));
  connect(wall_e[9].port, slow5.heatPorts[1, 1]) annotation (Line(points={{80,0},{70,0},{70,-140},{60,-140}}, color={191,0,0}));
  connect(wall_e[10].port, slow_single5.heatPorts[1]) annotation (Line(points={{80,0},{70,0},{70,-160},{60,-160}}, color={191,0,0}));
  annotation (experiment(StopTime=1.2, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the region models <code>Alphas_TwoPhase_3Region</code>, <code>_4Region</code> and <code>_5Region</code> with their default
coefficients, while the thermodynamic quality of water rises from 0.05 to 1.25. <code>x_low = 0</code> says that the pipe has wet steam elsewhere, so beyond a quality of 1 drops are left at a hot wall.</p>
<p>x[1], x[2]: 70 bar and 1200 kg/(m2.s) with a wall 40 K above the fluid, where the pipe dries out at a quality near 0.6, and with a wall 20 K below it,
where the steam condenses. x[3]: the same fluid with a post-CHF coefficient and a wall 200 K above it. x[4]: 10 bar, reversed flow. x[5], x[6]: the models with one
surface at 1 and 155 bar. x[7] to x[9]: coefficient of the four-region model after dryout, divided by the value of the look-up table for film boiling, at 70, 100 and
150 bar. x[10]: coefficient at a wall 15 K below saturation, where vapor condenses, divided by the value of Shah's correlation.</p>
<p>x[11] to x[20], at 70 bar: boiling has ended at a quality of 1, whatever <code>x_CHF</code> and <code>dx_CHF</code> are. x[11], x[15]: <code>x_CHF</code> = 0.95 with a wall 40 K above the fluid. x[12] to x[14]:
<code>dx_CHF</code> = 0.15 with a wall 20 K below it, in the model with several surfaces and in those with one. x[16] to x[20]: 100 kg/(m2.s), where the correlation gives a
quality above 0.9 and the limit of 0.9 counts, with <code>dx_CHF</code> = 0.05.</p>
<p>Status: validated (reference: x[1] to x[6] and x[11] to x[20] the correlations of Chen, Kon'kov, Dittus and Boelter, and Groeneveld and Delorme and their joins written out outside Modelica with the
steam properties of CoolProp; x[7] to x[9] the table for film boiling of 2001 in IAEA-TECDOC-1203; x[10] the correlation of Shah of 1979, as printed in Shah, Inventions 7(4), 114, 2022, eq. 1).</p>
</html>"));
end Dryout_Regions;
