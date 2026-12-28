within TRANSFORMTest.Experiments;
model CondensingTube_Steam "Steam condenses in a cooled vertical tube: ten steady states of NASA TN D-3953"
  extends TRANSFORM.Icons.Example;
  Real s=time/1000 "Place along the measured part of the tube: moves from its upper end (0) to the lower end (1), so that a plot over time shows the profile";
  Tube run_212(G=131.01, x_in=0.99,
    z={0.04267,0.1524,0.3018,0.4572,0.6035,0.762},
    Ts_sat={383.039,382.928,383.039,382.483,383.15,383.15},
    dTs={13.5,15.06,18.56,23.11,30.56,42.33},
    qs=1e5*{7.035,6.845,6.593,6.151,5.599,5.142}) "Run 212"
    annotation (Placement(transformation(extent={{-70,40},{-50,60}})));
  Tube run_165(G=127.89, x_in=0.99,
    z={0.04267,0.1524,0.2987,0.4572,0.6035,0.6858},
    Ts_sat={384.65,384.817,385.039,385.15,385.261,385.317},
    dTs={18.5,23.28,28.72,35.72,45.5,52.44},
    qs=1e5*{9.495,8.707,7.571,6.262,5.363,4.196}) "Run 165"
    annotation (Placement(transformation(extent={{-30,40},{-10,60}})));
  Tube run_166(G=123.82, x_in=0.99,
    z={0.04267,0.1524,0.2987,0.4572,0.5334,0.6035},
    Ts_sat={384.928,385.317,385.65,385.928,385.928,385.928},
    dTs={23,24.61,34.56,45.83,52.5,60.06},
    qs=1e5*{10.6,10.16,9.18,6.814,4.29,2.631}) "Run 166"
    annotation (Placement(transformation(extent={{10,40},{30,60}})));
  Tube run_213(G=148.91, x_in=0.99,
    z={0.04267,0.2987,0.6035,0.762,0.9083,1.067},
    Ts_sat={380.594,380.15,379.706,379.65,379.706,379.872},
    dTs={11.22,15.78,21.5,25.39,29.94,38.22},
    qs=1e5*{6.136,6.104,5.836,5.552,5.315,3.786}) "Run 213"
    annotation (Placement(transformation(extent={{50,40},{70,60}})));
  Tube run_177(G=230.97, x_in=0.98,
    z={0.04267,0.2987,0.6035,0.9083,1.213,1.518,1.823},
    Ts_sat={382.094,378.428,372.261,363.983,354.872,349.706,352.317},
    dTs={10.94,12.83,14,13.78,13.67,13.56,22.83},
    qs=1e5*{6.814,6.688,6.041,4.89,4.29,4.038,4.038}) "Run 177"
    annotation (Placement(transformation(extent={{-70,0},{-50,20}})));
  Tube run_178(G=263.79, x_in=0.98,
    z={0.04267,0.2987,0.6035,0.9083,1.213,1.518,1.67},
    Ts_sat={387.483,383.539,377.817,370.039,364.15,363.428,364.706},
    dTs={11.39,13,14.56,13.5,14.83,21.94,27.22},
    qs=1e5*{6.498,6.372,6.215,6.025,5.836,5.584,5.073}) "Run 178"
    annotation (Placement(transformation(extent={{-30,0},{-10,20}})));
  Tube run_179(G=284.81, x_in=0.98,
    z={0.04267,0.2987,0.6035,0.9083,1.213,1.518,1.67,1.823},
    Ts_sat={392.15,388.594,383.539,377.817,374.928,375.428,376.206,376.761},
    dTs={10.89,12.94,14.06,15.61,19.5,28.39,34.22,45.5},
    qs=1e5*{7.256,7.003,6.688,6.341,5.804,5.521,5.23,4.439}) "Run 179"
    annotation (Placement(transformation(extent={{10,0},{30,20}})));
  Tube run_187(G=305.15, x_in=0.98,
    z={0.04267,0.2987,0.6035,0.9083,1.213},
    Ts_sat={389.428,385.15,381.206,380.483,381.817},
    dTs={15.67,17.06,20.44,26.61,45.5},
    qs=1e5*{11.45,10.91,10.44,9.148,4.827}) "Run 187"
    annotation (Placement(transformation(extent={{50,0},{70,20}})));
  Tube run_181(G=306.51, x_in=0.98,
    z={0.04267,0.2987,0.6035,0.9083,1.213,1.518},
    Ts_sat={387.317,379.872,370.65,361.372,362.15,363.594},
    dTs={17.39,17.94,19,20.67,32.94,44.22},
    qs=1e5*{11.7,10.79,9.357,7.407,5.205,3.439}) "Run 181"
    annotation (Placement(transformation(extent={{-70,-40},{-50,-20}})));
  Tube run_185(G=378.39, x_in=0.98,
    z={0.04267,0.2987,0.6035,0.9083,1.213,1.518},
    Ts_sat={391.594,384.539,373.706,359.817,344.65,353.428},
    dTs={19.17,20.78,20.56,18.33,17.06,31.78},
    qs=1e5*{15.86,14.2,11.15,8.366,5.612,3.656}) "Run 185"
    annotation (Placement(transformation(extent={{-30,-40},{-10,-20}})));
  Real ratio[10]={run_212.condensed/run_212.condensed_measured,run_165.condensed/run_165.condensed_measured,run_166.condensed/run_166.condensed_measured,run_213.condensed/run_213.condensed_measured,run_177.condensed/run_177.condensed_measured,run_178.condensed/run_178.condensed_measured,run_179.condensed/run_179.condensed_measured,run_187.condensed/run_187.condensed_measured,run_181.condensed/run_181.condensed_measured,run_185.condensed/run_185.condensed_measured} "Steam condensed so far, calculated over measured";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={1e-6*run_212.q,1e-6*run_165.q,1e-6*run_178.q,1e-6*run_185.q,sum(ratio)/10,1e-6*run_187.q5})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
