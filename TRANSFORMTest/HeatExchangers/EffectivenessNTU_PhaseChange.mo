within TRANSFORMTest.HeatExchangers;
model EffectivenessNTU_PhaseChange "Effectiveness-NTU relations when one fluid boils or condenses"
  extends TRANSFORM.Icons.Example;
  package Relations = TRANSFORM.HeatExchangers.ClosureRelations.Models.EffectivenessNTU_Relations;
  parameter SI.Time t_ref=1 "Unit of time";
  Real NTU=0.3 + 3.7*time/t_ref "Given number of transfer units";
  Real epsilon=0.2 + 0.7*time/t_ref "Given effectiveness";
  Relations.ConcentricTube tube(C_1=1500, C_2=2000, C_r=0, counterflow=true, u=NTU) "Counter flow"
    annotation (Placement(transformation(extent={{-60,20},{-40,40}})));
  Relations.ShellAndTube shell(C_1=1500, C_2=2000, C_r=0, n=2, u=NTU) "Two shell passes"
    annotation (Placement(transformation(extent={{-10,20},{10,40}})));
  Relations.ConcentricTube tube_NTU(C_1=1500, C_2=2000, C_r=0, inputNTU=false, epsilonMethod=false, u=epsilon) "Parallel flow, NTU from the effectiveness"
    annotation (Placement(transformation(extent={{-60,-40},{-40,-20}})));
  Relations.ShellAndTube shell_NTU(C_1=1500, C_2=2000, C_r=0, n=3, inputNTU=false, epsilonMethod=false, u=epsilon) "Three shell passes, NTU from the effectiveness"
    annotation (Placement(transformation(extent={{-10,-40},{10,-20}})));
  Relations.Crossflow cross(C_1=40, C_2=2000, C_max_mixed=true, u=NTU) "Cross flow with a ratio of 0.02"
    annotation (Placement(transformation(extent={{40,20},{60,40}})));
  Relations.Crossflow cross_solved(C_1=40, C_2=2000, C_min_mixed=true, inputNTU=false, u=0.2 + 0.6*time/t_ref) "NTU from the formula for the effectiveness"
    annotation (Placement(transformation(extent={{40,-40},{60,-20}})));
  Relations.Crossflow unmixed(C_1=1500, C_2=2000, C_r=0, u=NTU) "Cross flow, both streams unmixed"
    annotation (Placement(transformation(extent={{-80,-90},{-60,-70}})));
  Relations.Crossflow maxMixed(C_1=1500, C_2=Modelica.Constants.inf, C_max_mixed=true, u=NTU) "Cross flow, infinite rate, larger rate mixed"
    annotation (Placement(transformation(extent={{-50,-90},{-30,-70}})));
  Relations.Crossflow minMixed(C_1=1500, C_2=2000, C_r=0, C_min_mixed=true, u=NTU) "Cross flow, smaller rate mixed"
    annotation (Placement(transformation(extent={{-20,-90},{0,-70}})));
  Relations.Crossflow maxMixed_NTU(C_1=1500, C_2=2000, C_r=0, C_max_mixed=true, inputNTU=false, epsilonMethod=false, u=epsilon) "Larger rate mixed, NTU from the effectiveness"
    annotation (Placement(transformation(extent={{10,-90},{30,-70}})));
  Relations.Crossflow minMixed_NTU(C_1=1500, C_2=2000, C_r=0, C_min_mixed=true, inputNTU=false, epsilonMethod=false, u=epsilon) "Smaller rate mixed, NTU from the effectiveness"
    annotation (Placement(transformation(extent={{40,-90},{60,-70}})));
  Relations.ConcentricTube parallel_small(C_1=10, C_2=2000, u=NTU) "Parallel flow with a ratio of 0.005"
    annotation (Placement(transformation(extent={{-80,60},{-60,80}})));
  Relations.ShellAndTube shell_small(C_1=2000, C_2=12, u=NTU) "One shell pass with a ratio of 0.006"
    annotation (Placement(transformation(extent={{-50,60},{-30,80}})));
  Relations.ConcentricTube parallel_small_NTU(C_1=2000, C_2=8, inputNTU=false, epsilonMethod=false, u=epsilon) "Parallel flow with a ratio of 0.004, NTU from the effectiveness"
    annotation (Placement(transformation(extent={{-20,60},{0,80}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=14, x={tube.epsilon,shell.epsilon,tube_NTU.NTU,shell_NTU.NTU,cross.epsilon,cross_solved.NTU,unmixed.epsilon,maxMixed.epsilon,minMixed.epsilon,maxMixed_NTU.NTU,minMixed_NTU.NTU,
        parallel_small.epsilon,shell_small.epsilon,parallel_small_NTU.NTU})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the effectiveness-NTU relations of all flow arrangements with a ratio of the
heat capacity rates of zero or close to it. A fluid that boils or condenses has an infinite heat capacity rate, so the ratio is zero.</p>
<p>x[1], x[2]: effectiveness of a concentric tube and of two shell passes, NTU 0.3 to 4. x[3], x[4]: NTU of a concentric tube and of three shell passes
from an effectiveness of 0.2 to 0.9. x[5]: cross flow, ratio 0.02, the larger rate mixed. x[6]: NTU of cross flow, ratio 0.02, the smaller rate mixed,
for an effectiveness of 0.2 to 0.8, with the formula for the effectiveness. x[7] to x[9]: effectiveness of cross flow with a ratio of zero, both streams unmixed, the larger rate mixed (here
the ratio follows from an infinite rate) and the smaller one. x[10], x[11]: NTU of the last two, from an effectiveness of 0.2 to 0.9.</p>
<p>x[12]: effectiveness of parallel flow, ratio 0.005, NTU 0.3 to 4. x[13]: one shell pass, ratio 0.006. x[14]: NTU of parallel flow, ratio 0.004, from an
effectiveness of 0.2 to 0.9.</p>
<p>Status: validated (reference: x[1] to x[4] and x[7] to x[11] 1 - exp(-NTU), the limit for every flow arrangement, and its inverse; x[5] and x[6] heat balance of a cross
flow with one stream mixed, integrated outside Modelica; x[12] to x[14] temperature equations of the streams, solved outside Modelica).</p>
</html>"));
end EffectivenessNTU_PhaseChange;
