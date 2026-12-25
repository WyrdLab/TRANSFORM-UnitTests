within TRANSFORMTest.Fluid.ClosureRelations;
model PhaseInterface_Transfer "Heat and mass through the surface between liquid water and steam, and droplets that leave the steam"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  package MT = TRANSFORM.Fluid.ClosureRelations.MassTransfer.Models.Lumped;
  SI.Temperature T_liquid=420 + 60*time "Below, then above the saturation temperature of the steam";
  Medium.ThermodynamicState state_liquid=Medium.setState_pT(30e5, T_liquid);
  Medium.ThermodynamicState state_vapor=Medium.setState_pT(10e5, 465);
  Medium.ThermodynamicState state_wet=Medium.setState_ph(10e5, 7e5 + 2.2e6*time) "From subcooled water to superheated steam";
  TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.Lumped.PhaseInterface.Alphas heat(
    redeclare package Medium = Medium,
    state_liquid=state_liquid,
    state_vapor=state_vapor,
    surfaceArea=2.5,
    alpha0=150) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  MT.PhaseInterface.Interface_GasKineticTheory kinetic(
    redeclare package Medium = Medium,
    state_liquid=state_liquid,
    state_vapor=state_vapor,
    surfaceArea=2.5,
    f=0.04) annotation (Placement(transformation(extent={{-40,30},{-20,50}})));
  MT.PhaseInterface.Interface_MassTransportCoefficient coefficient(
    redeclare package Medium = Medium,
    state_liquid=state_liquid,
    state_vapor=state_vapor,
    surfaceArea=2.5,
    alphaM0=0.003) annotation (Placement(transformation(extent={{0,30},{20,50}})));
  MT.ConstantTimeDelay droplets(
    redeclare package Medium = Medium,
    state=state_wet,
    m=30,
    tau=5) annotation (Placement(transformation(extent={{40,30},{60,50}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature liquid(use_port=true)
    annotation (Placement(transformation(extent={{-50,-10},{-30,10}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature vapor(T=465)
    annotation (Placement(transformation(extent={{50,-10},{30,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={heat.port_liquid.Q_flow,heat.port_vapor.Q_flow,kinetic.m_flow,coefficient.m_flow,droplets.m_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  liquid.T_ext = T_liquid;
  connect(liquid.port, heat.port_liquid) annotation (Line(points={{-30,0},{-10,0}}, color={191,0,0}));
  connect(vapor.port, heat.port_vapor) annotation (Line(points={{30,0},{10,0}}, color={191,0,0}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>HeatTransfer.Models.Lumped.PhaseInterface.Alphas</code> and, in <code>MassTransfer.Models.Lumped</code>,
<code>Interface_GasKineticTheory</code>, <code>Interface_MassTransportCoefficient</code> and <code>ConstantTimeDelay</code>. Steam at 10 bar
and 465 K over water that warms from 420 to 480 K, with a surface of 2.5 m2.</p>
<p>x[1], x[2]: heat flow from the liquid port and from the vapor port; it turns at 465 K. x[3]: mass flow from the vapor pressure and the
saturation pressure of the liquid; it turns from condensation to evaporation where the water reaches 453 K. x[4]: mass flow from the temperature
difference. x[5]: liquid that leaves a region of 30 kg within a time constant of 5 s, from all liquid to dry steam.</p>
<p>Status: validated (reference: the four formulas by hand, with the steam properties of CoolProp, which come from the same standard, IAPWS-IF97, as those of the test).</p>
</html>"));
end PhaseInterface_Transfer;
