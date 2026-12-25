within TRANSFORMTest.HeatAndMassTransfer.HeatTransfer;
model Chen_Boiling "Chen's correlation for boiling in a tube, alone and in the five-region model"
  extends TRANSFORM.Icons.Example;
  package Water = Modelica.Media.Water.StandardWater;
  parameter SI.Length D=0.012 "Tube diameter";
  parameter Real G=1000 "Mass flux [kg/(m2.s)]";
  Real x=0.95*time "Steam quality";
  // Part 1: the function, with constant properties close to those of water at 70 bar
  SI.CoefficientOfHeatTransfer alpha "Boiling coefficient";
  Real X_inv "Inverse Martinelli parameter";
  Real F "Convection factor";
  Real S "Suppression factor";
  Real Re_tp "Two-phase Reynolds number";
  SI.CoefficientOfHeatTransfer alpha_old=
      TRANSFORM.Fluid.Pipes_Obsolete.ClosureModels.HeatTransfer.Functions.TwoPhase.Evaporation.alpha_Chen_TubeFlow(
      D, G, x, 740, 91e-6, 0.57, 5400, 0.0176, 36.5, 19e-6, 1.505e6, 10, 1e6) "The older copy of the function";
  SI.CoefficientOfHeatTransfer alpha_reverse=
      TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.NucleateBoiling.alpha_Chen_TubeFlow(
      D, -G, x, 740, 91e-6, 0.57, 5400, 0.0176, 36.5, 19e-6, 1.505e6, -5, -5e5) "Reversed flow, wall 5 K below saturation: convection only";
  // Part 2: the five-region model with water at 70 bar, wall 10 K above saturation
  parameter SI.Pressure p=70e5 "Pressure";
  parameter Water.SaturationProperties sat=Water.setSat_p(p) "Saturation";
  Water.ThermodynamicState states[1]={Water.setState_ph(p, (1 - x)*Water.bubbleEnthalpy(sat) + x*Water.dewEnthalpy(sat))};
  TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Alphas_TwoPhase_5Region heatTransfer(
    redeclare package Medium = Water,
    nHT=1,
    states=states,
    Ts_wall={sat.Tsat + 10},
    Ts_fluid={sat.Tsat - 8},
    vs={G/Water.density(states[1])},
    dimensions={D},
    crossAreas={Modelica.Constants.pi/4*D^2},
    dlengths={1},
    roughnesses={2.5e-5},
    x_CHF=1,
    dx_CHF=0.02) "Dryout moved to dry steam, so that boiling lasts" annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={F,S,alpha,alpha_old,heatTransfer.alphas[1],alpha_reverse})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  (alpha,X_inv,F,S,Re_tp) =
    TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.NucleateBoiling.alpha_Chen_TubeFlow(
    D, G, x, 740, 91e-6, 0.57, 5400, 0.0176, 36.5, 19e-6, 1.505e6, 10, 1e6);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>alpha_Chen_TubeFlow</code> and for the boiling region of
<code>HeatAndMassTransfer...Models.Alphas_TwoPhase_5Region</code>, for steam qualities from 0 to 0.95 at 70 bar.</p>
<p>x[1], x[2]: convection factor F and suppression factor S. x[3]: boiling coefficient. x[4]: the same from the older copy of the
function in <code>Fluid.Pipes_Obsolete</code>. x[5]: coefficient of the five-region model with water; its quality at dryout is set to 1
and the change to 0.02, so that it boils up to 0.96. x[6]: as x[3] with reversed flow and the wall 5 K below saturation, so without nucleate boiling.</p>
<p>Status: validated (reference: the equations of Chen, BNL 6672, 1962, with the fits of F and S listed by Ganesan et al.,
Int. J. Heat Mass Transfer 179, 2021, 121656, written out outside Modelica; for x[5] with the water properties of CoolProp).</p>
</html>"));
end Chen_Boiling;
