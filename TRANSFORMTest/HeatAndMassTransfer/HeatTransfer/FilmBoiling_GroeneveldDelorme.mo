within TRANSFORMTest.HeatAndMassTransfer.HeatTransfer;
model FilmBoiling_GroeneveldDelorme "Coefficient after dryout of Groeneveld and Delorme: water, a refrigerant, and the ends of its range"
  extends TRANSFORM.Icons.Example;
  model Point "The function with the saturation properties of a medium"
    replaceable package Medium = Modelica.Media.Water.StandardWater constrainedby Modelica.Media.Interfaces.PartialTwoPhaseMedium;
    parameter SI.Pressure p;
    input Real G(unit="kg/(m2.s)") "Mass flux";
    input Real x "Quality";
    input SI.TemperatureDifference dT "Wall above saturation";
    parameter SI.Length D=0.01;
    parameter Medium.SaturationProperties sat=Medium.setSat_p(p);
    parameter Medium.ThermodynamicState dew=Medium.setDewState(sat);
    function film = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.PostCHF.alpha_GroeneveldDelorme(redeclare package Medium = Medium);
    SI.CoefficientOfHeatTransfer alpha=film(
      D, G, x, p, sat.Tsat + dT, sat.Tsat, Medium.bubbleDensity(sat), Medium.dewDensity(sat), Medium.dynamicViscosity(dew), Medium.thermalConductivity(dew),
      Medium.specificHeatCapacityCp(dew), Medium.bubbleEnthalpy(sat), Medium.dewEnthalpy(sat));
  end Point;
  Point low(p=5e5, G=300, x=0.8, dT=20 + 480*time) "5 bar, wall 20 to 500 K above saturation";
  Point middle(p=70e5, G=1000, x=0.6, dT=20 + 480*time) "70 bar";
  Point high(p=160e5, G=2000, x=0.3, dT=20 + 480*time) "160 bar";
  Point quality(p=70e5, G=1000, x=-0.1 + 1.2*time, dT=200) "Quality of -0.1 to 1.1";
  Point reversing(p=70e5, G=1000 - 2000*time, x=0.6, dT=200) "Flow that stops at t = 0.5 and reverses";
  Point wall(p=70e5, G=1000, x=0.6, dT=-50 + 100*time) "Wall 50 K below to 50 K above saturation";
  Point refrigerant(redeclare package Medium = Modelica.Media.R134a.R134a_ph, p=10e5, G=400, x=0.8, dT=10 + 100*time) "R134a, which gives no heat capacity at saturation";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={low.alpha,middle.alpha,high.alpha,quality.alpha,reversing.alpha,wall.alpha,refrigerant.alpha})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>alpha_GroeneveldDelorme</code>, tube of 10 mm.</p>
<p>x[1] to x[3]: water at 5 bar, 300 kg/(m2.s) and a quality of 0.8, at 70 bar, 1000 kg/(m2.s) and 0.6, and at 160 bar, 2000 kg/(m2.s) and 0.3, while the wall goes from 20 to 500 K above
saturation. x[4]: quality of -0.1 to 1.1, which counts as 0.05 to 1. x[5]: a flow that stops and reverses. x[6]: a wall 50 K below to 50 K above saturation, which counts as at least 2 K
above it. x[7]: R134a at 10 bar with a wall 10 to 110 K above saturation.</p>
<p>Status: validated (reference: the correlation as printed in NUREG/CR-7023, solved outside Modelica with the vapor temperature from the enthalpy of vapor, and the properties of CoolProp).</p>
</html>"));
end FilmBoiling_GroeneveldDelorme;
