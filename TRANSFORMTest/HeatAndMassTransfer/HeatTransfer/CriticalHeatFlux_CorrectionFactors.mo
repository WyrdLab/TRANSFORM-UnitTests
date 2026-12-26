within TRANSFORMTest.HeatAndMassTransfer.HeatTransfer;
model CriticalHeatFlux_CorrectionFactors "Correction factors 1 to 6 of the critical heat flux table"
  extends TRANSFORM.Icons.Example;
  import Factors = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Utilities.Internal.GroeneveldCorrectionFactors;
  parameter SI.Time t_end=1 "Length of the run";
  parameter SI.HeatFlux q_ref=1e6 "Reference heat flux";
  SI.Length D_hyd=0.001 + 0.03*time/t_end "Hydraulic diameter";
  Real G(unit="kg/(m2.s)") = 3000*(1 - 1.5*time/t_end) "Mass flux";
  Real x_abs=max(0, time/t_end - 0.2) "Steam quality";
  Real K_1=Factors.K_1(D_hyd) "Diameter";
  Real K_2=Factors.K_2(
      0.0095,
      0.0126,
      x_abs) "Bundle geometry";
  Real K_3=Factors.K_3(
      D_hyd,
      G,
      1.2,
      0.2) "Spacers";
  Real K_4=Factors.K_4(
      D_hyd,
      0.06,
      739.7,
      36.5,
      x_abs) "Heated length";
  Real K_5=Factors.K_5(
      q_ref,
      q_ref*(0.8 + 0.5*time/t_end),
      x_abs) "Axial heat flux distribution";
  Real K_6=Factors.K_6(
      q_ref,
      q_ref*(1.1 + 0.2*time/t_end),
      x_abs) "Radial and circumferential heat flux distribution";
  SI.HeatFlux q_on=q_ref*max(0, time/t_end - 0.5) "Heat flux of a heater that is off in the first half";
  Real K_on[2]={Factors.K_5(
      q_on,
      q_on*(0.8 + 0.5*time/t_end),
      0.3),Factors.K_6(
      q_on,
      q_on*(1.1 + 0.2*time/t_end),
      0.3)} "Factors 5 and 6 with steam from the start";
  Real K_cooled=Factors.K_5(
      q_ref,
      q_ref*(0.6 - time/t_end),
      0.3) + Factors.K_6(
      q_ref*(0.5 - time/t_end),
      q_ref,
      0.3) "Factors 5 and 6 of a wall that is cooled at the end";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={K_1,K_2,K_3,K_4,K_5,K_6,K_on[1],K_on[2],K_cooled})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the correction factors 1 to 6 that <code>Groeneveld2006LUT</code> can apply to the critical heat flux of its table.
The hydraulic diameter rises from 1 to 31 mm, the mass flux goes from 3000 to -1500 kg/(m2.s) and the steam quality is 0 at first and then rises to 0.8.</p>
<p>x[1]: diameter, beyond both ends of its range. x[2]: bundle geometry, limited to 1 at first. x[3]: spacers. x[4]: heated length, 1 where the
length is less than 5 diameters. x[5], x[6]: distribution of the heat flux along and around the rod, 1 without steam. x[7], x[8]: the same two factors at a steam quality of 0.3 with a heater that is off until 0.5 s, where they are 1. x[9]: their sum for a heat flux that turns into cooling, from which on each is 0.</p>
<p>Status: validated (reference: table 3.3 of IAEA-TECDOC-1203, by hand). The value 1 of x[1] below 2 mm is a choice of the library: the source gives none there, and none for the factors 5 and 6 without heat flux.</p>
</html>"));
end CriticalHeatFlux_CorrectionFactors;
