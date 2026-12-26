within TRANSFORMTest.Media;
model SolubilityAndDiffusion_Coefficients "Coefficients of Henry's law, Sieverts' law and diffusion for two substances"
  extends TRANSFORM.Icons.Example;
  package Henry = TRANSFORM.Media.ClosureModels.HenrysLawCoefficient.Models;
  parameter SI.Time t_unit=1 "Unit of time";
  SI.Temperature T=700 + 300*time/t_unit "Temperature";
  Henry.ArrheniusEquation arrhenius_data(nC=2, T=T);
  Henry.ArrheniusEquation arrhenius(
    nC=2,
    T=T,
    use_RecordData=false,
    kHs0={2,0.5},
    Eas={20000,8000},
    betas={1,2});
  Henry.ExponentialTemperature_withT_reference exponential_data(
    nC=2,
    T=T,
    iTable={1,2});
  Henry.ExponentialTemperature_withT_reference exponential(
    nC=2,
    T=T,
    use_RecordData=false,
    kHs0={1e-6,2},
    Bs={0.004,-0.002},
    T_reference={800,900});
  Henry.GenericCoefficient henry(
    nC=2,
    T=T,
    kHs0={3e-6,2e-6*(1 + time/t_unit)});
  TRANSFORM.Media.ClosureModels.SievertsLawCoefficient.Models.GenericCoefficient sieverts(
    nC=2,
    T=T,
    kSs0={2,0.1 + 0.3*time/t_unit});
  TRANSFORM.Media.ClosureModels.SievertsLawCoefficient.Models.ArrheniusEquation vanadium(T=T, iTable={13}) "Hydrogen in vanadium";
  TRANSFORM.Media.ClosureModels.MassDiffusionCoefficient.Models.GenericCoefficient diffusion(
    nC=2,
    T=T,
    D_abs0={1e-9,4e-9*(1 + 2*time/t_unit)});
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=10, x={arrhenius_data.kHs[2]/1e-4,arrhenius.kHs[1]/1e-2,arrhenius.kHs[2],exponential_data.kHs[1]/1e-7,
      exponential_data.kHs[2]/1e-4,exponential.kHs[2],henry.kHs[2]/1e-6,sieverts.kSs[2],diffusion.D_abs[2]/1e-9,vanadium.kSs[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of models in <code>TRANSFORM.Media.ClosureModels</code> that give a coefficient for each of two substances, from 700 to 1000 K.</p>
<p>x[1]: <code>ArrheniusEquation</code> with its data for hydrogen in FLiNaK. x[2], x[3]: the same model with own coefficients and the exponents 1 and 2.
x[4], x[5]: <code>ExponentialTemperature_withT_reference</code> with its data for hydrogen and hydrogen fluoride in FLiBe. x[6]: the same model with own coefficients
and a reference temperature. x[7] to x[9]: <code>GenericCoefficient</code> of Henry's law, Sieverts' law and diffusion with a value that changes in time.
x[10]: <code>ArrheniusEquation</code> of Sieverts' law with its data for hydrogen in vanadium [mol/(m3.Pa^0.5)].
x[1], x[2], x[4], x[5], x[7] and x[9] are given in 1e-4, 1e-2, 1e-7, 1e-4 and 1e-6 mol/(m3.Pa) and in 1e-9 m2/s.</p>
<p>Status: validated (reference: the equations by hand, and for x[10] the values of Veleckis and Edwards quoted in INL/JOU-24-80797, Table II; the other data were not compared with a source).</p>
</html>"));
end SolubilityAndDiffusion_Coefficients;
