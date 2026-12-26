within TRANSFORMTest.HeatAndMassTransfer.HeatTransfer;
model Condensation_Superheat "Film condensation on a plate from saturated and superheated steam"
  extends TRANSFORM.Icons.Example;
  function alpha = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.Condensation.alpha_NusseltTheory_Condensation;
  parameter SI.Temperature T_sat=373.15 "Saturation temperature";
  parameter SI.Temperature T_wall=363.15 "Wall temperature";
  SI.Temperature T_steam=T_sat + 100*time "Steam, saturated at the start and superheated after that";
  // Water at 1 atm: liquid at 95 degC, vapor at 100 degC
  SI.CoefficientOfHeatTransfer h=alpha(0.3, 0.6773, 961.9, 2.974e-4, 0.6773, 4211, 0.5977, 1.227e-5, 2.257e6, T_steam, T_sat, T_wall)
    "Plate of 0.3 m, wall fixed";
  SI.CoefficientOfHeatTransfer h2=alpha(0.3, 0.6773, 961.9, 2.974e-4, 0.6773, 4211, 0.5977, 1.227e-5, 2.257e6, T_sat + 50, T_sat, T_wall - 20*time)
    "50 K of superheat, wall that gets colder";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={h,h2})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.02, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>alpha_NusseltTheory_Condensation</code>: steam at 1 atm on a vertical plate of 0.3 m. The coefficient belongs to the
difference of saturation and wall temperature, so superheat does not change it.</p>
<p>x[1]: wall at 363.15 K, steam from 0 to 100 K of superheat. x[2]: 50 K of superheat, the wall cooling from 363.15 to 343.15 K.</p>
<p>Status: validated (reference: Nusselt theory with the factor 0.943 and the latent heat <code>h_fg*(1 + 0.68*Ja)</code>, as in Incropera and DeWitt, <i>Fundamentals of Heat and
Mass Transfer</i>, 6th edition, by hand). Equations 8.61 and 8.62b of Lienhard and Lienhard, <i>A Heat Transfer Textbook</i>, 6th edition, have 0.9428 and
<code>h_fg*(1 + (0.683 - 0.228/Pr)*Ja)</code> and give up to 0.2 % less.</p>
</html>"));
end Condensation_Superheat;
