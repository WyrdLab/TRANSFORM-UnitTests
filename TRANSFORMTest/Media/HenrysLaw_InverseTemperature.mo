within TRANSFORMTest.Media;
model HenrysLaw_InverseTemperature "Henry's law coefficients of hydrogen and hydrogen fluoride in FLiBe from both exponential forms"
  extends TRANSFORM.Icons.Example;
  SI.Temperature T=700 + 400*time "Temperature";
  TRANSFORM.Media.ClosureModels.HenrysLawCoefficient.Models.ExponentialInverseTemperature inverse(nC=2, iTable={1,2}, T=T) "Data of the class";
  TRANSFORM.Media.ClosureModels.HenrysLawCoefficient.Models.ExponentialInverseTemperature own(nC=1, use_RecordData=false, kH0=2e-3, B=-1500, T=T) "Own coefficients";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={inverse.kHs[1]/1e-7,inverse.kHs[2]/1e-4,own.kHs[1]/1e-4})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>ExponentialInverseTemperature</code>, <code>kH0*exp(B/T)</code>, from 700 to 1100 K.</p>
<p>x[1], x[2]: hydrogen and hydrogen fluoride in FLiBe with the data of the class, in 1e-7 and 1e-4 mol/(m3.Pa). x[3]: own coefficients, in
1e-4 mol/(m3.Pa).</p>
<p>Status: validated (reference: at 800 and 1000 K the published relation <code>kH0*exp(B*T)</code> that <code>ExponentialTemperature</code> holds, by hand; own
coefficients by hand).</p>
</html>"));
end HenrysLaw_InverseTemperature;
