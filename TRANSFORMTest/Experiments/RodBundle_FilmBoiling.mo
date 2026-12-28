within TRANSFORMTest.Experiments;
model RodBundle_FilmBoiling "Rods after dryout, cooled by steam with drops: 41 levels of steady tests of the THTF (NUREG/CR-2435)"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  package HM = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
  parameter Integer n=41 "Number of measured levels";
  parameter SI.Pressure ps[n]=1e6*{12.76,12.76,12.76,12.46,12.75,12.75,13.2,13.2,13.2,12.62,8.89,9.19,13.37,13.37,13.37,4.38,8.3,8.57,8.57,8.52,8.52,5.98,6.53,6.57,12.04,6.01,12.76,12.46,12.46,12.75,8.89,4.38,8.3,5.98,6.03,6.53,6.57,11.89,11.69,12.55,6.01} "Measured: pressure";
  parameter Real Gs[n](each unit="kg/(m2.s)")={713,713,713,334,518,518,593,593,593,255,256,362,732,732,732,226,527,657,657,806,806,307,325,363,249,344,713,334,334,518,256,226,527,307,520,325,363,240,241,256,344} "Measured: mass flux";
  parameter Real xs[n]={0.47,0.65,0.85,0.81,0.64,0.85,0.58,0.76,0.95,0.95,0.88,0.89,0.49,0.65,0.82,0.89,0.82,0.77,0.94,0.67,0.82,0.89,0.92,0.93,0.99,0.93,1.04,1.07,1.32,1.05,1.09,1.1,1.01,1.09,1.02,1.12,1.13,1.03,1.01,1.17,1.13} "Steam quality of the report, from its heat balance";
  parameter SI.HeatFlux qs[n]=1e3*{913.1,913.6,910.2,572.5,703.7,701,719.6,717.7,714.4,385.1,423.5,561.6,774.8,772.9,770.2,452.6,787.3,880.5,880.7,952.1,950.4,539.4,572.5,647.7,327.2,601.2,904.9,571.3,570.1,699.3,422.5,451.1,783.7,538.3,817.2,570.6,644.6,324.0,324.2,385.8,592.8} "Measured: heat flux, mean of the dry rods";
  parameter SI.Temperature Ts[n]=273.15 .+ {715.2,732.6,690.4,672.4,675.8,684.2,668.3,663.9,629.7,599.1,623.8,627.9,651.9,647.6,603.1,655.1,648.5,685.7,694.3,652.1,665.6,669.9,676.9,721.9,576.8,693.5,648.5,712.0,729.8,651.9,706.2,760.2,712.1,746.6,748.1,747.3,747.1,577.1,579.9,631.1,743.5} "Measured: surface temperature, mean of the dry rods";
  parameter SI.Length D_h=0.0106 "Hydraulic diameter of the report";
  parameter SI.Area A=0.183960/29.7614 "Flow area of the bundle";
  parameter SI.Area S=1 "Rod surface of the segment";
  model Four "Four regions with the formula of Groeneveld after dryout"
    extends HM.Alphas_TwoPhase_4Region(alphas_PostCHF={{TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.PostCHF.alpha_Groeneveld(
      dimensions[i], crossAreas[i], m_flows[i], mediaProps[i].x_abs, mediaProps[i].mu_vsat, mediaProps[i].rho_lsat, mediaProps[i].rho_vsat, mediaProps[i].lambda_vsat,
      Medium.prandtlNumber(Medium.setState_pT(mediaProps[i].p, min(1073, max(mediaProps[i].sat.Tsat + 2, Ts_wall[i, j]))))) for j in 1:nSurfaces} for i in 1:nHT});
  end Four;
  model Five "Five regions with the coefficient of saturated steam after dryout"
    extends HM.Alphas_TwoPhase_5Region(alphas_PostCHF=alpha_SinglePhaseVapor_turb);
  end Five;
  Integer k=min(n, 1 + integer(time)) "Level that is calculated at present";
  Medium.SaturationProperties sat=Medium.setSat_p(ps[k]);
  Medium.ThermodynamicState state=Medium.setState_ph(ps[k], (1 - xs[k])*Medium.bubbleEnthalpy(sat) + xs[k]*Medium.dewEnthalpy(sat)) "Steam and drops; above a quality of 1 superheated at equilibrium";
  SI.Temperature T_fluid=Medium.temperature(state) "Fluid at equilibrium";
  SI.Temperature T_measured=Ts[k] "Measured surface temperature";
  SI.Temperature T_4Region=T_fluid + qs[k]/alpha_4Region "Surface temperature that the formula of Groeneveld gives at the measured heat flux";
  SI.Temperature T_5Region=T_fluid + qs[k]/alpha_5Region "The same with the coefficient of saturated steam";
  SI.Temperature T_default=T_fluid + qs[k]/alpha_default "The same with the default of the models";
  SI.CoefficientOfHeatTransfer alpha_measured=qs[k]/(Ts[k] - T_fluid) "Measured coefficient";
  SI.CoefficientOfHeatTransfer alpha_4Region=fourRegions.alphas[1, 1] "Coefficient after dryout with Groeneveld's formula";
  SI.CoefficientOfHeatTransfer alpha_5Region=fiveRegions.alphas[1, 1] "Coefficient of steam at the speed of the mixture";
  SI.CoefficientOfHeatTransfer alpha_default=defaults.alphas[1, 1] "Default coefficient after dryout, of Groeneveld and Delorme";
  Four fourRegions(
    redeclare package Medium = Medium,
    states={state}, vs={Gs[k]/Medium.density(state)}, dimensions={D_h}, crossAreas={A}, dlengths={1}, roughnesses={1e-6}, surfaceAreas=[S],
    x_CHF={0.2}, x_low=0, Ts_start={900}) annotation (Placement(transformation(extent={{-10,20},{10,40}})));
  HM.Alphas_TwoPhase_5Region defaults(
    redeclare package Medium = Medium,
    states={state}, vs={Gs[k]/Medium.density(state)}, dimensions={D_h}, crossAreas={A}, dlengths={1}, roughnesses={1e-6}, surfaceAreas=[S],
    x_CHF={0.2}, x_low=0, Ts_start={800}) annotation (Placement(transformation(extent={{-10,-80},{10,-60}})));
  Five fiveRegions(
    redeclare package Medium = Medium,
    states={state}, vs={Gs[k]/Medium.density(state)}, dimensions={D_h}, crossAreas={A}, dlengths={1}, roughnesses={1e-6}, surfaceAreas=[S],
    x_CHF={0.2}, x_low=0, Ts_start={800}) annotation (Placement(transformation(extent={{-10,-40},{10,-20}})));
  Modelica.Thermal.HeatTransfer.Sources.PrescribedTemperature wall[3](each T=Ts[k]) "Measured surface temperature" annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
