within TRANSFORMTest.Nuclear.ReactorKinetics;
model FissionProducts_DefaultStart
  "Default start of fission products when one of them neither decays nor absorbs neutrons"
  extends TRANSFORM.Icons.Example;
  import RK = TRANSFORM.Nuclear.ReactorKinetics;
  parameter SI.Power Q=4e8 "Fission power";
  parameter SI.Volume V=2 "Fuel volume";
  record Products "Four products, one of each kind"
    extends RK.Data.FissionProducts.PartialFissionProduct(
      extraPropertiesNames={"decays","absorbs","neither","notMade"},
      fissionSourceNames={"U235"},
      fissionTypes={"thermal"},
      fissionYields={{{0.06}},{{0.01}},{{0.05}},{{0}}},
      lambdas={2e-5,0,0,1e-4},
      sigmasA={0,5e-23,0,0},
      parents=[[0,0,0,0]; [1,0,0,0]; [0,0,0,0]; [0,0,0,0]]);
  end Products;
  RK.Reactivity.FissionProducts products(
    redeclare record Data = Products,
    Q_fission=Q,
    Q_fission_start=Q,
    V=V,
    V_start=V,
    SigmaF_start=15,
    traceDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial);
  RK.PointKinetics_L1_powerBased kinetics(
    redeclare record Data_FP = Products,
    Q_nominal=Q,
    specifyPower=true,
    V=V,
    SigmaF_start=15,
    traceDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={products.mCs[1],products.mCs[2],products.mCs[3],products.mCs[4],kinetics.fissionProducts.mCs[2],kinetics.fissionProducts.mCs[3]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1000, Interval=10, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Functions.Initial_FissionProducts</code>, the default start of <code>Reactivity.FissionProducts</code> and
<code>PointKinetics_L1_powerBased</code>, at a constant power of 400 MW. The first product decays to the second, which only absorbs neutrons;
the third does neither and starts from 0; the fourth decays, but nothing makes it.</p>
<p>x[1] to x[4]: atoms of the four products. x[5], x[6]: second and third product in the kinetics.</p>
<p>Status: validated (reference: production equals loss for the first two, production times time for the third, by hand).</p>
</html>"));
end FissionProducts_DefaultStart;
