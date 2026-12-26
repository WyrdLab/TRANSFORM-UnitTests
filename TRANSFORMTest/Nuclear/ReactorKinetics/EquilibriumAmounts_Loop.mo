within TRANSFORMTest.Nuclear.ReactorKinetics;
model EquilibriumAmounts_Loop "Equilibrium amounts of isotopes that turn into each other"
  extends TRANSFORM.Icons.Example;
  import RK = TRANSFORM.Nuclear.ReactorKinetics;
  Real back=0.92*time "Decays of the second product that give the first one again";
  Real dense[2]=RK.Functions.Initial_FissionProducts(
      2, 1, 1, [0,back; 1,0], {1}, [1], 3.1e-11, 25, {0,0}, {{{0.04}},{{0.01}}}, {2e-4,5e-5}, {1,1}, 6e6, 0.3) "Decay to the second product and back";
  Real phi(unit="1/(m2.s)") = 1e17 + 1.7e18*time "Neutron flux";
  Real sparse[3]=RK.SparseMatrix.Functions.Initial_FissionProducts(
      nC=3,
      phi=phi,
      lambdas={0,1e-6,4e-5},
      l_lambdas_col={3},
      l_lambdas_count={0,1,0},
      l_lambdas={4e-5},
      sigmasA={600e-28,5e-24,0},
      f_sigmasA_col={1,2},
      f_sigmasA_count={0,1,1},
      f_sigmasA={0.06*500e-28,5e-24},
      mCs_guess={3e24,1e10,1e10},
      i_noGen={1}) "Capture that makes the third isotope, which decays to the second";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={dense[1],dense[2],sparse[2],sparse[3]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the two functions <code>Initial_FissionProducts</code> with data in which two isotopes turn into each other, so that the result needs many passes.</p>
<p>x[1], x[2]: two products at a fission power of 6 MW. The first decays to the second, and up to 92 % of the decays of the second give the first again. x[3], x[4]: two
isotopes beside fuel that stays constant. The first captures neutrons and becomes the second, which decays to the first; the neutron flux rises, until 90 % of the
first isotope is lost by capture.</p>
<p>Status: validated (reference: the balance of the two isotopes solved by hand).</p>
</html>"));
end EquilibriumAmounts_Loop;
