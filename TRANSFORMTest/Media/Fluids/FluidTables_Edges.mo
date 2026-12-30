within TRANSFORMTest.Media.Fluids;
model FluidTables_Edges "Fluids from tables: liquid at the lowest pressure with liquid, and surface tension next to the critical temperature"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  package CarbonDioxide = TRANSFORM.Media.Fluids.CarbonDioxide.CarbonDioxide_ph "Its tables have no liquid below 5.3 bar";
  package Fluid = TRANSFORM.Media.Fluids.Water.Water_ph (sigma_a={0.07298,-0.00078,-0.000175}, sigma_n={1.232,0.8634,0.3065})
    "With a surface tension that has negative terms, like that of benzene";
  SI.Temperature T=216.75 + 0.3*time "Temperature of the liquid, up to 0.07 K below its boiling point";
  SI.Density d=CarbonDioxide.density_pT(CarbonDioxide.p_liquid, T)*(1 - 1e-9) "Density of the liquid, with an error like that of a solver";
  CarbonDioxide.ThermodynamicState state=CarbonDioxide.setState_dT(d, T) "State from density and temperature";
  Real r=0.9 + 0.09999*time "Temperature divided by the critical temperature";
  Fluid.SaturationProperties sat(psat=Fluid.p_critical, Tsat=r*Fluid.T_critical) "Only its temperature is used";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={1e-3*CarbonDioxide.specificEnthalpy(state),1e3*Fluid.surfaceTension(sat)})
    "Specific enthalpy of the liquid and surface tension"
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (
    experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<ul>
<li>x[1]: specific enthalpy of liquid carbon dioxide at 5.3 bar in kJ/kg, from its density and temperature. The density is a little too small, as that of a solver can be; the state still has to be the liquid, not gas.</li>
<li>x[2]: surface tension in mN/m of a fluid whose correlation is negative just below the critical temperature. It has to be 0 there.</li>
</ul>
<p>Status: validated (reference: CoolProp for x[1], the correlation calculated by hand for x[2]).</p>
</html>"));
end FluidTables_Edges;
