within TRANSFORMTest.Nuclear.ReactorKinetics;
model SparseMatrix_ReactivityChange "Change of the reactivity from its start value, and mass of the isotopes"
  extends TRANSFORM.Icons.Example;
  import SM = TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix;
  parameter Real n_start[4]={2e18,3e21,4e20,1.9e24} "Atoms of Te-135, I-135, Xe-135 and U-235 at the start";
  SM.Reactivity.Isotopes.Lumped.Isotopes_sparseMatrix isotopes(
    redeclare record Data = SM.Data.Isotopes.Isotopes_TeIXeU,
    Q_fission=1.4e7,
    Q_fission_start=1.4e7,
    traceDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    mCs_start=n_start);
  Real drho=sum(isotopes.rhos) - sum(isotopes.rhos_start) "Change of the reactivity since the start";
  SI.Mass m[2]={isotopes.mCs[k]*isotopes.data.molarMass[k]/Modelica.Constants.N_A for k in 1:2} "Mass of Te-135 and I-135";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={drho,1e6*m[1],1e6*m[2]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=100000, Interval=500, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>rhos_start</code> of the isotope models in <code>SparseMatrix</code> and for the molar masses in <code>Isotopes_TeIXeU</code>, at a
constant power of 14 MW.</p>
<p>x[1]: reactivity of all isotopes less that at the start, 0 at first. x[2], x[3]: mass of Te-135 and I-135 in mg.</p>
<p>Status: validated (reference: the balances integrated outside Modelica; atomic masses of AME2020).</p>
</html>"));
end SparseMatrix_ReactivityChange;
