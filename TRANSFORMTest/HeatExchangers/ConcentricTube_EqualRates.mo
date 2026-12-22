within TRANSFORMTest.HeatExchangers;
model ConcentricTube_EqualRates "Effectiveness-NTU relation of counter flow with heat capacity rates equal up to rounding"
  extends TRANSFORM.Icons.Example;
  package Relations = TRANSFORM.HeatExchangers.ClosureRelations.Models.EffectivenessNTU_Relations;
  Real NTU=0.3 + 4.7*time "Given number of transfer units";
  Real epsilon=0.2 + 0.4*time "Given effectiveness";
  Relations.ConcentricTube rating(C_1=0.7*1174, C_2=0.07*11740, counterflow=true, u=NTU) "Effectiveness from NTU"
    annotation (Placement(transformation(extent={{-40,-10},{-20,10}})));
  Relations.ConcentricTube sizing(
    C_1=0.7*1174,
    C_2=0.07*11740,
    counterflow=true,
    inputNTU=false,
    epsilonMethod=false,
    u=epsilon) "NTU from the effectiveness"
    annotation (Placement(transformation(extent={{20,-10},{40,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=2,
    x={rating.epsilon,sizing.NTU},
    x_reference={NTU/(1 + NTU),epsilon/(1 - epsilon)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test for <code>ConcentricTube</code> in counter flow with the heat capacity rates 0.7*1174 and 0.07*11740
W/K, which are equal but can differ in the last digit after rounding.</p>
<p>x[1]: effectiveness for an NTU from 0.3 to 5. x[2]: NTU for an effectiveness from 0.2 to 0.6.</p>
<p>Status: validated (reference: NTU/(1 + NTU), the effectiveness of counter flow with equal heat capacity rates, and its inverse).</p>
</html>"));
end ConcentricTube_EqualRates;
