within TRANSFORMTest.Fluid.ClosureRelations;
model PostCHF_FourRegions "Four regions of a heated pipe: where each coefficient acts, and the post-CHF coefficient"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  package HM = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
  parameter SI.Pressure p=70e5;
  parameter SI.Length D=0.012;
  parameter SI.Area crossArea=0.25*Modelica.Constants.pi*D^2;
  parameter Real G(unit="kg/(m2.s)") = 2500 "Mass flux";
  parameter Medium.SaturationProperties sat=Medium.setSat_p(p);
  parameter Medium.ThermodynamicState state=Medium.setState_ph(p, 0.4*Medium.bubbleEnthalpy(sat) + 0.6*Medium.dewEnthalpy(sat)) "Quality 0.6";
  HM.Alphas_TwoPhase_4Region regions(
    redeclare package Medium = Medium,
    nSurfaces=2,
    alphas_SinglePhaseLiquid=[7,7],
    alphas_NucleateBoiling=[5000,5000],
    alphas_PostCHF=[300,300],
    alphas_Condensation=[6000,6000],
    alphas_SinglePhaseVapor=[40,40],
    x_CHF={0.7},
    x_low=0,
    states={Medium.setState_ph(p, (0.5 - 0.5*time)*Medium.bubbleEnthalpy(sat) + (0.5 + 0.5*time)*Medium.dewEnthalpy(sat))},
    vs={1},
    dimensions={D},
    crossAreas={crossArea},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas=[0.01,0.01],
    Ts_start={sat.Tsat}) "Given coefficients, quality 0.5 to 1.25, dryout at a quality of 0.7, with a hot and with a cold wall" annotation (Placement(transformation(extent={{-40,20},{-20,40}})));
  HM.Alphas_TwoPhase_4Region postCHF(
    redeclare package Medium = Medium,
    nSurfaces=3,
    x_low=0,
    states={state},
    vs={-G/Medium.density(state)},
    dimensions={D},
    crossAreas={crossArea},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas=[0.01,0.01,0.01],
    Ts_start={sat.Tsat}) "Default coefficients, downward flow, walls hotter and colder than saturation and hotter than the highest temperature for properties" annotation (Placement(transformation(extent={{-40,-40},{-20,-20}})));
  HM.Alphas_TwoPhase_4Region highPressure(
    redeclare package Medium = Medium,
    states={Medium.setBubbleState(sat_high)},
    vs={0},
    dimensions={D},
    crossAreas={crossArea},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas=[0.01],
    alphas_NucleateBoiling=[0],
    Ts_start={sat_high.Tsat}) "Water at rest near the critical pressure, wall colder than saturation" annotation (Placement(transformation(extent={{-40,-80},{-20,-60}})));
  HM.Alphas_TwoPhase_4Region widths[2](
    redeclare each package Medium = Medium,
    each alphas_SinglePhaseLiquid=[7],
    each alphas_NucleateBoiling=[5000],
    each alphas_SinglePhaseVapor=[40],
    each x_CHF={0.65},
    each dx_CHF=0.15,
    each alphas_PostCHF=[300],
    each alphas_Condensation=[6000],
    each x_low=0,
    each states={state},
    each vs={G/Medium.density(state)},
    each dimensions={D},
    each crossAreas={crossArea},
    each dlengths={1},
    each roughnesses={1e-5},
    each surfaceAreas=[0.01],
    each Ts_start={sat.Tsat}) "In a wide change at dryout, with a hot and with a cold wall" annotation (Placement(transformation(extent={{-80,20},{-60,40}})));
  HM.Alphas_TwoPhase_4Region nearSaturation(
    redeclare package Medium = Medium,
    nSurfaces=2,
    states={Medium.setState_ph(sat_high.psat, 0.4*Medium.bubbleEnthalpy(sat_high) + 0.6*Medium.dewEnthalpy(sat_high))},
    vs={1},
    dimensions={D},
    crossAreas={crossArea},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas=[0.01,0.01],
    alphas_NucleateBoiling=[0,0],
    Ts_start={sat_high.Tsat}) "Walls 0.9 and 1.9 K above saturation" annotation (Placement(transformation(extent={{-80,-80},{-60,-60}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall[8](T={sat.Tsat + 250,sat.Tsat - 20,1150,sat_high.Tsat - 0.5,sat.Tsat + 250,sat.Tsat - 20,sat_high.Tsat + 0.9,sat_high.Tsat + 1.9}) annotation (Placement(transformation(extent={{20,-10},{40,10}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall_s[2](each use_port=true) "10 K above and 20 K below the fluid of regions" annotation (Placement(transformation(extent={{60,40},{40,60}})));
  SI.Temperature T_steam=Medium.temperature(regions.states[1]) "Fluid of regions; above saturation from a quality of 1 on";
  parameter Medium.SaturationProperties sat_high=Medium.setSat_p(190e5);
  Real alpha_forward, alpha_backward "Post-CHF coefficient of both flow directions";
  Real alpha_low "Post-CHF coefficient at a pressure far below the range of the correlation";
  Real status_forward, status_backward "Limits of the correlation that the state is outside of";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=13, x={regions.alphas[1, 1],postCHF.alphas_PostCHF[1, 1],postCHF.alphas[1, 2],postCHF.alphas_PostCHF[1, 3],alpha_backward,alpha_low,status_forward,status_backward,highPressure.alphas_PostCHF[1, 1],widths[1].alphas[1, 1],widths[2].alphas[1, 1],nearSaturation.alphas_PostCHF[1, 1]/nearSaturation.alphas_PostCHF[1, 2],regions.alphas[1, 2]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  wall_s.T_ext = {T_steam + 10,T_steam - 20};
  (alpha_forward,status_forward) = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.PostCHF.alpha_Groeneveld(
    D, crossArea, G*crossArea, 0.6, 1.9e-5, 740, 36, 0.06, 1.1);
  (alpha_backward,status_backward) = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.PostCHF.alpha_Groeneveld(
    D, crossArea, -G*crossArea, 0.6, 1.9e-5, 740, 36, 0.06, 1.1);
  alpha_low = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.PostCHF.alpha_Groeneveld(
    D, crossArea, 500*crossArea, 0.2, 1.41e-5, 915, 2.67, 0.033, 1.05);
  connect(wall_s[1].port, regions.heatPorts[1, 1]) annotation (Line(points={{40,50},{0,50},{0,30},{-20,30}}, color={191,0,0}));
  connect(wall_s[2].port, regions.heatPorts[1, 2]) annotation (Line(points={{40,50},{0,50},{0,30},{-20,30}}, color={191,0,0}));
  connect(wall[1].port, postCHF.heatPorts[1, 1]) annotation (Line(points={{40,0},{0,0},{0,-30},{-20,-30}}, color={191,0,0}));
  connect(wall[2].port, postCHF.heatPorts[1, 2]) annotation (Line(points={{40,0},{0,0},{0,-30},{-20,-30}}, color={191,0,0}));
  connect(wall[3].port, postCHF.heatPorts[1, 3]) annotation (Line(points={{40,0},{0,0},{0,-30},{-20,-30}}, color={191,0,0}));
  connect(wall[4].port, highPressure.heatPorts[1, 1]) annotation (Line(points={{40,0},{0,0},{0,-70},{-20,-70}}, color={191,0,0}));
  connect(wall[5:6].port, widths.heatPorts[1, 1]) annotation (Line(points={{40,0},{0,0},{0,50},{-50,50},{-50,30},{-60,30}}, color={191,0,0}));
  connect(wall[7:8].port, nearSaturation.heatPorts[1, :]) annotation (Line(points={{40,0},{0,0},{0,-50},{-50,-50},{-50,-70},{-60,-70}}, color={191,0,0}));
  annotation (experiment(StopTime=1.5, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Alphas_TwoPhase_4Region</code> and <code>alpha_Groeneveld</code> with water at 70 bar.</p>
<p>x[1]: coefficient while the quality goes from 0.5 to 1.25, with 5000, 300 and 40 W/(m2.K) for boiling, post-CHF and vapor: it changes at the given
quality at dryout, 0.7, and at 1.1. x[13]: the same with a wall 20 K colder than the fluid, 6000 W/(m2.K) for condensation: that acts up to a quality of 1; beyond it, superheated steam gives a part of the heat with its own coefficient, until the wall is warmer than saturation. x[2], x[4]: default post-CHF coefficient at a quality of 0.6 with a wall 250 K above saturation and at 1150 K, where
it is that of a wall at 1073 K. x[3]: coefficient with a wall 20 K below saturation, where steam condenses. x[5]: result of the function with given properties and reversed flow. x[6]: the same with the properties of
water at 5 bar, where the factor <code>Y</code> is held at 0.25. x[7], x[8]: status of the function, forward and reversed; the mass flux is inside the limits, the
density ratio is not. x[9]: post-CHF coefficient of water at rest at 190 bar with a wall 0.5 K below saturation, zero. x[10], x[11]: coefficient at a
quality of 0.6 with dryout at 0.65 and a half width of 0.15, with a wall 250 K above and 20 K below saturation; the cold one has the coefficient of condensation. x[12]: ratio of the post-CHF
coefficients at 190 bar with walls 0.9 and 1.9 K above saturation, 1: a wall counts as at least 2 K hotter.</p>
<p>Status: validated (reference: the smooth step between the coefficients on both sides of each change, and Groeneveld's
correlation by hand, for x[2] and x[4] the correlation of Groeneveld and Delorme and for x[3] that of Shah of 1979, written out outside Modelica; steam properties of another code).</p>
</html>"));
end PostCHF_FourRegions;
