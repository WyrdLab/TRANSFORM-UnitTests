within TRANSFORMTest.Media.Fluids;
model CarbonDioxide_HeatedVessel "Carbon dioxide in a closed vessel, heated from a boiling mixture to above the critical point"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  package Medium = TRANSFORM.Media.Fluids.CarbonDioxide.CarbonDioxide_ph;
  parameter SI.Volume V=0.01 "Volume of the vessel";
  parameter SI.Density d_start=600 "Density of the mixture at the start";
  parameter SI.Temperature T_start=250 "Temperature of the mixture at the start";
  parameter SI.HeatFlowRate Q_flow=5000 "Heat flow into the vessel";
  Medium.BaseProperties medium(
    preferredMediumStates=true,
    p(start=Medium.pressure(Medium.setState_dT(d_start, T_start)), fixed=true),
    h(start=Medium.specificEnthalpy(Medium.setState_dT(d_start, T_start)), fixed=true)) "Fluid";
  SI.Mass m "Mass";
  SI.Energy U "Internal energy";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={medium.p/1e5,medium.T,medium.d,Medium.specificEntropy(medium.state)})
    "Pressure in bar, temperature, density, entropy"
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  m = V*medium.d;
  U = m*medium.u;
  der(m) = 0;
  der(U) = Q_flow;
  annotation (
    experiment(StopTime=200, Interval=2, Tolerance=1e-07, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>The pressure and the enthalpy are the state variables, so that the mass and the energy are kept only if the derivatives of the density are right. The mixture boils, becomes liquid as it fills the vessel, and passes the critical pressure.</p>
<ul>
<li>x[1], x[2], x[4]: pressure, temperature and entropy from the density at the start and the heat added.</li>
<li>x[3]: the density, which stays at 600 kg/m<sup>3</sup>.</li>
</ul>
<p>Status: validated (reference: CoolProp, equation of state of Span and Wagner).</p>
</html>"));
end CarbonDioxide_HeatedVessel;
