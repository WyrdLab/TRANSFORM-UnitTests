within TRANSFORMTest.HeatExchangers;
model ShellAndTube_ShellPasses "Effectiveness-NTU relation of a shell and tube exchanger with several shell passes"
  extends TRANSFORM.Icons.Example;
  package Relations = TRANSFORM.HeatExchangers.ClosureRelations.Models.EffectivenessNTU_Relations;
  Real NTU=0.3 + 4.7*time "Given number of transfer units";
  Relations.ShellAndTube two(C_1=1, C_2=0.7, n=2, u=NTU) "Two shell passes"
    annotation (Placement(transformation(extent={{-60,20},{-40,40}})));
  Relations.ShellAndTube three(C_1=1, C_2=0.7, n=3, u=NTU) "Three shell passes"
    annotation (Placement(transformation(extent={{-10,20},{10,40}})));
  Relations.ShellAndTube balanced(C_1=1, C_2=1, n=2, u=NTU) "Two shell passes, equal heat capacity rates"
    annotation (Placement(transformation(extent={{40,20},{60,40}})));
  Relations.ShellAndTube balanced_NTU(
    C_1=0.7*1174,
    C_2=0.07*11740,
    n=2,
    inputNTU=false,
    epsilonMethod=false,
    u=0.2 + 0.4*time) "NTU of two shell passes with equal heat capacity rates from the effectiveness"
    annotation (Placement(transformation(extent={{-10,-40},{10,-20}})));
  Relations.ShellAndTube rounded(C_1=1.7*4200, C_2=5.1*1400, n=2, u=NTU)
    "Heat capacity rates that are equal only up to rounding"
    annotation (Placement(transformation(extent={{40,-40},{60,-20}})));
  Relations.ShellAndTube two_NTU(
    C_1=1,
    C_2=0.7,
    n=2,
    inputNTU=false,
    epsilonMethod=false,
    u=0.2 + 0.4*time) "NTU of two shell passes from the effectiveness"
    annotation (Placement(transformation(extent={{-60,-40},{-40,-20}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={two.epsilon,three.epsilon,balanced.epsilon,
        balanced_NTU.NTU,rounded.epsilon,two_NTU.NTU})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test for <code>ShellAndTube</code> with more than one shell pass and with equal heat capacity rates. NTU goes
from 0.3 to 5.</p>
<p>x[1], x[2]: effectiveness of two and three shell passes, ratio of the heat capacity rates 0.7. x[3]: two shell passes,
ratio 1. x[4]: NTU of two shell passes, ratio 1, from an effectiveness that goes from 0.2 to 0.6,
with the heat capacity rates 0.7*1174 and 0.07*11740 W/K.
x[5]: as x[3], with the heat capacity rates 1.7*4200 and 5.1*1400 W/K, which can differ from each other by rounding, as those of x[4]. x[6]: as x[4], ratio 0.7.</p>
<p>Status: validated (reference: the linear temperature equations of one shell with two tube passes, solved outside Modelica,
and the shells joined in counter flow by their energy balances).</p>
</html>"));
end ShellAndTube_ShellPasses;
