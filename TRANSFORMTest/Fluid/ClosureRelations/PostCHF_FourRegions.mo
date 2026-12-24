within TRANSFORMTest.Fluid.ClosureRelations;
model PostCHF_FourRegions "Four regions of a heated pipe: where each coefficient acts, and the post-CHF coefficient"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  package HM = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
  parameter SI.Pressure p=70e5;
  parameter SI.Length D=0.012;
  parameter SI.Area crossArea=0.25*Modelica.Constants.pi*D^2;
  parameter Real G(unit="kg/(m2.s)") = 2500 "Mass flux";
  parameter Medium.SaturationProperties sat=Medium.setSat_p(p);
  parameter Medium.ThermodynamicState state=Medium.setState_ph(p, 0.4*Medium.bubbleEnthalpy(sat) + 0.6*Medium.dewEnthalpy(sat)) "Quality 0.6";
  HM.Alphas_TwoPhase_4Region regions(
    redeclare package Medium = Medium,
    alphas_SinglePhaseLiquid=[7],
    alphas_NucleateBoiling=[5000],
    alphas_PostCHF=[300],
    alphas_SinglePhaseVapor=[40],
    Var_smooth={0.9 + 0.1*time},
    states={state},
    vs={1},
    dimensions={D},
    crossAreas={crossArea},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas=[0.01],
    Ts_start={sat.Tsat}) "Given coefficients, default place of the changes" annotation (Placement(transformation(extent={{-40,20},{-20,40}})));
  HM.Alphas_TwoPhase_4Region postCHF(
    redeclare package Medium = Medium,
    nSurfaces=2,
    states={state},
    vs={-G/Medium.density(state)},
    dimensions={D},
    crossAreas={crossArea},
    dlengths={1},
    roughnesses={1e-5},
    surfaceAreas=[0.01,0.01],
    Ts_start={sat.Tsat}) "Default coefficients, downward flow, one wall hotter and one colder than saturation" annotation (Placement(transformation(extent={{-40,-40},{-20,-20}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall[3](T={sat.Tsat + 10,sat.Tsat + 250,sat.Tsat - 20}) annotation (Placement(transformation(extent={{20,-10},{40,10}})));
  Real alpha_forward, alpha_backward "Post-CHF coefficient of both flow directions";
  Real status_forward, status_backward "Limits of the correlation that the state is outside of";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={regions.alphas[1, 1],postCHF.alphas_PostCHF[1, 1],postCHF.alphas_PostCHF[1, 2],alpha_backward,status_forward,status_backward})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  (alpha_forward,status_forward) = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.PostCHF.alpha_Groeneveld(
    D, crossArea, G*crossArea, 0.6, 1.9e-5, 740, 36, 0.06, 1.1);
  (alpha_backward,status_backward) = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.PostCHF.alpha_Groeneveld(
    D, crossArea, -G*crossArea, 0.6, 1.9e-5, 740, 36, 0.06, 1.1);
  connect(wall[1].port, regions.heatPorts[1, 1]) annotation (Line(points={{40,0},{0,0},{0,30},{-20,30}}, color={191,0,0}));
  connect(wall[2].port, postCHF.heatPorts[1, 1]) annotation (Line(points={{40,0},{0,0},{0,-30},{-20,-30}}, color={191,0,0}));
  connect(wall[3].port, postCHF.heatPorts[1, 2]) annotation (Line(points={{40,0},{0,0},{0,-30},{-20,-30}}, color={191,0,0}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Alphas_TwoPhase_4Region</code> and <code>alpha_Groeneveld</code> with water at 70 bar.</p>
<p>x[1]: coefficient while the void fraction goes from 0.9 to 1, with 5000, 300 and 40 W/(m2.K) for boiling, post-CHF and vapor: it changes at 0.96
and 0.98. x[2], x[3]: post-CHF coefficient at a quality of 0.6 with a wall 250 K above and 20 K below saturation. x[4]: result of the function with
given properties and reversed flow. x[5], x[6]: its status, forward and reversed; the mass flux is inside the limits, the density ratio is not.</p>
<p>Status: validated (reference: mean of the two coefficients at each change, and Groeneveld's correlation by hand with the Prandtl number of vapor at
the wall temperature, not below saturation; steam properties of another code).</p>
</html>"));
end PostCHF_FourRegions;
