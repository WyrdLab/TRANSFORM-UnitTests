within TRANSFORMTest.Nuclear.ReactorKinetics;
model CoolantAbsorber_FuelVolume
  "Absorbers in the coolant get the neutron flux of the fuel: reactivity and absorption rate"
  extends TRANSFORM.Icons.Example;
  import RK = TRANSFORM.Nuclear.ReactorKinetics;
  parameter SI.Power Q=1e9 "Fission power";
  parameter SI.Volume V=5.3 "Fuel volume";
  parameter SI.Area sigmasA[2]={3840e-28,760e-28} "Absorption cross-sections";
  Real N[2]={1e24,2e24 + 3e24*time} "Atoms of both absorbers in the coolant";
  RK.Reactivity.FissionProducts products(
    nC_add=2,
    mCs_add=N,
    sigmasA_add_start=sigmasA,
    Q_fission=Q,
    Q_fission_start=Q,
    V=V,
    V_start=V,
    SigmaF_start=26,
    nu_bar_start=2.43);
  RK.PointKinetics_L1_powerBased kinetics(
    nC_add=2,
    mCs_add=N,
    sigmasA_add_start=sigmasA,
    Q_nominal=Q,
    specifyPower=true,
    V=V,
    SigmaF_start=26,
    nu_bar_start=2.43,
    rho_input=0.001);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={products.rhos_add[1],products.rhos_add[2],products.mC_gens_add[1],products.mC_gens_add[2],kinetics.rho})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the additional substances of <code>Reactivity.FissionProducts</code> and <code>PointKinetics_L1_powerBased</code>: two
absorbers in the coolant beside 5.3 m3 of fuel, the second one rising from 2e24 to 5e24 atoms.</p>
<p>x[1], x[2]: reactivity of the two. x[3], x[4]: their generation rate, negative. x[5]: total reactivity of the kinetics with 0.001 from
outside.</p>
<p>Status: validated (reference: absorption over neutrons from fission at one flux, <code>-sigma*N/(nu*SigmaF*V)</code>, by hand).</p>
</html>"));
end CoolantAbsorber_FuelVolume;
