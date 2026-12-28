within TRANSFORMTest.HeatAndMassTransfer.HeatTransfer;
model CriticalQuality "Critical quality of Biasi, and the change from boiling to vapor at a low critical quality"
  extends TRANSFORM.Icons.Example;
  import F = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.CHF;
  package Water = Modelica.Media.Water.StandardWater;
  // Part 1: the correlation, for a boiling length that grows
  SI.Length L_B=0.2 + 2*time "Boiling length";
  Real x_low=F.Biasi_quality(3000, 70e5, L_B, 0.012, 1.505e6) "Low quality branch";
  Real x_low2=F.Biasi_quality(5000, 120e5, L_B, 0.015, 1.194e6) "Low quality branch, higher pressure";
  Real x_high=F.Biasi_quality(500, 50e5, 5*L_B, 0.012, 1.640e6) "High quality branch";
  Real x_slow=F.Biasi_quality(200, 30e5, 0.5 + L_B, 0.012, 1.795e6) "Small mass flux: high quality branch, although the other one gives more";
  // Part 2: the quality of water runs from -0.1 to 1.1
  Real x=-0.1 + 1.2*time "Thermodynamic quality";
  parameter SI.Pressure p=70e5 "Pressure";
  parameter SI.SpecificEnthalpy h_l=Water.bubbleEnthalpy(Water.setSat_p(p)) "Saturated liquid";
  parameter SI.SpecificEnthalpy h_v=Water.dewEnthalpy(Water.setSat_p(p)) "Saturated vapor";
  Water.ThermodynamicState state=Water.setState_ph(p, h_l + x*(h_v - h_l));
  model Region "Constant coefficients: 5000 in liquid, 40000 while boiling, 1000 after dryout and in vapor"
    input Water.ThermodynamicState state;
    TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Alphas_TwoPhase_5Region h(
      redeclare package Medium = Water,
      nHT=1,
      states={state},
      Ts_wall={Water.temperature(state) + 15},
      Ts_fluid={Water.temperature(state)},
      vs={5},
      dimensions={0.01},
      crossAreas={7.85e-5},
      dlengths={1},
      roughnesses={1e-5},
      alpha_SinglePhaseLiquid_lam={5000},
      alpha_SinglePhaseLiquid_turb={5000},
      alpha_TwoPhaseSaturated={40000},
      alphas_PostCHF={1000},
      alpha_SinglePhaseVapor_lam={1000},
      alpha_SinglePhaseVapor_turb={1000});
  end Region;
  Region early(state=state, h(x_CHF=0.3)) "Boiling ends at a quality of 0.3";
  Region late(state=state, h(x_CHF=0.9)) "Boiling ends at a quality of 0.9";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={x_low,x_low2,x_high,early.h.alphas[1],late.h.alphas[1],x_slow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.005, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Biasi_quality</code> with boiling lengths of 0.2 to 2.2 m, and for the regions of
<code>Alphas_TwoPhase_5Region</code> with constant coefficients while the quality of water at 70 bar rises from -0.1 to 1.1.</p>
<p>x[1], x[2]: critical quality where the low quality branch of the correlation decides. x[3]: where the high quality branch decides, with five
times the boiling length. x[4], x[5]: heat transfer coefficient with boiling that starts at qualities of -0.04 to 0 and ends at 0.3 and at 0.9, each within 0.1.
x[6]: critical quality at a mass flux of 200 kg/(m2.s), below 300 kg/(m2.s), where the high quality branch holds alone.</p>
<p>Status: validated (reference: x[1] to x[3] and x[6] the published critical heat flux solved with the heat balance of the tube outside Modelica;
x[4], x[5] the coefficient given for each region and the smooth step between them).</p>
</html>"));
end CriticalQuality;
