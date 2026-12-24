within TRANSFORMTest.Fluid.ClosureRelations;
model BubbleTransport_TimeDelay "Bubbles that leave a liquid region and droplets that leave a vapor region within a time constant"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  package MT = TRANSFORM.Fluid.Volumes.ClosureModels.MassTransfer;
  Medium.ThermodynamicState state=Medium.setState_ph(10e5, 7e5 + 2.2e6*time) "From subcooled water to superheated steam";
  MT.Evaporation.ConstantTimeDelay bubbles(
    redeclare package Medium = Medium,
    state=state,
    m=800,
    tau=5) annotation (Placement(transformation(extent={{-40,-10},{-20,10}})));
  MT.Condensation.ConstantTimeDelay droplets(
    redeclare package Medium = Medium,
    state=state,
    m=30,
    tau=5) annotation (Placement(transformation(extent={{20,-10},{40,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={bubbles.m_flow,droplets.m_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the two <code>ConstantTimeDelay</code> models of <code>TRANSFORM.Fluid.Volumes.ClosureModels.MassTransfer</code>, with
water at 10 bar whose enthalpy rises from below saturated liquid to above saturated vapor, and a time constant of 5 s.</p>
<p>x[1]: vapor that leaves a region of 800 kg. x[2]: liquid that leaves a region of 30 kg.</p>
<p>Status: validated (reference: vapor or liquid mass over the time constant, by hand with steam properties of another code).</p>
</html>"));
end BubbleTransport_TimeDelay;
