within TRANSFORMTest.HeatAndMassTransfer.HeatTransfer;
model Film_Saturation "The film at a wall stays liquid or vapor, like the fluid, when the wall passes the saturation temperature"
  extends TRANSFORM.Icons.Example;
  package Water = Modelica.Media.Water.StandardWater;
  model Wall "One segment of water along a wall"
    input Water.ThermodynamicState state;
    input SI.Temperature T_wall;
    TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Nus_SinglePhase_2Region h(
      redeclare package Medium = Water,
      nHT=1,
      states={state},
      Ts_wall={T_wall},
      Ts_fluid={Water.temperature(state)},
      vs={1500/Water.density(state)},
      dimensions={0.015},
      crossAreas={1.767e-4},
      dlengths={1},
      roughnesses={1e-5});
  end Wall;
  parameter Water.SaturationProperties sat=Water.setSat_p(70e5);
  function mixture "State at 70 bar and a quality"
    input Real x;
    output Water.ThermodynamicState state;
  protected
    Water.SaturationProperties sat=Water.setSat_p(70e5);
  algorithm
    state := Water.setState_ph(70e5, (1 - x)*Water.bubbleEnthalpy(sat) + x*Water.dewEnthalpy(sat));
  end mixture;
  Wall liquid(state=Water.setState_pT(70e5, 530), T_wall=530 + 150*time) "Heated, the mean of wall and fluid passes saturation at t = 0.386";
  Wall vapor(state=Water.setState_pT(70e5, 610), T_wall=610 - 170*time) "Cooled, the mean passes saturation at t = 0.6";
  Wall wet(state=mixture(0.3), T_wall=sat.Tsat - 30 + 90*time) "Mixture with less than half vapor";
  Wall dry(state=mixture(0.7), T_wall=sat.Tsat - 30 + 90*time) "Mixture with more than half vapor";
  Wall supercritical(state=Water.setState_pT(240e5, 620), T_wall=620 + 130*time) "No saturation: the mean of wall and fluid";
  TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Alphas_TwoPhase_5Region boiling(
    redeclare package Medium = Water,
    nHT=1,
    x_low=0,
    states={mixture(0.95*time)},
    Ts_wall={sat.Tsat + 60},
    Ts_fluid={sat.Tsat},
    vs={900/Water.density(mixture(0.95*time))},
    dimensions={0.01},
    crossAreas={7.854e-5},
    dlengths={1},
    roughnesses={1e-5}) "Quality of 0 to 0.95" annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  // Boiling has ended at a quality of 1, whatever x_CHF and dx_CHF are
  Water.ThermodynamicState steam=mixture(0.5 + 0.6*time) "Quality of 0.5 to 1.1";
  TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Alphas_TwoPhase_5Region cooled(
    redeclare package Medium = Water,
    nHT=1,
    states={steam},
    Ts_wall={Water.temperature(steam) - 20},
    Ts_fluid={Water.temperature(steam)},
    vs={900/Water.density(steam)},
    dimensions={0.01},
    crossAreas={7.854e-5},
    dlengths={1},
    roughnesses={1e-5},
    dx_CHF=0.15) "Wall 20 K colder, wide change" annotation (Placement(transformation(extent={{20,-10},{40,10}})));
  TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Alphas_TwoPhase_5Region slow(
    redeclare package Medium = Water,
    nHT=1,
    x_low=0,
    states={steam},
    Ts_wall={Water.temperature(steam) + 60},
    Ts_fluid={Water.temperature(steam)},
    vs={100/Water.density(steam)},
    dimensions={0.01},
    crossAreas={7.854e-5},
    dlengths={1},
    roughnesses={1e-5},
    dx_CHF=0.05) "Correlation above 0.9" annotation (Placement(transformation(extent={{50,-10},{70,10}})));
  // R134a, a medium without states for a pressure and a temperature within 1 K of saturation
  package R134a = Modelica.Media.R134a.R134a_ph;
  SI.Pressure p_r=8e5 + 6e5*time "Saturation at 304 to 326 K";
  R134a.ThermodynamicState liquid_r=R134a.setState_pT(p_r, 300);
  R134a.ThermodynamicState vapor_r=R134a.setState_pT(p_r, 340);
  parameter R134a.SaturationProperties sat_r=R134a.setSat_p(10e5);
  R134a.ThermodynamicState mixture_r=R134a.setState_ph(10e5, (1 - 0.95*time)*R134a.bubbleEnthalpy(sat_r) + 0.95*time*R134a.dewEnthalpy(sat_r));
  TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Nus_SinglePhase_2Region heated_r(
    redeclare package Medium = R134a,
    nHT=1,
    states={liquid_r},
    Ts_wall={370},
    Ts_fluid={300},
    vs={800/R134a.density(liquid_r)},
    dimensions={0.01},
    crossAreas={7.854e-5},
    dlengths={1},
    roughnesses={1e-5}) "Liquid at 300 K, the mean with the wall is vapor" annotation (Placement(transformation(extent={{-60,-50},{-40,-30}})));
  TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Nus_SinglePhase_2Region cooled_r(
    redeclare package Medium = R134a,
    nHT=1,
    states={vapor_r},
    Ts_wall={250},
    Ts_fluid={340},
    vs={200/R134a.density(vapor_r)},
    dimensions={0.01},
    crossAreas={7.854e-5},
    dlengths={1},
    roughnesses={1e-5}) "Vapor at 340 K, the mean with the wall is liquid" annotation (Placement(transformation(extent={{-20,-50},{0,-30}})));
  model Given "Coefficient of vapor after dryout"
    extends TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Alphas_TwoPhase_5Region(alphas_PostCHF=alpha_SinglePhase_Vapor);
  end Given;
  Given boiling_r(
    redeclare package Medium = R134a,
    nHT=1,
    states={mixture_r},
    Ts_wall={R134a.temperature(mixture_r) + 20},
    Ts_fluid={R134a.temperature(mixture_r)},
    vs={400/R134a.density(mixture_r)},
    dimensions={0.01},
    crossAreas={7.854e-5},
    dlengths={1},
    roughnesses={1e-5},
    alpha_TwoPhaseSaturated={5000},
    x_CHF=0.6) "Quality of 0 to 0.95, coefficient after dryout given" annotation (Placement(transformation(extent={{80,-10},{100,10}})));
  TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Alphas_TwoPhase_5Region default_r(
    redeclare package Medium = R134a,
    nHT=1,
    x_low=0,
    states={mixture_r},
    Ts_wall={R134a.temperature(mixture_r) + 20},
    Ts_fluid={R134a.temperature(mixture_r)},
    vs={400/R134a.density(mixture_r)},
    dimensions={0.01},
    crossAreas={7.854e-5},
    dlengths={1},
    roughnesses={1e-5},
    alpha_TwoPhaseSaturated={5000},
    x_CHF=0.6) "The same with the default coefficient after dryout" annotation (Placement(transformation(extent={{80,-40},{100,-20}})));
  Wall nearCritical(state=Water.setState_pT(200e5 + 20.5e5*time, 636), T_wall=666) "Liquid, the mean of 651 K is vapor: the limit fades out";
  Wall steamRich(state=mixture(0.9), T_wall=sat.Tsat + 0.03*time) "Mixture of much vapor with a wall just above saturation";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=16, x={liquid.h.mediums_film[1].d,liquid.h.alphas[1],vapor.h.mediums_film[1].d,vapor.h.alphas[1],wet.h.mediums_film[1].d,
        dry.h.mediums_film[1].d,supercritical.h.mediums_film[1].d,boiling.alphas[1],cooled.alphas[1],slow.alphas[1],
        heated_r.mediums_film[1].d,cooled_r.mediums_film[1].d,boiling_r.alphas[1],nearCritical.h.mediums_film[1].d,steamRich.h.mediums_film[1].d,default_r.alphas[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the film temperature of the heat transfer models of <code>HeatAndMassTransfer</code> with media that have two phases, water at 70 bar where nothing else is said.</p>
<p>x[1], x[2]: density of the film and heat transfer coefficient of liquid at 530 K while the wall warms to 680 K. x[3], x[4]: the same for vapor at 610 K while the wall
cools to 440 K. x[5], x[6]: density of the film of a mixture with a quality of 0.3 and 0.7 while the wall goes from 30 K below to 60 K above saturation. x[7]: density of the
film above the critical pressure. x[8]: coefficient of <code>Alphas_TwoPhase_5Region</code> with a wall 60 K above saturation while the quality rises from 0 to 0.95.</p>
<p>x[9], x[10]: the same model from a quality of 0.5 to 1.1, with a wall 20 K colder than the fluid and <code>dx_CHF</code> = 0.15, and at 100 kg/(m2.s), where the limit of 0.9 for
the default of <code>x_CHF</code> counts. x[11] to x[13]: R134a, which has no state for a pressure and a temperature within 1 K of saturation: density of the film of heated liquid
and of cooled vapor from 8 to 14 bar, and the coefficient of <code>Alphas_TwoPhase_5Region</code> at 10 bar with given coefficients for boiling and after dryout, there that of vapor; x[16]: the same with the default after dryout. x[14]: density of the film of liquid water with a mean temperature of
651 K from 200 to 220.5 bar, where the limit fades out near the critical pressure. x[15]: density of the film of a mixture with a quality of 0.9 with a wall 0 to 0.03 K above
saturation.</p>
<p>Status: validated (reference: the film at the mean of wall and fluid temperature, but on the fluid's side of saturation, by the distance that the mean is past it, from 0.1 to 1.05 K, with the properties of CoolProp,
and the correlations of Petukhov, Chen, Kon'kov and Groeneveld and Delorme written out outside Modelica).</p>
</html>"));
end Film_Saturation;
