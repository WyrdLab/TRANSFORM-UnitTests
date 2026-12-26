within TRANSFORMTest.Nuclear.ReactorKinetics;
model Tritium_FromBeryllium
  "Beryllium in FLiBe makes helium-6, which decays to lithium-6 and so makes tritium"
  extends TRANSFORM.Icons.Example;
  import RK = TRANSFORM.Nuclear.ReactorKinetics;
  RK.Reactivity.FissionProducts_externalBalance_withTritium products(
    redeclare record Data = RK.Data.FissionProducts.fissionProducts_H3TeIXe_U235,
    redeclare record Data_TR = RK.Data.Tritium.FLiBe,
    nV=2,
    Q_fission=1e9,
    SF_Q_fission={0.25,0.75},
    Vs={1,0.5},
    SigmaF_start=2,
    dsigmasA_TR={0,0,5e-32,0},
    mCs=1e22*n,
    mCs_TR=1e22*n_TR);
  Real n[2,4](each start=0, each fixed=true) "1e22 atoms of H-3, Te-135, I-135 and Xe-135 in each volume";
  Real n_TR[2,4](start={{0,0,2e5,0},{0,0,1.5e5,0}}, each fixed=true) "1e22 atoms of Li-6, Li-7, Be-9 and He-6 in each volume";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={n_TR[1, 1],n_TR[2, 1],n_TR[2, 3]/1e5,sum(n[:, 1])})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  1e22*der(n) = products.mC_gens;
  1e22*der(n_TR) = products.mC_gens_TR;
  annotation (experiment(StopTime=2e8, Interval=1e6, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the path from Be-9 by way of He-6 and Li-6 to tritium, with the data <code>Data.Tritium.FLiBe</code> in
<code>Reactivity.FissionProducts_externalBalance_withTritium</code>: 2e27 and 1.5e27 atoms of Be-9 and no lithium in two volumes with 25 and 75 % of a constant fission
power of 1 GW, for 6.3 years. The input <code>dsigmasA_TR</code> raises the cross-section of Be-9 by 5e-4 b.</p>
<p>x[1], x[2]: Li-6 in the two volumes, in 1e22 atoms. It rises from zero to the balance between its source and its burn-up. x[3]: Be-9 in the second volume, in 1e27
atoms. x[4]: tritium in both volumes, in 1e22 atoms, from Li-6 and from fission, less its decay.</p>
<p>Status: validated (reference: matrix exponential of the balances of Be-9, He-6, Li-6 and tritium, calculated outside Modelica).</p>
</html>"));
end Tritium_FromBeryllium;
