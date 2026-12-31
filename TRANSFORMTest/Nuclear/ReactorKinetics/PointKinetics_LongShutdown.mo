within TRANSFORMTest.Nuclear.ReactorKinetics;
model PointKinetics_LongShutdown "Two days below critical with a neutron source, then a rise of the power"
  extends TRANSFORM.Icons.Example;
  parameter SI.Power Q_nominal=1e8 "Power before the shutdown";
  TRANSFORM.Nuclear.ReactorKinetics.PointKinetics_L1_powerBased kinetics(
    Q_nominal=Q_nominal,
    Q_external=1e-3,
    rho_input=if time < 100 then 0 elseif time < 172900 then -0.05 else 0.001,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial);
  Real y=log10(max(1e-30, kinetics.Q_fission/Q_nominal)) "Fission power over that before the shutdown, logarithm";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=1, x={y})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=174000, Interval=100, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the power of <code>PointKinetics_L1_powerBased</code> after a long shutdown: a reactivity of -0.05 for two days, then +0.001. A neutron source holds the power
above zero, at the source over the missing reactivity.</p>
<p>x[1]: logarithm of the fission power over that before the shutdown.</p>
<p>Status: validated (reference: matrix exponential of the linear equations, calculated outside Modelica; at the end of the shutdown also the source over 0.05).</p>
</html>"));
end PointKinetics_LongShutdown;
