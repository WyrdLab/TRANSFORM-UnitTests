within TRANSFORMTest.Nuclear.ReactorKinetics;
model SparseMatrix_DecayChain "Isotope chain through operation, half power and shutdown, against its exact solution"
  extends TRANSFORM.Icons.Example;
  import SM = TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix;
  import Modelica.Fluid.Types.Dynamics;
  constant Integer nV=2 "# of volumes";
  parameter SI.Power Q0=5e7 "Full fission power";
  parameter SI.Time t_half=20000 "Time when the power falls to one half";
  parameter SI.Time t_off=80000 "Time of the shutdown";
  parameter Real n_U[nV]={2e25,3e25} "U-235 atoms in each volume";
  parameter Real SF[nV]={0.4,0.6} "Share of the power in each volume";
  SI.Power Q=if time < t_half then Q0 elseif time < t_off then 0.5*Q0 else 0 "Fission power";
  SM.Reactivity.Isotopes.Distributed.Isotopes_external_withDecayHeat_sparseMatrix volumes(
    redeclare record Data = SM.Data.Isotopes.Isotopes_TeIXeU,
    nV=nV,
    use_noGen=true,
    Q_fission=Q,
    SF_Q_fission=SF,
    mCs=1e20*n) "Fresh fuel in two volumes, U-235 held constant, balanced here";
  SM.Reactivity.Isotopes.Distributed.Isotopes_external_sparseMatrix burning(
    redeclare record Data = SM.Data.Isotopes.Isotopes_TeIXeU,
    Q_fission=Q,
    mCs=1e20*n_burning) "U-235 is consumed";
  parameter SM.Data.Isotopes.Isotopes_TeIXeU data;
  parameter Real n_equilibrium[4]=SM.Functions.Initial_FissionProducts(
      nC=4,
      phi=Q0/(data.w_f[1]*data.sigmasF[1]*n_U[1]),
      lambdas=data.lambdas,
      l_lambdas_col=data.l_lambdas_col,
      l_lambdas_count=data.l_lambdas_count,
      l_lambdas=data.l_lambdas,
      sigmasA=data.sigmasA,
      f_sigmasA_col=data.f_sigmasA_col,
      f_sigmasA_count=data.f_sigmasA_count,
      f_sigmasA=data.f_sigmasA,
      mCs_guess={1e20,1e20,1e20,n_U[1]},
      i_noGen={4}) "Equilibrium at full power";
  SM.Reactivity.Isotopes.Lumped.Isotopes_withDecayHeat_sparseMatrix lumped(
    redeclare record Data = SM.Data.Isotopes.Isotopes_TeIXeU,
    use_noGen=true,
    Q_fission=Q,
    traceDynamics=Dynamics.FixedInitial,
    mCs_start=n_equilibrium) "One volume with its own balance, from equilibrium";
  Real n[nV,4](start={{0,0,0,n_U[i]*1e-20} for i in 1:nV}, each fixed=true) "1e20 atoms in each volume";
  Real n_burning[1,4](start={{0,0,0,n_U[1]*1e-20}}, each fixed=true) "1e20 atoms";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={volumes.mCs[1, 2],volumes.mCs[2, 3],volumes.rhos[2, 3],volumes.Qs_near[2],volumes.Qs_far[2],burning.mCs[1, 4],
        lumped.mCs[3],lumped.rhos[3],lumped.Q_near + 2*lumped.Q_far})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  1e20*der(n) = volumes.mC_gens;
  1e20*der(n_burning) = burning.mC_gens;
  annotation (experiment(StopTime=200000, Interval=1000, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Isotopes_external_sparseMatrix</code>, <code>Isotopes_external_withDecayHeat_sparseMatrix</code>,
<code>Isotopes_withDecayHeat_sparseMatrix</code> and <code>SparseMatrix.Functions.Initial_FissionProducts</code>: the chain Te-135, I-135, Xe-135 at full power,
half power from 20 000 s and shutdown at 80 000 s.</p>
<p>x[1]: I-135 in the first volume of fresh fuel. x[2], x[3]: Xe-135 and its reactivity in the second volume. x[4], x[5]: decay heat of the second
volume that stays in the fuel, and that of its gamma rays. x[6]: U-235 that is consumed. x[7], x[8]: Xe-135 and its reactivity in fuel that was in equilibrium
at the start. x[9]: decay heat of this fuel, its gamma part counted twice.</p>
<p>Status: validated (reference: matrix exponential of the chain for each constant power, calculated outside the library).</p>
</html>"));
end SparseMatrix_DecayChain;
