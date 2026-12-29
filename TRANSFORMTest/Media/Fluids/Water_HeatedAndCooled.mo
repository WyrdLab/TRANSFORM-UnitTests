within TRANSFORMTest.Media.Fluids;
model Water_HeatedAndCooled "Water from tables in closed vessels, heated from a boiling mixture and cooled again"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  model Vessel "Closed vessel with a heat flow into the fluid"
    package Medium = TRANSFORM.Media.Fluids.Water.Water_ph;
    parameter SI.Volume V=0.01 "Volume of the vessel";
    parameter SI.Density d_start "Density of the mixture at the start";
    parameter SI.Temperature T_start=400 "Temperature of the mixture at the start";
    parameter SI.HeatFlowRate Q_flow "Highest heat flow into the vessel";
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
    der(U) = Q_flow*cos(Modelica.Constants.pi*time/200);
  end Vessel;
  Vessel steam(d_start=20, Q_flow=8e3) "All of the liquid evaporates and condenses again";
  Vessel liquid(d_start=600, Q_flow=1.1e5) "The liquid fills the vessel, and the vapor forms again";
  Vessel critical(d_start=322, Q_flow=8e4) "Passes the critical point";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={steam.medium.p/1e5,steam.medium.T,liquid.medium.p/1e5,liquid.medium.T,critical.medium.p/1e5,critical.medium.T})
    "Pressure in bar and temperature of each vessel"
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (
    experiment(StopTime=200, Interval=2, Tolerance=1e-07, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>The heat flow is positive for 100 s and negative for 100 s, so that each vessel comes back to its start. The pressure and the enthalpy are the state variables: the mass and the energy are kept only if the derivatives of the density are right on both sides of the boiling line.</p>
<ul>
<li>x[1], x[2]: pressure in bar and temperature of 20 kg/m3: all liquid evaporates and condenses again.</li>
<li>x[3], x[4]: 600 kg/m3: the vapor disappears and forms again.</li>
<li>x[5], x[6]: 322 kg/m3, the critical density: the mixture passes the critical point.</li>
</ul>
<p>Both follow from the density at the start and the heat added.</p>
<p>Status: validated (reference: CoolProp, equation of state of Wagner and Pru&szlig;).</p>
</html>"));
end Water_HeatedAndCooled;
