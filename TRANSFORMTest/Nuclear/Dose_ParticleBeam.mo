within TRANSFORMTest.Nuclear;
model Dose_ParticleBeam "Dose of a steady beam of protons and of one that fades"
  extends TRANSFORM.Icons.Example;
  parameter TRANSFORM.Units.StoppingPowerParticle dE_dx=-7.4e-10 "About 46 MeV over 1 cm, protons of 10 MeV in tissue";
  parameter SI.Density d=1040;
  parameter TRANSFORM.Units.NeutronFlux phi=2e12;
  parameter SI.Time tau=30 "Time constant of the beam that fades";
  TRANSFORM.Nuclear.DoseCalculations.Dose_ChargedParticleBeam steady(
    d=d,
    phi=phi,
    dE_dx=dE_dx,
    D(fixed=true));
  TRANSFORM.Nuclear.DoseCalculations.Dose_ChargedParticleBeam fading(
    d=d,
    phi=phi*exp(-time/tau),
    dE_dx=dE_dx,
    D_start=5,
    D(fixed=true));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={steady.D,fading.D})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=60, Interval=0.5, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>TRANSFORM.Nuclear.DoseCalculations.Dose_ChargedParticleBeam</code>: 2e8 protons per square centimeter and second on a thin
layer of tissue for one minute.</p>
<p>x[1]: dose of a steady beam. x[2]: dose of a beam that fades with a time constant of 30 s, on top of 5 Gy.</p>
<p>Status: validated (reference: fluence times energy loss per length over density, integrated by hand).</p>
</html>"));
end Dose_ParticleBeam;
