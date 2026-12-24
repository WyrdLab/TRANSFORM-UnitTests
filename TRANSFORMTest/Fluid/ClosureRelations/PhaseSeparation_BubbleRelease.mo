within TRANSFORMTest.Fluid.ClosureRelations;
model PhaseSeparation_BubbleRelease "Steam that leaves boiling water through its surface, from saturation to a high void fraction"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  parameter SI.Time t_end=1 "Length of the run";
  TRANSFORM.Fluid.ClosureRelations.MassTransfer.Models.Lumped.Evaporation_PhaseSeparation_Hypothesis lumped(
    redeclare package Medium = Medium,
    state=Medium.setState_ph(70e5, 1.25e6 + 2e5*time),
    Ac=2.5,
    d_e=5e-5) "70 bar, bubbles of 0.05 mm" annotation (Placement(transformation(extent={{-40,-10},{-20,10}})));
  TRANSFORM.Fluid.Volumes.ClosureModels.MassTransfer.Evaporation.PhaseSeparationHypothesis volumes(
    redeclare package Medium = Medium,
    state=Medium.setState_ph(20e5, 0.9e6 + 1e5*time),
    Ac=4,
    d_e=3e-5) "20 bar, bubbles of 0.03 mm" annotation (Placement(transformation(extent={{20,-10},{40,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={lumped.m_flow,volumes.m_flow,TRANSFORM.Fluid.Volumes.ClosureModels.MassTransfer.Evaporation.Functions.BubbleVelocity(
        alphaV=time/t_end,
        rho_v=5,
        Ac=2,
        v_bub=0.2)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Evaporation_PhaseSeparation_Hypothesis</code> and <code>PhaseSeparationHypothesis</code>, and for the function <code>BubbleVelocity</code>. The enthalpy of water at 70
and at 20 bar rises from just below saturation until most of the volume is steam.</p>
<p>x[1]: steam that leaves the water at 70 bar through 2.5 m2, with bubbles of 0.05 mm. x[2]: the same at 20 bar through 4 m2, with bubbles of
0.03 mm. Both are zero below saturation, grow with 1.9 times the void fraction up to one half, and nearly level off above it. x[3]: the function alone, for steam of 5 kg/m3 and bubbles that rise at
0.2 m/s through 2 m2, while the void fraction rises from 0 to 1.</p>
<p>Status: validated (reference: the formula of the source by hand, with the steam properties of CoolProp, which come from the same standard, IAPWS-IF97, as those of
the test).</p>
</html>"));
end PhaseSeparation_BubbleRelease;
