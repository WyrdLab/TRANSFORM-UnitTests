within TRANSFORMTest.Fluid.ClosureRelations;
model PhaseSeparation_BubblesAndDrops "Rise velocity of a small bubble, and droplets that fall out of steam"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  constant Medium.SaturationProperties sat[2]={Medium.setSat_p(1e5),Medium.setSat_p(70e5)} "Water at 1 and 70 bar";
  SI.Velocity v_closure[2]={TRANSFORM.Fluid.ClosureRelations.MassTransfer.Functions.v_Stokes(
      5e-5, Medium.bubbleDensity(sat[i]), Medium.dewDensity(sat[i]), Medium.dynamicViscosity(Medium.setBubbleState(sat[i]))) for i in 1:2}
    "Bubble of 0.05 mm";
  SI.Velocity v_volumes[2]={TRANSFORM.Fluid.Volumes.ClosureModels.MassTransfer.Evaporation.Functions.v_Stokes(
      5e-5, Medium.bubbleDensity(sat[i]), Medium.dewDensity(sat[i]), Medium.dynamicViscosity(Medium.setBubbleState(sat[i]))) for i in 1:2}
    "Bubble of 0.05 mm";
  Medium.ThermodynamicState state=Medium.setState_ph(5e5, 1.5e6 + 5e4*time) "Steam with less and less liquid";
  TRANSFORM.Fluid.Volumes.ClosureModels.MassTransfer.Condensation.PhaseSeparation_TerminalVelocity drops[2](
    redeclare each package Medium = Medium,
    each state=state,
    each V_fluid=3,
    L_c={2,8},
    each v_drop=0.5) "Two fall heights";
  TRANSFORM.Fluid.ClosureRelations.MassTransfer.Models.Lumped.Condensation_PhaseSeparation_TerminalVelocity lumped[2](
    redeclare each package Medium = Medium,
    each state=state,
    each V_fluid=3,
    each L_c=8,
    v_drop={0.5,2}) "Two velocities";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={v_closure[1],v_closure[2],v_volumes[1],v_volumes[2],drops[1].m_flow,drops[2].m_flow,lumped[1].m_flow,lumped[2].m_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=10, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the two <code>v_Stokes</code> functions and for <code>PhaseSeparation_TerminalVelocity</code> and
<code>Condensation_PhaseSeparation_TerminalVelocity</code>.</p>
<p>x[1], x[2]: velocity of a steam bubble of 0.05 mm in saturated water at 1 and 70 bar. x[3], x[4]: the same from the second function.
x[5] to x[8]: liquid that leaves 3 m3 of steam at 5 bar, whose enthalpy rises from 1.5 to 2 MJ/kg, for (velocity, height) = (0.5 m/s, 2 m),
(0.5 m/s, 8 m), (0.5 m/s, 8 m) and (2 m/s, 8 m).</p>
<p>Status: validated (reference: Stokes' law, and liquid mass times velocity over height, by hand with steam properties of another code).</p>
</html>"));
end PhaseSeparation_BubblesAndDrops;
