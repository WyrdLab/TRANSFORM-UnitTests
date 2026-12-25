within TRANSFORMTest.Nuclear;
model Dose_TissueAndGamma "Dose of an emitter in tissue that decays, and of a source of gamma rays that moves away"
  extends TRANSFORM.Icons.Example;
  parameter Real eV(unit="J")=1.602176634e-19 "Electronvolt";
  parameter SI.Time tau=2000 "Time constant of the activity in the tissue";
  parameter SI.Velocity v=0.002 "Velocity of the source";
  TRANSFORM.Nuclear.DoseCalculations.Dose_AlphaBetaTissue tissue(
    A=4e8*exp(-time/tau),
    E_bar=49.4e3*eV,
    D_start=1e-3,
    D(fixed=true)) "Electrons of C-14" annotation (Placement(transformation(extent={{-40,-10},{-20,10}})));
  TRANSFORM.Nuclear.DoseCalculations.Dose_GammaPointSource gamma(
    r=1.5 + v*time,
    C=3.7e11,
    E=661.7e3*0.851*eV,
    mu_rho=0.00326,
    D_start=2e-4,
    D(fixed=true)) "10 Ci of Cs-137" annotation (Placement(transformation(extent={{20,-10},{40,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={tissue.D,gamma.D}*1000)
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=3600, Interval=20, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Dose_AlphaBetaTissue</code> and <code>Dose_GammaPointSource</code> of <code>TRANSFORM.Nuclear.DoseCalculations</code>, one hour.</p>
<p>x[1]: dose in mGy of 4e8 Bq/kg of an emitter of electrons with 49.4 keV on average, whose activity falls with a time constant of 2000 s, on top of 1 mGy. x[2]: dose in mGy in water from 370 GBq of Cs-137 that
moves from 1.5 m to 8.7 m, on top of 0.2 mGy.</p>
<p>Status: validated (reference: both integrals by hand; mass energy-absorption coefficient of water at 662 keV from the tables of Hubbell and Seltzer, NIST).</p>
</html>"));
end Dose_TissueAndGamma;
