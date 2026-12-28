within TRANSFORMTest.Media.Fluids;
model R134a_StoredPhase "Phase in a state of R134a from pressure and enthalpy, with and without smoothModel"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  package Medium = TRANSFORM.Media.Fluids.R134a.R134a_ph;
  package Medium_smooth = TRANSFORM.Media.Fluids.R134a.R134a_ph (smoothModel=true);
  parameter SI.AbsolutePressure p=8e5 "Pressure";
  SI.SpecificEnthalpy h=2e5 + 2.5e5*time "Enthalpy, from liquid through the mixture to vapor";
  Medium.ThermodynamicState state=Medium.setState_ph(p, h);
  Medium_smooth.ThermodynamicState state_smooth=Medium_smooth.setState_ph(p, h);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={state.phase,state_smooth.phase,state_smooth.d - state.d})
    "Stored phase by default and with smoothModel, difference of the densities"
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (
    experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>R134a of 8 bar is heated from liquid to vapor. The phase stored in a state is 1 for liquid and vapor and 2 for the mixture (x[1]). With <code>smoothModel = true</code> it is 0, not known, so that a change of phase starts no event (x[2]). The density is the same (x[3]).</p>
<p>Status: validated (reference: the enthalpies of saturated liquid and vapor at 8 bar of CoolProp; the definition of smoothModel).</p>
</html>"));
end R134a_StoredPhase;