protected
  model Tube "Steam at its measured pressure next to a wall at its measured temperature"
    package Medium = Modelica.Media.Water.StandardWater;
    parameter Real G(unit="kg/(m2.s)") "Measured: mass flux";
    parameter Real x_in "Measured: steam quality at the inlet";
    parameter SI.Length z[:] "Places of the thermocouples below the inlet";
    parameter SI.Temperature Ts_sat[size(z, 1)] "Measured: saturation temperature at the local pressure";
    parameter SI.TemperatureDifference dTs[size(z, 1)] "Measured: saturation temperature less that of the inner surface";
    parameter SI.HeatFlux qs[size(z, 1)] "Measured: heat flux at the inner surface";
    parameter SI.Length D=0.293*0.0254 "Inner diameter";
    SI.Length z_x=z[1] + time/1000*(z[end] - z[1]) "Present place";
    SI.Temperature T_sat=Modelica.Math.Vectors.interpolate(z, Ts_sat, z_x);
    SI.Temperature T_wall=T_sat - Modelica.Math.Vectors.interpolate(z, dTs, z_x);
    SI.HeatFlux q_measured=Modelica.Math.Vectors.interpolate(z, qs, z_x) "Measured heat flux";
    SI.HeatFlux q=wall.port.Q_flow/surface "Heat flux to the wall, 4 regions";
    SI.HeatFlux q5=wall5.port.Q_flow/surface "Heat flux to the wall, 5 regions";
    Real x(start=x_in - 4*qs[1]*z[1]/(D*G*2.2e6), fixed=true) "Steam quality from the calculated heat flux";
    Real condensed(start=4*qs[1]*z[1]/(D*G*2.2e6), fixed=true) "Fraction of the flow condensed so far, calculated";
    Real condensed_measured(start=4*qs[1]*z[1]/(D*G*2.2e6), fixed=true) "The same from the measured heat flux";
    SI.SpecificEnthalpy h_fg=Medium.dewEnthalpy(sat) - Medium.bubbleEnthalpy(sat);
    TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas_TwoPhase_4Region four(
      redeclare package Medium = Medium, states={state}, vs={G/Medium.density(state)}, dimensions={D}, crossAreas={0.25*Modelica.Constants.pi*D^2},
      dlengths={1}, roughnesses={1.5e-6}, surfaceAreas=[surface], Ts_start={380});
    TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas_TwoPhase_5Region five(
      redeclare package Medium = Medium, states={state}, vs={G/Medium.density(state)}, dimensions={D}, crossAreas={0.25*Modelica.Constants.pi*D^2},
      dlengths={1}, roughnesses={1.5e-6}, surfaceAreas=[surface], Ts_start={380});
    TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall(use_port=true);
    TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall5(use_port=true);
  protected
    constant SI.Area surface=0.01;
    Medium.SaturationProperties sat=Medium.setSat_T(T_sat);
    Medium.ThermodynamicState state=Medium.setState_ph(Medium.saturationPressure(T_sat), Medium.bubbleEnthalpy(sat) + x*h_fg);
  equation
    wall.T_ext = T_wall;
    wall5.T_ext = T_wall;
    der(condensed) = 4*q/(D*G*h_fg)*(z[end] - z[1])/1000;
    der(condensed_measured) = 4*q_measured/(D*G*h_fg)*(z[end] - z[1])/1000;
    der(x) = -der(condensed);
    connect(wall.port, four.heatPorts[1, 1]);
    connect(wall5.port, five.heatPorts[1, 1]);
  end Tube;
  annotation (experiment(StopTime=1000, Interval=5, Tolerance=1e-6, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Steam at 1.3 to 1.9 bar flows down a copper tube of 7.4 mm and condenses completely on its cooled wall (Goodykoontz and Dorsch, 1967). The measured pressure and the measured
temperature of the wall along the tube are given; the region models <code>Alphas_TwoPhase_4Region</code> and <code>_5Region</code> with their default coefficients calculate the heat flux, and from it follows the steam quality.
Ten of the 58 runs of the report, 124 to 378 kg/(m2.s).</p>
<p>x[1] to x[4]: heat flux in MW/m2 in the runs 212, 165, 178 and 185, along the tube. x[5]: steam condensed so far, calculated over measured, mean of the ten runs. x[6]: heat flux in MW/m2 in run 187 with 5 regions.</p>
<p>The rows of the report at 2.25 ft of run 166, 5.98 ft of run 178 and 5.48 ft of run 185 are left out, because their numbers do not fit each other.</p>
<p>Status: validated (reference: table I of the report)</p>
<p>Reference: Goodykoontz, J. H. and Dorsch, R. G. <i>Local heat-transfer coefficients and static pressures for condensation of high-velocity steam within a tube</i>. NASA TN D-3953, 1967, table I.</p>
</html>"));
end CondensingTube_Steam;
