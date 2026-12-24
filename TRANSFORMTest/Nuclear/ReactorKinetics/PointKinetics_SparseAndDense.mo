within TRANSFORMTest.Nuclear.ReactorKinetics;
model PointKinetics_SparseAndDense "A step of reactivity with xenon, feedback, neutron source and decay heat, with an isotope list and with a macroscopic cross-section"
  extends TRANSFORM.Icons.Example;
  import RK = TRANSFORM.Nuclear.ReactorKinetics;
  import Modelica.Fluid.Types.Dynamics;
  parameter SI.Time t_ref=1 "Unit of time";
  parameter SI.Power Q0=5e7 "Fission power at the start";
  parameter Real n_U=2e24 "U-235 atoms";
  parameter Real n_FP[3]={8e18,1e20,4e18} "Atoms of Te-135, I-135 and Xe-135 at the start";
  parameter SI.Volume V=0.05 "Fuel volume";
  parameter SI.Area sigmaF=587.3e-28 "Fission cross-section of U-235";
  parameter SI.Area sigmaXe=2.6e-22 "Absorption cross-section of Xe-135";
  parameter Real rho0=0.0055 "Reactivity from outside with the isotope list";
  RK.SparseMatrix.PointKinetics_L1_powerBased_sparseMatrix sparse(
    Q_nominal=Q0,
    Q_fission_start=Q0,
    Lambda_start=1.5e-4,
    dLambda=5e-5,
    dBeta=2e-4,
    energyDynamics=TRANSFORM.Types.Dynamics.FixedInitial,
    Q_external=2e4,
    rho_input=rho0,
    nFeedback=1,
    alphas_feedback={-3e-5},
    vals_feedback={600 + 4*time/t_ref},
    vals_feedback_reference={590},
    redeclare record Data_DH = RK.Data.DecayHeat.decayHeat_11_TRACEdefault,
    redeclare model Reactivity = RK.SparseMatrix.Reactivity.Isotopes.Lumped.Isotopes_sparseMatrix (
        redeclare record Data = RK.SparseMatrix.Data.Isotopes.Isotopes_TeIXeU,
        mCs_start=cat(1, n_FP, {n_U}),
        use_noGen=true,
        traceDynamics=Dynamics.FixedInitial)) "Flux from the atoms of U-235, xenon counts in full";
  RK.PointKinetics_L1_powerBased dense(
    Q_nominal=Q0,
    Q_fission_start=Q0,
    Lambda_start=1.5e-4,
    dLambda=5e-5,
    dBeta=2e-4,
    energyDynamics=TRANSFORM.Types.Dynamics.FixedInitial,
    Q_external=2e4,
    rho_input=rho0 - sigmaXe*n_FP[3]/(2.43*sigmaF*n_U),
    nFeedback=1,
    alphas_feedback={-3e-5},
    vals_feedback={600 + 4*time/t_ref},
    vals_feedback_reference={590},
    redeclare record Data_DH = RK.Data.DecayHeat.decayHeat_11_TRACEdefault,
    redeclare record Data_FP = RK.Data.FissionProducts.fissionProducts_TeIXe_U235,
    V=V,
    SigmaF_start=sigmaF*n_U/V,
    nu_bar_start=2.43,
    mCs_start=n_FP) "The same fuel by its macroscopic cross-section, xenon counts with its change";
  RK.Reactivity.FissionProducts_withDecayHeat products(
    redeclare record Data = RK.Data.FissionProducts.fissionProducts_TeIXe_U235,
    Q_fission=dense.Q_fission,
    V=V,
    SigmaF_start=sigmaF*n_U/V,
    nu_bar_start=2.43,
    mCs_start=n_FP,
    traceDynamics=Dynamics.FixedInitial,
    dw_near_decay={0,1e-14,0},
    dw_far_decay={-2e-14,0,0}) "The same products with decay heat, two of the energies changed";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={sparse.Q_fission,sparse.Q_total,sparse.rho,sparse.reactivity.mCs[3],sparse.Cs[3],dense.Q_fission,dense.Q_total,products.Qs_near,products.Qs_far})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=40, Interval=0.2, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>SparseMatrix.PointKinetics_L1_powerBased_sparseMatrix</code>, which solves for the power, beside <code>PointKinetics_L1_powerBased</code> with the same fuel, and for
<code>Reactivity.FissionProducts_withDecayHeat</code>. The six precursor groups and eleven decay heat groups are in equilibrium with the power at the start; then a reactivity acts of which xenon takes a
part and a feedback takes more and more. Generation time and fraction of delayed neutrons are changed from their start values, and a source of neutrons is present. The neutron flux is so high that the xenon burns away
noticeably in 40 s.</p>
<p>x[1], x[2]: fission power, and total power with decay heat, with the isotope list. x[3]: its reactivity. x[4]: atoms of Xe-135. x[5]: third precursor group. x[6], x[7]: fission power and total power with the
macroscopic cross-section. x[8], x[9]: decay heat of the three fission products that stays in the fuel, and that of the gamma rays.</p>
<p>Status: validated (reference: the balances of power, precursors, decay heat groups and fission products written separately and integrated with scipy).</p>
</html>"));
end PointKinetics_SparseAndDense;
