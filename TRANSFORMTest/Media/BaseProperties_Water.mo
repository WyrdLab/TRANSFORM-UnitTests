within TRANSFORMTest.Media;
model BaseProperties_Water "Properties of water from BaseProperties1Phase and BaseProperties2Phase"
  extends TRANSFORM.Icons.Example;
  package Water = Modelica.Media.Water.StandardWater;
  parameter SI.Time t_ref=1 "Unit of time";
  Real s=time/t_ref "Input, from 0 to 1";
  parameter SI.Pressure p=70e5 "Pressure of the boiling water";
  TRANSFORM.Media.BaseProperties1Phase liquid(redeclare package Medium = Water, state=Water.setState_pT(150e5, 320 + 200*s)) "Liquid at 150 bar"
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Media.BaseProperties2Phase boiling(state=Water.setState_ph(p, 1e6 + 2e6*s), voidFraction(S=2.5)) "From cold liquid to superheated steam"
    annotation (Placement(transformation(extent={{0,-10},{20,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=10, x={liquid.h/1e6,liquid.d*liquid.T/liquid.p,liquid.cp,liquid.mu/1e-4,liquid.lambda,
      boiling.x_th,boiling.alphaV,boiling.d,boiling.T,boiling.mu/1e-4})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Media.BaseProperties1Phase</code> and <code>Media.BaseProperties2Phase</code> with the standard water of the Modelica Standard Library.</p>
<p>x[1] to x[5]: liquid at 150 bar from 320 to 520 K: enthalpy in MJ/kg, density times temperature over pressure, heat capacity, viscosity in 1e-4 Pa.s and thermal conductivity. x[6] to x[10]: water at 70 bar
from cold liquid to superheated steam: quality, which is below 0 in the liquid and above 1 in the steam, void fraction, density,
temperature and viscosity in 1e-4 Pa.s; that of a mixture is the value of the medium for its density without slip. The vapor moves 2.5 times as fast as the liquid.</p>
<p>Status: validated (reference: IAPWS formulations of CoolProp; quality from the enthalpies of the saturated states and void fraction from the slip ratio, by hand; viscosity of x[10] from the IAPWS equation of 1985, written out outside Modelica).</p>
</html>"));
end BaseProperties_Water;
