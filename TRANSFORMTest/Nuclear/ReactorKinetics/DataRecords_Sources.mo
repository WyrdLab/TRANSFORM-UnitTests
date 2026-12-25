within TRANSFORMTest.Nuclear.ReactorKinetics;
model DataRecords_Sources "Data records of precursors, fission products, tritium and decay heat compared with published values"
  extends TRANSFORM.Icons.Example;
  package Data = TRANSFORM.Nuclear.ReactorKinetics.Data;
  Data.PrecursorGroups.precursorGroups_6_FLiBeFueledSalt pg_salt;
  Data.PrecursorGroups.precursorGroups_6_TRACEdefault pg_trace;
  Data.FissionProducts.fissionProducts_H3TeIXe_U235 fp;
  Data.FissionProducts.fissionProducts_TeIXe_U235 fp3;
  Data.FissionProducts.fissionProducts_91_U235_Pu239 fp91;
  TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix.Data.Isotopes.Isotopes_TeIXeU iso;
  Data.Tritium.FLiBe tr;
  Data.DecayHeat.decayHeat_11_TRACEdefault dh;
  SI.Time t=100*time "Time after the fissions, delayed neutrons";
  SI.Time t_dh=1e4*time^2 "Time after shutdown, decay heat";
  Real delayed[2]={sum(pg_salt.alphas .* exp(-pg_salt.lambdas*t)),sum(pg_trace.alphas .* exp(-pg_trace.lambdas*t))} "Share of the delayed neutrons still to come";
  Real delay[2]={sum(pg_salt.alphas ./ pg_salt.lambdas),sum(pg_trace.alphas ./ pg_trace.lambdas)} "Mean delay in s";
  Real halfLives[5]={log(2)/fp.lambdas[1],log(2)/fp.lambdas[2],log(2)/fp.lambdas[3],log(2)/fp.lambdas[4],log(2)/tr.lambdas[4]} "H-3, Te-135, I-135, Xe-135, He-6, in s";
  Real w_H3=fp.w_near_decay[1]/1.602176634e-16 "Mean beta energy of H-3 in keV";
  Real w_near[3]=fp.w_near_decay[2:4]/1.602176634e-16 "Electrons of Te-135, I-135 and Xe-135 in keV per decay";
  Real w_far[4]=fp.w_far_decay/1.602176634e-16 "Gamma rays of H-3, Te-135, I-135 and Xe-135 in keV per decay";
  Real perFission[3]={0.061,0.061,0.064} "Decays of Te-135, I-135 and Xe-135 per fission in equilibrium without neutron capture";
  Real chain[4]={fp3.w_near_decay*perFission,fp3.w_far_decay*perFission,iso.w_near_decay[1:3]*perFission,iso.w_far_decay[1:3]*perFission}/1.602176634e-16
    "Electrons and gamma rays of the chain in keV per fission";
  Real halfLife_Sb125=log(2)/fp91.lambdas[35] "In s";
  Real decayHeat=sum(dh.efs .* exp(-dh.lambdas*t_dh)) "Decay heat divided by the fission power before shutdown";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=23, x=cat(1, delayed, delay, halfLives, {w_H3,decayHeat}, w_near, w_far, chain, {halfLife_Sb125}))
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of the data records of the reactor kinetics models.</p>
<p>x[1] and x[2]: share of the delayed neutrons that are still to come 0 to 100 s after the fissions, for the six groups of precursorGroups_6_FLiBeFueledSalt and
precursorGroups_6_TRACEdefault. x[3] and x[4]: their mean delay in s.</p>
<p>x[5] to x[9]: half-lives of H-3, Te-135, I-135, Xe-135 and He-6 in s. x[10]: mean energy of the beta particle of H-3 in keV.</p>
<p>x[11]: decay heat from decayHeat_11_TRACEdefault 0 to 10000 s after a long operation, as a fraction of the fission power.</p>
<p>x[12] to x[14]: mean energy of the electrons in one decay of Te-135, I-135 and Xe-135 in keV. x[15] to x[18]: mean energy of the gamma rays of H-3, Te-135, I-135 and
Xe-135, all in fissionProducts_H3TeIXe_U235. x[19] to x[22]: energy of the electrons and of the gamma rays per fission, when the chain is in equilibrium, for
fissionProducts_TeIXe_U235 and Isotopes_TeIXeU. x[23]: half-life of Sb-125 in fissionProducts_91_U235_Pu239 in s.</p>
<p>Status: validated (reference: ENDF/B-VII.0 and Keepin's groups as tabulated in arXiv 1510.06276, Table 5; ENSDF for half-lives and the beta energy; ENDF/B-VIII.0 for x[12] to x[23]). x[11] regression-locked only.</p>
</html>"));
end DataRecords_Sources;
