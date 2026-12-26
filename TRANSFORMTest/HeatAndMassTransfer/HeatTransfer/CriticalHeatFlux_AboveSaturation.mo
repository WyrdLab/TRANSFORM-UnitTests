within TRANSFORMTest.HeatAndMassTransfer.HeatTransfer;
model CriticalHeatFlux_AboveSaturation "Critical heat flux table up to superheated steam"
  extends TRANSFORM.Icons.Example;
  import CHF = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Utilities;
  Real x_th(unit="1") = 0.7 + 0.5*time "Thermodynamic quality";
  CHF.Groeneveld2006LUT tube "Upward flow, no correction factors";
  CHF.Groeneveld2006LUT bundle(
    use_Ks={true,false,false,false,false,true,false,false},
    D_hyd=0.0125,
    q_rc_avg=4e5,
    q_rc_max=5e5) "Downward flow with the factors for the diameter and the radial distribution";
  CHF.Groeneveld2006LUT slow(
    use_Ks={false,false,false,false,false,false,false,true},
    rho_lsat=739.7,
    rho_vsat=36.5) "Slow downward flow with factor 8";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={tube.y,bundle.y,slow.y})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  tube.P = 7e6;
  tube.x_th = x_th;
  tube.G = 1000;
  bundle.P = 14e6;
  bundle.x_th = x_th;
  bundle.G = -2000;
  slow.P = 7e6;
  slow.x_th = x_th;
  slow.G = -100;
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Groeneveld2006LUT</code> while the thermodynamic quality rises from 0.7 to 1.2: the critical heat flux falls to 0 at a quality of 1
and stays 0 above it.</p>
<p>x[1]: 1000 kg/(m2.s) at 7 MPa. x[2]: -2000 kg/(m2.s) at 14 MPa with factor 1 for 12.5 mm (0.8) and factor 6 for a peak of 1.25 (0.8).
x[3]: -100 kg/(m2.s) at 7 MPa with factor 8, a quarter of the table value and three quarters of the pool boiling value times its factor.</p>
<p>Status: validated (reference: values of the look-up table at qualities of 0.7, 0.8, 0.9 and 1, read outside Modelica, times the factors; the values between them are interpolated).</p>
</html>"));
end CriticalHeatFlux_AboveSaturation;