equation
  connect(wall[1].port, fourRegions.heatPorts[1, 1]);
  connect(wall[2].port, fiveRegions.heatPorts[1, 1]);
  connect(wall[3].port, defaults.heatPorts[1, 1]);
  annotation (Documentation(info="<html>
<p>The rods have dried out, and steam with drops cools them. Each second is one measured level of the bundle: <code>k</code> is its number. From level 27 on the heat balance gives a quality above 1; <code>x_low = 0</code> says that the steam comes from boiling water below. The heat transfer models get the measured surface temperature and the pressure, mass flux and steam quality of the report. Their coefficients are compared with the measured one.</p>
<ul>
<li><code>defaults</code>: the default after dryout, the formula of Groeneveld and Delorme.</li>
<li><code>fourRegions</code>: the formula of Groeneveld from 1969, given as <code>alphas_PostCHF</code>.</li>
<li><code>fiveRegions</code>: the formula for steam at the speed of the mixture, known as Dougall-Rohsenow, given as <code>alphas_PostCHF</code>.</li>
</ul>
<h4>References</h4>
<p>NUREG/CR-2435 (ORNL-5822), Oak Ridge National Laboratory, 1982: Table 1 and Appendix D.</p>
</html>"), experiment(StopTime=41, Interval=0.1, Tolerance=1e-6));
end RodBundle_FilmBoiling;
