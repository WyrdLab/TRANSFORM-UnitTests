within TRANSFORMTest.Media.Fluids;
model Cryogens_HeatedVessel "Helium, nitrogen, hydrogen and parahydrogen in closed vessels, heated from a boiling mixture to above the critical point"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  model Vessel "Closed vessel with a heat flow into the fluid"
    replaceable package Medium = Modelica.Media.Interfaces.PartialTwoPhaseMedium "Fluid";
    parameter SI.Volume V=0.01 "Volume of the vessel";
    parameter SI.Density d_start "Density of the mixture at the start";
    parameter SI.Temperature T_start "Temperature of the mixture at the start";
    parameter SI.HeatFlowRate Q_flow "Heat flow into the vessel";
    Medium.BaseProperties medium(
      preferredMediumStates=true,
      p(start=Medium.pressure(Medium.setState_dT(d_start, T_start)), fixed=true),
      h(start=Medium.specificEnthalpy(Medium.setState_dT(d_start, T_start)), fixed=true)) "Fluid";
    SI.Mass m "Mass";
    SI.Energy U "Internal energy";
  equation
    m = V*medium.d;
    U = m*medium.u;
    der(m) = 0;
    der(U) = Q_flow;
  end Vessel;
  Vessel helium(
    redeclare package Medium = TRANSFORM.Media.Fluids.Helium.Helium_ph,
    d_start=90,
    T_start=3.5,
    Q_flow=130) "Helium";
  Vessel nitrogen(
    redeclare package Medium = TRANSFORM.Media.Fluids.Nitrogen.Nitrogen_ph,
    d_start=400,
    T_start=90,
    Q_flow=2500) "Nitrogen";
  Vessel hydrogen(
    redeclare package Medium = TRANSFORM.Media.Fluids.Hydrogen.Hydrogen_ph,
    d_start=40,
    T_start=25,
    Q_flow=700) "Hydrogen";
  Vessel paraHydrogen(
    redeclare package Medium = TRANSFORM.Media.Fluids.ParaHydrogen.ParaHydrogen_ph,
    d_start=40,
    T_start=22,
    Q_flow=800) "Parahydrogen";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={helium.medium.p/1e5,helium.medium.T,nitrogen.medium.p/1e5,nitrogen.medium.T,hydrogen.medium.p/1e5,hydrogen.medium.T,paraHydrogen.medium.p/1e5,paraHydrogen.medium.T})
    "Pressure in bar and temperature of each fluid"
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (
    experiment(StopTime=200, Interval=2, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>The pressure and the enthalpy are the state variables, so that the mass and the energy are kept only if the derivatives of the density are right. Each fluid starts as a boiling mixture and passes its critical pressure.</p>
<ul>
<li>x[1], x[3], x[5], x[7]: pressure in bar of helium, nitrogen, hydrogen and parahydrogen.</li>
<li>x[2], x[4], x[6], x[8]: their temperatures.</li>
</ul>
<p>Both follow from the density at the start and the heat added.</p>
<p>Status: validated (reference: CoolProp, equations of state of Ortiz-Vega and others, Span and others, Leachman and others).</p>
</html>"));
end Cryogens_HeatedVessel;
