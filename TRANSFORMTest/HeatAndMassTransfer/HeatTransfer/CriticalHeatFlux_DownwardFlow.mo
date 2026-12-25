within TRANSFORMTest.HeatAndMassTransfer.HeatTransfer;
model CriticalHeatFlux_DownwardFlow "Correction factors 7 and 8 of the critical heat flux table"
  extends TRANSFORM.Icons.Example;
  import CHF = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Utilities;
  parameter SI.Time t_end=1 "Length of the run";
  Real x_th(unit="1") = -0.2 + 1.2*time/t_end "Thermodynamic quality";
  Real K_7=CHF.Internal.GroeneveldCorrectionFactors.K_7(
      0.015,
      0.02,
      -200,
      739.7,
      36.5,
      max(0, min(1, x_th))) "Factor for the orientation of the flow";
  CHF.Groeneveld2006LUT slow(
    use_Ks={false,false,false,false,false,false,false,true},
    rho_lsat=739.7,
    rho_vsat=36.5) "Factor 8 while a downward flow of steam and water stops and turns upward";
  CHF.Groeneveld2006LUT steam(
    use_Ks={false,false,false,false,false,false,false,true},
    rho_lsat=688.4,
    rho_vsat=55.5) "Factor 8 with a slow downward flow from subcooled water to steam";
  CHF.Groeneveld2006LUT both(
    use_Ks={false,false,false,false,false,false,true,true},
    D_hyd=0.015,
    f_L=0.02,
    rho_lsat=688.4,
    rho_vsat=55.5) "Factors 7 and 8 together";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={K_7,slow.y,steam.y,both.y})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  slow.P = 7e6;
  slow.x_th = 0.1;
  slow.G = -500 + 1000*time/t_end;
  steam.P = 10e6;
  steam.x_th = x_th;
  steam.G = -100;
  both.P = 10e6;
  both.x_th = x_th;
  both.G = -100;
  annotation (experiment(StopTime=1, Interval=0.005, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the correction factors 7 and 8 of <code>Groeneveld2006LUT</code>: the orientation of the flow, and a slow downward flow.</p>
<p>x[1]: factor 7 for a downward flow of 200 kg/(m2.s) in a pipe of 15 mm, from subcooled water to a quality of 1. It is 1 without steam.
x[2]: critical heat flux in W/m2 with factor 8 at 7 MPa and a quality of 0.1, while the mass flux goes from -500 to 500 kg/(m2.s).
x[3]: the same at 10 MPa and -100 kg/(m2.s), while the quality rises from -0.2 to 1. Below 0 it is the value of the table. x[4]: as x[3], with factor 7 as well.</p>
<p>Status: validated (reference: table 3.3 of IAEA-TECDOC-1203 with the printed values of the look-up table, by hand).</p>
</html>"));
end CriticalHeatFlux_DownwardFlow;
