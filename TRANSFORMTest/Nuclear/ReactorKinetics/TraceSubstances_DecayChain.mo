within TRANSFORMTest.Nuclear.ReactorKinetics;
model TraceSubstances_DecayChain
  "Decay chains from summary_traceSubstances when fission products, tritium contributors and corrosion products follow each other"
  extends TRANSFORM.Icons.Example;
  // A closed volume holds 1 (in 1e20 atoms) each of I-135, He-6 and Cr at the start and no other substance. Each amount follows
  //   dn[j]/dt = -lambdas[j]*n[j] + sum(lambdas[k]*n[k]*parents[j,k])
  // I-135 (6.6 h) decays to Xe-135 (9.1 h), He-6 (0.8 s) to Li-6; Cr is stable.
  TRANSFORM.Nuclear.ReactorKinetics.Data.summary_traceSubstances data(
    redeclare record Data_PG = TRANSFORM.Nuclear.ReactorKinetics.Data.PrecursorGroups.precursorGroups_6_TRACEdefault,
    redeclare record Data_FP = TRANSFORM.Nuclear.ReactorKinetics.Data.FissionProducts.fissionProducts_TeIXe_U235,
    redeclare record Data_TR = TRANSFORM.Nuclear.ReactorKinetics.Data.Tritium.FLiBe,
    redeclare record Data_CP = TRANSFORM.Nuclear.ReactorKinetics.Data.CorrosionProducts.corrosionProduct_1_Cr)
    "6 precursor groups; Te-135, I-135, Xe-135; Li-6, Li-7, Be-9, He-6; Cr"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  Real n[14](start={0,0,0,0,0,0,0,1,0,0,0,0,1,1}, each fixed=true) "Amounts";
  parameter SI.DecayConstant lambda_I=log(2)/(6.6*3600);
  parameter SI.DecayConstant lambda_Xe=log(2)/(9.1*3600);
  parameter SI.DecayConstant lambda_He=log(2)/0.8;
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=5,
    x={n[8],n[9],n[10],n[14],sum(n[1:7]) + sum(n[11:12])},
    x_reference={exp(-lambda_I*time),lambda_I/(lambda_Xe - lambda_I)*(exp(-lambda_I*time) - exp(-lambda_Xe*time)),
        1 - exp(-lambda_He*time),1,0})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  for j in 1:14 loop
    der(n[j]) = -data.lambdas[j]*n[j] + sum(data.lambdas[k]*n[k]*data.parents[j, k] for k in 1:14);
  end for;
  annotation (experiment(StopTime=72000, Interval=360, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test for <code>parents</code> of <code>TRANSFORM.Nuclear.ReactorKinetics.Data.summary_traceSubstances</code>
with all four kinds of substance in use: 20 h in a closed volume that holds iodine-135, helium-6 and stable
chromium at the start.</p>
<p>x[1]: iodine-135. x[2]: xenon-135. x[3]: lithium-6. x[4]: chromium, stable. x[5]: all substances that nothing produces, zero.</p>
<p>Status: validated (reference: the Bateman solution with half-lives of 6.6 h and 9.1 h, and the exponential decay of helium-6).</p>
</html>"));
end TraceSubstances_DecayChain;
