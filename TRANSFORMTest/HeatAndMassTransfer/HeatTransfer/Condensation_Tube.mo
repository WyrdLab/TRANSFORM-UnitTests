within TRANSFORMTest.HeatAndMassTransfer.HeatTransfer;
model Condensation_Tube "Condensation in a tube: Shah's correlation, its limits and the change at a wall near saturation"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  package F = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.Condensation;
  Real x=-0.1 + 1.2*time "Quality";
  // Saturated liquid at 10 bar and at 155 bar
  SI.CoefficientOfHeatTransfer low=F.alpha_Shah_Condensation(0.02, -150, x, 10e5/220.64e5, 1.502e-4, 0.673, 4405) "10 bar, reversed flow";
  SI.CoefficientOfHeatTransfer high=F.alpha_Shah_Condensation(0.01, 600, x, 155e5/220.64e5, 6.83e-5, 0.458, 8950) "155 bar, above the pressures of the data";
  parameter SI.Temperature T_sat=453;
  SI.CoefficientOfHeatTransfer dry=F.alpha_CondensingWall(300, 9000, 200, T_sat, T_sat, T_sat + 1 - 5*time, 0.05) "Saturated vapor, wall from 1 K hotter to 4 K colder";
  SI.CoefficientOfHeatTransfer superheated=F.alpha_CondensingWall(210, 9000, 200, T_sat + 60, T_sat, T_sat + 5 - 30*time, 0.05) "Vapor 60 K above saturation";
  SI.CoefficientOfHeatTransfer critical=F.alpha_CondensingWall(300, 9000, 200, T_sat, T_sat, T_sat - 10, 0.95 + 0.06*time) "Near the critical pressure";
  parameter SI.Pressure p=70e5;
  parameter Medium.SaturationProperties sat=Medium.setSat_p(p);
  Medium.ThermodynamicState state=Medium.setState_ph(p, (0.95 - 0.9*time)*Medium.dewEnthalpy(sat) + (0.05 + 0.9*time)*Medium.bubbleEnthalpy(sat)) "Quality 0.95 to 0.05";
  TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas_TwoPhase_3Region_CHFtransition limited(
    redeclare package Medium = Medium, states={state}, vs={400/Medium.density(state)}, dimensions={0.015}, crossAreas={0.25*Modelica.Constants.pi*0.015^2},
    dlengths={1}, roughnesses={1e-5}, surfaceAreas=[0.01], Ts_start={sat.Tsat}) "Model with a limit for the heat flux, wall 12 K colder than saturation"
    annotation (Placement(transformation(extent={{-20,-10},{0,10}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall(T=sat.Tsat - 12) annotation (Placement(transformation(extent={{40,-10},{20,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={low,high,dry,superheated,critical,limited.alphas[1, 1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(wall.port, limited.heatPorts[1, 1]) annotation (Line(points={{20,0},{0,0}}, color={191,0,0}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>alpha_Shah_Condensation</code> and <code>alpha_CondensingWall</code>.</p>
<p>x[1], x[2]: Shah's correlation at 10 and 155 bar, while the quality rises from -0.1 to 1.1; the first with reversed flow. x[3] to x[5]: change to condensation with given coefficients, 9000 W/(m2.K) for condensation.
x[3]: saturated vapor, the wall cools from 1 K above to 4 K below saturation. x[4]: vapor 60 K above saturation, the wall cools from 5 K above to 25 K below. x[5]: wall 10 K below saturation, the pressure rises from 0.95 to 1.01 of the critical one,
where condensation fades out. x[6]: <code>Alphas_TwoPhase_3Region_CHFtransition</code> at 70 bar, with a wall 12 K below saturation, while the quality falls from 0.95 to 0.05.</p>
<p>Status: validated (reference: the correlation of Shah of 1979, as printed in Shah, Inventions 7(4), 114, 2022, eq. 1, and the heat balance of the wall, written out outside Modelica; x[6] with the steam properties of CoolProp).</p>
</html>"));
end Condensation_Tube;
