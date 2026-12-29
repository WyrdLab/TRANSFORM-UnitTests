within TRANSFORMTest.Media.Fluids;
model Water_StandardWater "Water from tables against the water of the Modelica Standard Library"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  package Medium = TRANSFORM.Media.Fluids.Water.Water_ph;
  package Standard = Modelica.Media.Water.StandardWater;
  model Difference "Differences between the two media at one pressure and enthalpy"
    input SI.AbsolutePressure p "Pressure";
    input SI.SpecificEnthalpy h "Specific enthalpy";
    Medium.ThermodynamicState a=Medium.setState_ph(p, h) "Water from tables";
    Standard.ThermodynamicState b=Standard.setState_ph(p, h) "Water of the Modelica Standard Library";
    Real T=Medium.temperature(a) - Standard.temperature(b) "Temperature in K";
    Real d=100*(Medium.density(a)/Standard.density(b) - 1) "Density in %";
    Real s=Medium.specificEntropy(a) - Standard.specificEntropy(b) "Entropy in J/(kg.K)";
    Real eta=100*(Medium.dynamicViscosity(a)/Standard.dynamicViscosity(b) - 1) "Viscosity in %";
    Real lambda=100*(Medium.thermalConductivity(a)/Standard.thermalConductivity(b) - 1) "Conductivity in %";
  end Difference;
  Difference low(p=1e5, h=20e3 + 4100e3*time) "1 bar, liquid to steam at about 1055 K";
  Difference high(p=155e5, h=50e3 + 3950e3*time) "155 bar, liquid to steam at about 1060 K";
  Difference supercritical(p=300e5, h=50e3 + 3750e3*time) "300 bar, liquid to about 1000 K";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=11, x={low.T,low.d,low.s,high.T,high.d,high.s,high.eta,high.lambda,supercritical.T,supercritical.d,supercritical.s})
    "Differences of temperature in K, density in %, entropy in J/(kg.K), viscosity and conductivity in %"
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (
    experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>The two media use different equations for the same substance: this medium the formulation for scientific use, <code>StandardWater</code> the industrial one. Both are compared at the same pressure and specific enthalpy, which also shows that their zeros of enthalpy and entropy are the same.</p>
<ul>
<li>x[1], x[2], x[3]: differences of temperature in K, density in % and entropy in J/(kg.K) at 1 bar.</li>
<li>x[4] to x[8]: the same at 155 bar, and those of viscosity and thermal conductivity in %.</li>
<li>x[9], x[10], x[11]: differences of temperature, density and entropy at 300 bar.</li>
</ul>
<p>Status: validated (reference: Modelica.Media.Water.StandardWater, IAPWS-IF97).</p>
</html>"));
end Water_StandardWater;
