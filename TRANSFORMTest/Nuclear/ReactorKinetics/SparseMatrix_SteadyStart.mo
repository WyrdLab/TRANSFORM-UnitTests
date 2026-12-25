within TRANSFORMTest.Nuclear.ReactorKinetics;
model SparseMatrix_SteadyStart "Isotopes in steady state at the start with a constant amount of fuel, then a change of power"
  extends TRANSFORM.Icons.Example;
  import SM = TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix;
  parameter Real n_U=2.6e24 "U-235 atoms";
  SI.Power Q=if time < 5000 then 3e7 else 1.2e7 "Fission power";
  SM.Reactivity.Isotopes.Lumped.Isotopes_withDecayHeat_sparseMatrix isotopes(
    redeclare record Data = SM.Data.Isotopes.Isotopes_TeIXeU,
    use_noGen=true,
    Q_fission=Q,
    Q_fission_start=3e7,
    traceDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    mCs_start={0,0,0,n_U}) "Fuel held constant";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={isotopes.mCs[1],isotopes.mCs[2],isotopes.mCs[3],isotopes.rhos[3],
      isotopes.phi,isotopes.phi*isotopes.mCs[4]/n_U})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=100000, Interval=500, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the isotope models of <code>SparseMatrix</code> with <code>use_noGen = true</code> and <code>SteadyStateInitial</code>: Te-135, I-135 and
Xe-135 start in balance with 2.6e24 atoms of U-235, which stay constant. The power falls from 30 to 12 MW at 5000 s.</p>
<p>x[1] to x[3]: atoms of Te-135, I-135 and Xe-135. x[4]: reactivity of Xe-135. x[5]: neutron flux. x[6]: flux times the U-235 atoms over their number at the start.</p>
<p>Status: validated (reference: balances solved by hand for the start and with the matrix exponential after it, outside the library).</p>
</html>"));
end SparseMatrix_SteadyStart;
