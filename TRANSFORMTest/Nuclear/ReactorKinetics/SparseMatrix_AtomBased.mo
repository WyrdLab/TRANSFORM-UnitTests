within TRANSFORMTest.Nuclear.ReactorKinetics;
model SparseMatrix_AtomBased "Kinetics of flowing fuel with an isotope list: a step of reactivity in three volumes"
  extends TRANSFORM.Icons.Example;
  import RK = TRANSFORM.Nuclear.ReactorKinetics;
  parameter Integer nV=3 "# of volumes";
  parameter SI.Power Q0=5e7 "Fission power at the start";
  parameter SI.Time t_unit=1;
  parameter Real SF[nV]={0.2,0.5,0.3} "Share of the power in each volume";
  parameter Real n_U[nV]={2e24,4e24,3e24} "U-235 atoms in each volume";
  parameter Real n_Xe[nV]={4e18,3e18,2e18} "Xe-135 atoms in each volume at the start";
  parameter Real F0[nV]=SF*Q0/(200*1.6022e-13) "Fissions per second at the start";
  RK.SparseMatrix.PointKinetics_L1_atomBased_external_sparseMatrix kinetics(
    nV=nV,
    Q_nominal=Q0,
    Lambda_start=2e-4,
    includeDH=true,
    energyDynamics=TRANSFORM.Types.Dynamics.FixedInitial,
    N_external=1e16,
    rho_input=0.005,
    nFeedback=1,
    alphas_feedback={-2e-5},
    vals_feedback={600 + 5*time/t_unit},
    vals_feedback_reference={580},
    SF_Q_fission=SF,
    mCs_all={cat(
        1,
        n[i, :],
        {n_U[i]}) for i in 1:nV},
    redeclare model Reactivity = RK.SparseMatrix.Reactivity.Isotopes.Distributed.Isotopes_external_withDecayHeat_sparseMatrix (
      redeclare record Data = RK.SparseMatrix.Data.Isotopes.Isotopes_TeIXeU));
  parameter Real n0[nV,9]={cat(
      1,
      {kinetics.data.alphas[j]*kinetics.data.Beta*2.43*F0[i]/kinetics.data.lambdas[j] for j in 1:6},
      {0.061*F0[i]*19/log(2),1e20,n_Xe[i]}) for i in 1:nV} "Precursors and Te-135 in equilibrium with the power, I-135, Xe-135";
  Real n[nV,9](start=n0, each fixed=true, each nominal=1e18) "Atoms in each volume, balanced here; U-235 is held constant";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={kinetics.Q_fission,kinetics.Q_total,kinetics.Qs[2],kinetics.rho,sum(n[:, 5]),kinetics.mC_gens_all[1, 9],kinetics.mC_gens_all[
        3, 10]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  der(n) = kinetics.mC_gens_all[:, 1:9];
  annotation (experiment(StopTime=20, Interval=0.1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>PointKinetics_L1_atomBased_external_sparseMatrix</code> with
<code>Isotopes_external_withDecayHeat_sparseMatrix</code>: six precursor groups, the chain Te-135, I-135, Xe-135 and U-235 in three volumes with unequal
power and unequal fuel. At time 0 the reactivity from outside is larger than what the xenon takes; a feedback then lowers it steadily. A source of neutrons is
present.</p>
<p>x[1], x[2], x[3]: fission power, power with the decay heat that stays in the fuel, and the same in the second volume. x[4]: reactivity. x[5]: atoms of the fifth
precursor group. x[6]: net generation of Xe-135 in the first volume. x[7]: loss of U-235 in the third volume.</p>
<p>Status: validated (reference: the balances of neutrons, precursors and isotopes written separately and integrated with scipy).</p>
</html>"));
end SparseMatrix_AtomBased;
