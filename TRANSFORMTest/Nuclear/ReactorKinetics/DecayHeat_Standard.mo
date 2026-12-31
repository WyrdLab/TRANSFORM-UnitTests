within TRANSFORMTest.Nuclear.ReactorKinetics;
model DecayHeat_Standard "Decay heat of the standard ANSI/ANS-5.1 in decayHeat_94_ANS, for each isotope and for a mixture"
  extends TRANSFORM.Icons.Example;
  import DH = TRANSFORM.Nuclear.ReactorKinetics.Data.DecayHeat;
  DH.decayHeat_94_ANS u235;
  DH.decayHeat_94_ANS u238(fissions={0,1,0,0});
  DH.decayHeat_94_ANS pu239(fissions={0,0,1,0});
  DH.decayHeat_94_ANS pu241(fissions={0,0,0,1});
  DH.decayHeat_94_ANS mixed(fissions={0.2,0.3,0.4,0.1}, captures=0.7);
  parameter SI.Time T=3e7 "Time of operation before the shutdown of x[5]";
  SI.Time t=10^time "Time after the fissions";
  Real pulse[4]=t*{sum(u235.efs .* u235.lambdas .* exp(-u235.lambdas*t)),sum(u238.efs .* u238.lambdas .* exp(-u238.lambdas*t)),
      sum(pu239.efs .* pu239.lambdas .* exp(-pu239.lambdas*t)),sum(pu241.efs .* pu241.lambdas .* exp(-pu241.lambdas*t))}
    .* {u235.w_f,u238.w_f,pu239.w_f,pu241.w_f}/1.602176634e-13 "Decay heat after one fission times the time in MeV";
  Real operation=sum(mixed.efs .* (1 .- exp(-mixed.lambdas*T)) .* exp(-mixed.lambdas*t)) "Decay heat over fission power";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x=cat(1, pulse, {operation}, pulse))
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=9, Interval=0.1, Tolerance=1e-06),
    Documentation(info="<html>
<p>Validation test for the decay heat record of the standard. The time of the run is the logarithm of the time after the fissions in s.</p>
<p>x[1] to x[4]: heat t seconds after one fission of U-235, U-238, Pu-239 and Pu-241, times t, in MeV. x[5]: decay heat over fission power after 3e7 s of operation of a mixture, with U-239 and Np-239.</p>
<p>x[6] to x[9]: the same as x[1] to x[4], compared with the sum over all fission products.</p>
<p>Status: validated (reference: x[1] to x[5] the sums of the standard, calculated outside Modelica, with LA-7452-MS, Tables XI and XII, for U-235 and Pu-239; x[6] to x[9] yields and decay data of all fission products in ENDF/B-VIII.0).</p>
</html>"));
end DecayHeat_Standard;
