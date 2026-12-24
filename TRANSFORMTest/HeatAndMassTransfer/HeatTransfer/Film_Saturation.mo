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
    states={mixture(0.95*time)},
    Ts_wall={sat.Tsat + 60},
    Ts_fluid={sat.Tsat},
    vs={900/Water.density(mixture(0.95*time))},
    dimensions={0.01},
    crossAreas={7.854e-5},
    dlengths={1},
    roughnesses={1e-5}) "Quality of 0 to 0.95" annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={liquid.h.mediums_film[1].d,liquid.h.alphas[1],vapor.h.mediums_film[1].d,vapor.h.alphas[1],wet.h.mediums_film[1].d,
        dry.h.mediums_film[1].d,supercritical.h.mediums_film[1].d,boiling.alphas[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the film temperature of the heat transfer models of <code>HeatAndMassTransfer</code> with water, a medium with two phases, at 70 bar.</p>
<p>x[1], x[2]: density of the film and heat transfer coefficient of liquid at 530 K while the wall warms to 680 K. x[3], x[4]: the same for vapor at 610 K while the wall
cools to 440 K. x[5], x[6]: density of the film of a mixture with a quality of 0.3 and 0.7 while the wall goes from 30 K below to 60 K above saturation. x[7]: density of the
film above the critical pressure. x[8]: coefficient of <code>Alphas_TwoPhase_5Region</code> with a wall 60 K above saturation while the quality rises from 0 to 0.95.</p>
<p>Status: validated (reference: the film at the mean of wall and fluid temperature, but at least 0.1 K on the fluid's side of saturation, with the properties of CoolProp,
and the correlations of Petukhov, Chen and Kon'kov written out outside Modelica).</p>
</html>"));
end Film_Saturation;
