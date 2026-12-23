within TRANSFORMTest.Nuclear.ReactorKinetics;
model Tritium_FromLithium
  "Lithium in FLiBe burns to tritium: each lithium-6 atom that is lost makes one tritium atom"
  extends TRANSFORM.Icons.Example;
  import RK = TRANSFORM.Nuclear.ReactorKinetics;
  RK.Reactivity.FissionProducts_externalBalance_withTritium products(
    redeclare record Data = RK.Data.FissionProducts.fissionProducts_H3TeIXe_U235,
    redeclare record Data_TR = RK.Data.Tritium.FLiBe,
    nV=2,
    Q_fission=5e8,
    SF_Q_fission={0.3,0.7},
    Vs={0.4,0.6},
    SigmaF_start=20,
    mCs=1e22*n,
    mCs_TR=1e22*n_TR);
  Real n[2,4](each start=0, each fixed=true) "1e22 atoms of H-3, Te-135, I-135 and Xe-135 in each volume";
  Real n_TR[2,4](start={{100,1e4,5000,0},{100,1e4,5000,0}}, each fixed=true) "1e22 atoms of Li-6, Li-7, Be-9 and He-6 in each volume";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={1e22*sum(n_TR[:, 1]),1e22*sum(n[:, 1]),sum(products.rhos_TR[:, 1])})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  1e22*der(n) = products.mC_gens;
  1e22*der(n_TR) = products.mC_gens_TR;
  annotation (experiment(StopTime=2e7, Interval=2e5, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the data <code>Data.Tritium.FLiBe</code> in <code>Reactivity.FissionProducts_externalBalance_withTritium</code>: 2e24
atoms of Li-6 and 2e26 of Li-7 in two volumes with 30 and 70 % of a constant fission power of 500 MW, for 231 days.</p>
<p>x[1]: Li-6 left. x[2]: tritium, from both lithium isotopes and from fission, less its decay. x[3]: reactivity of Li-6.</p>
<p>Status: validated (reference: exponential burn-up of Li-6 with 148.032 b in all, 148.026 b of which make tritium, and the tritium balance,
calculated outside the library).</p>
</html>"));
end Tritium_FromLithium;
