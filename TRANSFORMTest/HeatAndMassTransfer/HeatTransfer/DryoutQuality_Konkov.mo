within TRANSFORMTest.HeatAndMassTransfer.HeatTransfer;
model DryoutQuality_Konkov "Quality at dryout of Kon'kov, against the equation and measured dryout points"
  extends TRANSFORM.Icons.Example;
  import F = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.CHF;
  // Part 1: the correlation while the pressure rises from 5 to 195 bar
  SI.Pressure p=5e5 + 190e5*time;
  Real x_flux=F.Konkov_quality(p, 1500, 0.012, 2e5) "Given heat flux";
  Real x_default=F.Konkov_quality(p, -2600, 0.021) "Default heat flux, reversed flow";
  // Part 2: 20 points drawn at random from the 7949 measured points inside the range of the correlation
  parameter SI.Length D_m[20]={0.00776,0.00811,0.01,0.008,0.00811,0.0152,0.00803,0.0151,0.0082,0.00578,0.0082,0.00801,0.01001,0.00787,0.0108,0.01001,0.0146,
      0.00801,0.01075,0.00801} "Diameter";
  parameter SI.Pressure p_m[20]={20.4e5,30.1e5,32.07e5,49e5,50.2e5,50.21e5,68.6e5,68.6e5,98e5,98e5,117.6e5,137.3e5,140e5,147.1e5,147.1e5,156.9e5,156.9e5,
      176.5e5,176.5e5,176.5e5} "Pressure";
  parameter Real G_m[20](each unit="kg/(m2.s)")={473,3017.3,345,999,2008.2,3030,990,517,1010,2118,2799,500,2808,1508,995,1539,830,501,992,2000} "Mass flux";
  parameter Real x_m[20]={0.913,0.374,0.858,0.784,0.525,0.643,0.795,0.88,0.636,0.365,0.307,0.521,0.228,0.336,0.372,0.296,0.363,0.567,0.43,0.249} "Measured quality at dryout";
  Real error[20]={min(0.9, F.Konkov_quality(p_m[i], G_m[i], D_m[i])) - x_m[i] for i in 1:20} "Default as in the region models, minus measured";
  Real error_mean=sum(error)/20;
  Real error_rms=sqrt(sum(error .^ 2)/20);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={x_flux,x_default,error_mean,error_rms})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Konkov_quality</code>, the quality at which the liquid film in a heated tube dries out.</p>
<p>x[1]: quality for 1500 kg/(m2.s), 12 mm and 200 kW/m2 while the pressure rises from 5 to 195 bar, over all three laws of the correlation. x[2]: for
-2600 kg/(m2.s), 21 mm and the default heat flux. x[3], x[4]: mean and root mean square of the error against 20 measured points, with the default heat
flux and the upper limit of 0.9 that the region models use.</p>
<p>Status: validated (reference: x[1], x[2] the correlation written out outside Modelica; x[3], x[4] measured dryout points of the data collection
NUREG/KM-0011, drawn at random).</p>
</html>"));
end DryoutQuality_Konkov;
