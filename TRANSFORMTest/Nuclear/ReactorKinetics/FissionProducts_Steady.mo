within TRANSFORMTest.Nuclear.ReactorKinetics;
model FissionProducts_Steady
  "Steady fission-product balances follow the steady Te-135 -> I-135 -> Xe-135 chain"
  extends TRANSFORM.Icons.Example;
  // Fission rate F = Q/w_f, w_f = 200 MeV, power ramped 1 -> 0.5 MW. Te-135 (yield 0.061) decays to
  // I-135 (yield 0), which decays to Xe-135 (yield 0.003); only Xe-135 absorbs (2.6e6 b). In steady state
  // each balance is production = loss:
  //   N_I  = 0.061*F/lambda_I
  //   N_Xe = 0.064*F/(lambda_Xe + sigma_Xe*phi)
  // fp: phi = Q/(w_f*SigmaF*V) with SigmaF = 1 1/m and V = 0.1 m3.
  // sm: phi = Q/(w_f*sigmaF_U*N_U), U-235 held at N_U by use_noGen (sigmaF_U = 587.3 b).
  // x[5]: the scaled amount of Xe-135 in fp, N_Xe/mC_nominal (mC_nominal = 1e-6).
  Modelica.Blocks.Sources.Ramp Q(height=-0.5e6, duration=100, offset=1e6) "Fission power";
  TRANSFORM.Nuclear.ReactorKinetics.Reactivity.FissionProducts fp(Q_fission=Q.y,
    traceDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    redeclare record Data = TRANSFORM.Nuclear.ReactorKinetics.Data.FissionProducts.fissionProducts_TeIXe_U235);
  TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix.Reactivity.Isotopes.Lumped.Isotopes_sparseMatrix sm(Q_fission=Q.y,
    traceDynamics=Modelica.Fluid.Types.Dynamics.SteadyState, use_noGen=true, mCs_start={0, 0, 0, 1.7e24},
    redeclare record Data = TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix.Data.Isotopes.Isotopes_TeIXeU);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={fp.mCs[2], fp.mCs[3], sm.mCs[2], sm.mCs[3], fp.mCs_scaled[3]});
  annotation (experiment(StopTime=100, __Dymola_NumberOfIntervals=100, Tolerance=1e-6, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Fission-product balances set to steady state (<code>traceDynamics = SteadyState</code>) in
<code>Reactivity.FissionProducts</code> and in <code>SparseMatrix...Lumped.Isotopes_sparseMatrix</code>, whose
fuel isotope <code>use_noGen</code> holds at its start amount. Iodine-135 and xenon-135 follow the steady
production-loss balance of the chain at every power. Status: validated (reference: the steady iodine and xenon
balances, e.g. Stacey, Nuclear Reactor Physics, chapter 6).</p>
</html>"));
end FissionProducts_Steady;
