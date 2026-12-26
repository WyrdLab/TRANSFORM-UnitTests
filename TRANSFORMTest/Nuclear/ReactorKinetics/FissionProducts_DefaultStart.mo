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
  record Groups "Two lumped groups, in which a decay can lead to an isotope of the same group"
    extends RK.Data.FissionProducts.PartialFissionProduct(
      extraPropertiesNames={"first","second"},
      fissionSourceNames={"U235"},
      fissionTypes={"thermal"},
      fissionYields={{{0.05}},{{0.01}}},
      lambdas={2e-3,5e-4},
      sigmasA={0,1e-21},
      parents=[[0.2,0]; [0.7,0.4]]);
  end Groups;
  RK.Reactivity.FissionProducts products(
    redeclare record Data = Products,
    Q_fission=Q,
    Q_fission_start=Q,
    V=V,
    V_start=V,
    SigmaF_start=15,
    traceDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial);
  RK.Reactivity.FissionProducts groups(
    redeclare record Data = Groups,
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
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={products.mCs[1],products.mCs[2],products.mCs[3],products.mCs[4],kinetics.fissionProducts.mCs[2],kinetics.fissionProducts.mCs[3],groups.mCs[1],groups.mCs[2]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1000, Interval=10, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Functions.Initial_FissionProducts</code>, the default start of <code>Reactivity.FissionProducts</code> and
<code>PointKinetics_L1_powerBased</code>, at a constant power of 400 MW. The first product decays to the second, which only absorbs neutrons;
the third does neither and starts from 0; the fourth decays, but nothing makes it.</p>
<p>x[1] to x[4]: atoms of the four products. x[5], x[6]: second and third product in the kinetics. x[7], x[8]: atoms of two lumped groups, in which 20 and 40 % of
the decays lead to the same group; they must not move.</p>
<p>Status: validated (reference: production equals loss for the first two, production times time for the third, by hand).</p>
</html>"));
end FissionProducts_DefaultStart;
