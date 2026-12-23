within TRANSFORMTest.Nuclear.ReactorKinetics;
model Xenon_PowerChange
  "Xenon after a power change and after shutdown, against the exact solution of the decay chain"
  extends TRANSFORM.Icons.Example;
  import RK = TRANSFORM.Nuclear.ReactorKinetics;
  parameter SI.Power Q0=8e8 "Full fission power";
  parameter SI.Volume V=3.12 "Fuel volume";
  parameter SI.Time t_half=4000 "Time when the power falls to one half";
  parameter SI.Time t_off=260000 "Time of the shutdown";
  SI.Power Q=if time < t_half then Q0 elseif time < t_off then 0.5*Q0 else 0 "Fission power";
  RK.Reactivity.FissionProducts one(
    redeclare record Data = RK.Data.FissionProducts.fissionProducts_TeIXe_U235,
    Q_fission=Q,
    Q_fission_start=Q0,
    V=V,
    V_start=V,
    SigmaF_start=10,
    traceDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "One volume with its own balance and its default start";
  RK.Reactivity.FissionProducts_externalBalance_withTritium two(
    redeclare record Data = RK.Data.FissionProducts.fissionProducts_TeIXe_U235,
    nV=2,
    Vs={0.5,0.5}*V,
    SF_Q_fission={0.3,0.7},
    Q_fission=Q,
    SigmaF_start=10,
    mCs=1e20*n) "Two volumes with unequal flux, balanced here";
  Real n[2,3](each start=1) "1e20 atoms of Te-135, I-135 and Xe-135 in each volume";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={one.mCs[2],one.mCs[3],one.rhos[3],1e20*sum(n[:, 3]),sum(two.rhos[:, 3])})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
initial equation
  der(n) = zeros(2, 3);
equation
  1e20*der(n) = two.mC_gens;
  annotation (experiment(StopTime=460000, Interval=2000, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the balance of <code>Reactivity.FissionProducts</code>, its default start, and the sources of
<code>Reactivity.FissionProducts_externalBalance_withTritium</code> with the data <code>fissionProducts_TeIXe_U235</code>: long operation at
800 MW, half the power from 4000 s, shutdown at 260 000 s. Xenon rises after both changes and falls again; its maximum after the shutdown is
2.0 times the amount at full power.</p>
<p>x[1], x[2]: iodine-135 and xenon-135, one volume. x[3]: reactivity of the xenon there. x[4], x[5]: xenon and its reactivity with the same
fuel in two volumes with 30 and 70 % of the power.</p>
<p>Status: validated (reference: matrix exponential of the chain Te-135, I-135, Xe-135 for each constant power, calculated outside the
library).</p>
</html>"));
end Xenon_PowerChange;
