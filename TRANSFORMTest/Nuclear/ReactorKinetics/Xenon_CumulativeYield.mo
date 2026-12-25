within TRANSFORMTest.Nuclear.ReactorKinetics;
model Xenon_CumulativeYield "Xe-135 and Xe-135m of U-235 and Pu-239 at steady power add up to their cumulative yields"
  extends TRANSFORM.Icons.Example;
  import RK = TRANSFORM.Nuclear.ReactorKinetics;
  parameter SI.Power Q0=3e7 "Fission power before the shutdown";
  parameter SI.Volume V=1.7 "Fuel volume";
  parameter SI.Time t_off=20000 "Time of the shutdown";
  constant Integer iXe=3 "Index of Xe-135";
  constant Integer iXem=4 "Index of Xe-135m";
  model Fuel "Fuel volume that starts at equilibrium"
    extends RK.Reactivity.FissionProducts(
      redeclare record Data = RK.Data.FissionProducts.fissionProducts_cut6_U235_Pu239,
      SigmaF_start=5,
      traceDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial);
  end Fuel;
  SI.Power Q=if time < t_off then Q0 else 0 "Fission power";
  Fuel U(Q_fission=Q, Q_fission_start=Q0, V_start=V, fissionSources_start={1,0}, fissionTypes_start={{1,0},{1,0}}) "U-235, thermal";
  Fuel U_noA(Q_fission=Q, Q_fission_start=Q0, V_start=V, fissionSources_start={1,0}, fissionTypes_start={{1,0},{1,0}}, sigmasA_start=fill(0, 25))
    "U-235, thermal, no absorption";
  Fuel Pu(Q_fission=Q, Q_fission_start=Q0, V_start=V, fissionSources_start={0,1}, fissionTypes_start={{1,0},{1,0}}) "Pu-239, thermal";
  Fuel Pu_noA(Q_fission=Q, Q_fission_start=Q0, V_start=V, fissionSources_start={0,1}, fissionTypes_start={{1,0},{1,0}}, sigmasA_start=fill(0, 25))
    "Pu-239, thermal, no absorption";
  Fuel fast(Q_fission=Q, Q_fission_start=Q0, V_start=V, fissionSources_start={0.3,0.7}, fissionTypes_start={{0,1},{0,1}}, sigmasA_start=U.data.sigmasA_f)
    "30 % U-235 and 70 % Pu-239, fast";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={U.mCs[iXe],U_noA.mCs[iXe],Pu.mCs[iXe],Pu_noA.mCs[iXe],fast.mCs[iXe],U.mCs[iXem],
        Pu.mCs[iXem],fast.mCs[iXem]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=120000, Interval=1000, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the yields and decays of I-135, Xe-135m and Xe-135 in <code>fissionProducts_cut6_U235_Pu239</code>. A closed fuel volume starts at the
equilibrium of 30 MW, holds it until 20 000 s and is then shut down. At equilibrium all that feeds xenon-135, from fission and from its parents, must be its
cumulative yield; after the shutdown only the decay of iodine-135, 16.5 % of it by way of xenon-135m, makes more.</p>
<p>x[1], x[2]: Xe-135 of U-235 with thermal fission, with and without neutron absorption. x[3], x[4]: the same for Pu-239. x[5]: Xe-135 of 30 % U-235 and
70 % Pu-239 with fast fission. x[6], x[7], x[8]: Xe-135m of U-235 and Pu-239, thermal, and of the fast mixture.</p>
<p>Status: validated (reference: production equals loss with the cumulative yields, and the Bateman equations after the shutdown, calculated outside the
library; the branch of I-135 to Xe-135m from ENDF/B-VIII.0).</p>
</html>"));
end Xenon_CumulativeYield;
