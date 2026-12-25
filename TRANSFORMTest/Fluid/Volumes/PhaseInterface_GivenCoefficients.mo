within TRANSFORMTest.Fluid.Volumes;
model PhaseInterface_GivenCoefficients "Heat and mass through the surface of water that warms under steam"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  package MT = TRANSFORM.Fluid.Volumes.ClosureModels.MassTransfer.PhaseInterface;
  Medium.ThermodynamicState state_liquid=Medium.setState_pT(30e5, 430 + 50*time) "Below, then above the saturation temperature of the steam";
  Medium.ThermodynamicState state_vapor=Medium.setState_pT(8e5, 460);
  SI.Area surfaceArea=1.5*(1 + time) "Surface, grows as in a vessel that widens";
  MT.ConstantHeatTransferCoefficient heat(redeclare package Medium = Medium, state_liquid=state_liquid, state_vapor=state_vapor, surfaceArea=surfaceArea, alpha0=140)
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  MT.ConstantMassTransportCoefficient coefficient(redeclare package Medium = Medium, state_liquid=state_liquid, state_vapor=state_vapor, surfaceArea=surfaceArea, alphaD0=0.003)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  MT.GasKineticTheory kinetic(redeclare package Medium = Medium, state_liquid=state_liquid, state_vapor=state_vapor, surfaceArea=surfaceArea, f=0.05)
    annotation (Placement(transformation(extent={{40,-10},{60,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={heat.Q_flow,coefficient.m_flow,kinetic.m_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the three models of <code>Fluid.Volumes.ClosureModels.MassTransfer.PhaseInterface</code>. Steam at 8 bar and 460 K over water that warms from
430 to 480 K; the surface grows from 1.5 to 3 m2.</p>
<p>x[1]: heat flow into the liquid, x[2]: mass flow in proportion to the temperature difference; both turn at 460 K. x[3]: mass flow from the vapor pressure and the
saturation pressure of the liquid; it turns from condensation to evaporation where the water reaches 443.6 K.</p>
<p>Status: validated (reference: the three formulas by hand, with the saturation pressure of IAPWS-IF97).</p>
</html>"));
end PhaseInterface_GivenCoefficients;
