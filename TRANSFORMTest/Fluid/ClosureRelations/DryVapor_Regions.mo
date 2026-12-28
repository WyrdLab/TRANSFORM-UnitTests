within TRANSFORMTest.Fluid.ClosureRelations;
model DryVapor_Regions "Region models of a boiling pipe fed with dry steam or with wet steam, and other cases near a quality of 1"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  package HM = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
  package HS = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D;
  parameter SI.Pressure p=60e5;
  parameter Real G(unit="kg/(m2.s)")=300 "Mass flux";
  parameter SI.Length D=0.02;
  parameter SI.Area A=0.25*Modelica.Constants.pi*D^2;
  Real x=1 + 0.25*time "Thermodynamic quality of the second segment";
  Real x_in=0.9 + 0.1*time "Quality of the first segment of the pipe between wet and dry";
  function mixture "State at a pressure and a quality"
    input SI.Pressure p;
    input Real x;
    output Medium.ThermodynamicState state;
  protected
    Medium.SaturationProperties sat=Medium.setSat_p(p);
  algorithm
    state := Medium.setState_ph(p, (1 - x)*Medium.bubbleEnthalpy(sat) + x*Medium.dewEnthalpy(sat));
  end mixture;
  Medium.ThermodynamicState state=mixture(p, x) "Second segment";
  parameter Medium.ThermodynamicState saturated=mixture(p, 1) "Dry steam at the inlet";
  parameter Medium.ThermodynamicState wet=mixture(p, 0.5) "Wet steam at the inlet";
  parameter Medium.ThermodynamicState above=mixture(p, 1.05);
  parameter Medium.ThermodynamicState supercritical=Medium.setState_pT(250e5, 720);
  Medium.ThermodynamicState between=mixture(p, x_in);
  HM.Alphas_TwoPhase_3Region dry3(redeclare package Medium = Medium, nHT=2, states={saturated,state},
    vs={G/Medium.density(saturated),G/Medium.density(state)}, dimensions=fill(D, 2), crossAreas=fill(A, 2), dlengths=fill(1, 2), roughnesses=fill(1e-5, 2),
    surfaceAreas=fill(0.01, 2, 1), Ts_start=fill(560, 2)) "Fed with dry steam";
  HM.Alphas_TwoPhase_4Region dry4(redeclare package Medium = Medium, nHT=2, states={saturated,state},
    vs={G/Medium.density(saturated),G/Medium.density(state)}, dimensions=fill(D, 2), crossAreas=fill(A, 2), dlengths=fill(1, 2), roughnesses=fill(1e-5, 2),
    surfaceAreas=fill(0.01, 2, 1), Ts_start=fill(560, 2)) "Fed with dry steam";
  HM.Alphas_TwoPhase_5Region dry5(redeclare package Medium = Medium, nHT=2, states={state,saturated},
    vs={-G/Medium.density(state),-G/Medium.density(saturated)}, dimensions=fill(D, 2), crossAreas=fill(A, 2), dlengths=fill(1, 2), roughnesses=fill(1e-5, 2),
    surfaceAreas=fill(0.01, 2, 1), Ts_start=fill(560, 2)) "Fed with dry steam from the other end";
  HS.Alphas_TwoPhase_3Region dry3_single(redeclare package Medium = Medium, nHT=2, states={saturated,state},
    vs={G/Medium.density(saturated),G/Medium.density(state)}, dimensions=fill(D, 2), crossAreas=fill(A, 2), dlengths=fill(1, 2), roughnesses=fill(1e-5, 2),
    surfaceAreas=fill(0.01, 2), Ts_start=fill(560, 2)) "Fed with dry steam";
  HS.Alphas_TwoPhase_5Region dry5_single(redeclare package Medium = Medium, nHT=2, states={saturated,state},
    vs={G/Medium.density(saturated),G/Medium.density(state)}, dimensions=fill(D, 2), crossAreas=fill(A, 2), dlengths=fill(1, 2), roughnesses=fill(1e-5, 2),
    surfaceAreas=fill(0.01, 2), Ts_start=fill(560, 2)) "Fed with dry steam";
  HM.Alphas_TwoPhase_3Region wet3(redeclare package Medium = Medium, nHT=2, states={wet,state},
    vs={G/Medium.density(wet),G/Medium.density(state)}, dimensions=fill(D, 2), crossAreas=fill(A, 2), dlengths=fill(1, 2), roughnesses=fill(1e-5, 2),
    surfaceAreas=fill(0.01, 2, 1), Ts_start=fill(560, 2)) "Fed with wet steam";
  HS.Alphas_TwoPhase_5Region wet5_single(redeclare package Medium = Medium, nHT=2, states={state,wet},
    vs={-G/Medium.density(state),-G/Medium.density(wet)}, dimensions=fill(D, 2), crossAreas=fill(A, 2), dlengths=fill(1, 2), roughnesses=fill(1e-5, 2),
    surfaceAreas=fill(0.01, 2), Ts_start=fill(560, 2)) "Fed with wet steam from the other end";
  HM.Alphas_TwoPhase_5Region between5(redeclare package Medium = Medium, nHT=2, states={between,above},
    vs={G/Medium.density(between),G/Medium.density(above)}, dimensions=fill(D, 2), crossAreas=fill(A, 2), dlengths=fill(1, 2), roughnesses=fill(1e-5, 2),
    surfaceAreas=fill(0.01, 2, 1), Ts_start=fill(560, 2)) "Inlet from wet to dry";
  HM.Alphas_TwoPhase_4Region cooler4(redeclare package Medium = Medium, nHT=2, states={above,wet},
    vs={-G/Medium.density(above),-G/Medium.density(wet)}, dimensions=fill(D, 2), crossAreas=fill(A, 2), dlengths=fill(1, 2), roughnesses=fill(1e-5, 2),
    surfaceAreas=fill(0.01, 2, 1), Ts_start=fill(560, 2)) "Wall from 3 K colder to 1 K hotter than the steam";
  HM.Alphas_TwoPhase_3Region cooler3(redeclare package Medium = Medium, nHT=2, states={wet,above},
    vs={G/Medium.density(wet),G/Medium.density(above)}, dimensions=fill(D, 2), crossAreas=fill(A, 2), dlengths=fill(1, 2), roughnesses=fill(1e-5, 2),
    surfaceAreas=fill(0.01, 2, 1), Ts_start=fill(560, 2)) "Wall from 3 K colder to 1 K hotter than the steam";
  TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Alphas_TwoPhase_5Region wall_dry(redeclare package Medium = Medium, nHT=2, states={saturated,state},
    Ts_wall={Medium.temperature(saturated) + 100,Medium.temperature(state) + 100}, Ts_fluid={Medium.temperature(saturated),Medium.temperature(state)},
    vs={G/Medium.density(saturated),G/Medium.density(state)}, dimensions=fill(D, 2), crossAreas=fill(A, 2), dlengths=fill(1, 2), roughnesses=fill(1e-5, 2)) "Model of HeatAndMassTransfer, fed with dry steam";
  TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Alphas_TwoPhase_5Region wall_wet(redeclare package Medium = Medium, nHT=2, states={wet,state},
    Ts_wall={Medium.temperature(wet) + 100,Medium.temperature(state) + 100}, Ts_fluid={Medium.temperature(wet),Medium.temperature(state)},
    vs={G/Medium.density(wet),G/Medium.density(state)}, dimensions=fill(D, 2), crossAreas=fill(A, 2), dlengths=fill(1, 2), roughnesses=fill(1e-5, 2)) "Model of HeatAndMassTransfer, fed with wet steam";
  HS.Alphas_TwoPhase_3Region wet3_single(redeclare package Medium = Medium, nHT=2, states={wet,state},
    vs={G/Medium.density(wet),G/Medium.density(state)}, dimensions=fill(D, 2), crossAreas=fill(A, 2), dlengths=fill(1, 2), roughnesses=fill(1e-5, 2),
    surfaceAreas=fill(0.01, 2), Ts_start=fill(560, 2)) "Fed with wet steam";
  HM.Alphas_TwoPhase_5Region cooler5(redeclare package Medium = Medium, nHT=2, states={above,wet},
    vs={-G/Medium.density(above),-G/Medium.density(wet)}, dimensions=fill(D, 2), crossAreas=fill(A, 2), dlengths=fill(1, 2), roughnesses=fill(1e-5, 2),
    surfaceAreas=fill(0.01, 2, 1), Ts_start=fill(560, 2)) "Wall from 3 K colder to 1 K hotter than the steam, fed with wet steam from the other end";
  HS.Alphas_TwoPhase_3Region middle3_single(redeclare package Medium = Medium, nHT=3, states={saturated,wet,state},
    vs={G/Medium.density(saturated),G/Medium.density(wet),G/Medium.density(state)}, dimensions=fill(D, 3), crossAreas=fill(A, 3), dlengths=fill(1, 3), roughnesses=fill(1e-5, 3),
    surfaceAreas=fill(0.01, 3), Ts_start=fill(560, 3)) "Wet in the middle only";
  HM.Alphas_TwoPhase_3Region high3(redeclare package Medium = Medium, states={supercritical}, vs={G/Medium.density(supercritical)},
    dimensions={D}, crossAreas={A}, dlengths={1}, roughnesses={1e-5}, surfaceAreas=[0.01], Ts_start={760}) "Above the critical pressure";
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall[2](each use_port=true) "Hot wall, wall near the temperature of the steam"
    annotation (Placement(transformation(extent={{20,-10},{0,10}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall_c(use_port=true);
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall_h(T=760);
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall_b(T=Medium.temperature(above) + 100);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=16, x={dry3.alphas[2, 1],dry4.alphas[2, 1],dry5.alphas[1, 1],dry3_single.alphas[2],dry5_single.alphas[2],
        wet3.alphas[2, 1],wet5_single.alphas[1],between5.alphas[2, 1],cooler4.alphas[1, 1],cooler3.alphas[2, 1],high3.alphas[1, 1],wall_dry.alphas[2],wall_wet.alphas[2],
        wet3_single.alphas[2],cooler5.alphas[1, 1],middle3_single.alphas[3]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  wall.T_ext = {Medium.temperature(saturated) + 100,Medium.temperature(state) + 100};
  wall_c.T_ext = Medium.temperature(above) - 3 + 4*time;
  connect(wall[1].port, dry3.heatPorts[1, 1]);
  connect(wall[2].port, dry3.heatPorts[2, 1]);
  connect(wall[1].port, dry4.heatPorts[1, 1]);
  connect(wall[2].port, dry4.heatPorts[2, 1]);
  connect(wall[2].port, dry5.heatPorts[1, 1]);
  connect(wall[1].port, dry5.heatPorts[2, 1]);
  connect(wall[1].port, dry3_single.heatPorts[1]);
  connect(wall[2].port, dry3_single.heatPorts[2]);
  connect(wall[1].port, dry5_single.heatPorts[1]);
  connect(wall[2].port, dry5_single.heatPorts[2]);
  connect(wall[1].port, wet3.heatPorts[1, 1]);
  connect(wall[2].port, wet3.heatPorts[2, 1]);
  connect(wall[2].port, wet5_single.heatPorts[1]);
  connect(wall[1].port, wet5_single.heatPorts[2]);
  connect(wall[1].port, between5.heatPorts[1, 1]);
  connect(wall_b.port, between5.heatPorts[2, 1]);
  connect(wall_c.port, cooler4.heatPorts[1, 1]);
  connect(wall[1].port, cooler4.heatPorts[2, 1]);
  connect(wall[1].port, cooler3.heatPorts[1, 1]);
  connect(wall_c.port, cooler3.heatPorts[2, 1]);
  connect(wall[1].port, wet3_single.heatPorts[1]);
  connect(wall[2].port, wet3_single.heatPorts[2]);
  connect(wall_c.port, cooler5.heatPorts[1, 1]);
  connect(wall[1].port, cooler5.heatPorts[2, 1]);
  connect(wall[1].port, middle3_single.heatPorts[1]);
  connect(wall[1].port, middle3_single.heatPorts[2]);
  connect(wall[2].port, middle3_single.heatPorts[3]);
  connect(wall_h.port, high3.heatPorts[1, 1]);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the region models <code>Alphas_TwoPhase_3Region</code>, <code>_4Region</code> and <code>_5Region</code> near a quality of 1, for water at 60 bar and 300 kg/(m2.s)
with a wall 100 K hotter. The quality of the segment that is looked at rises from 1 to 1.25.</p>
<p>x[1] to x[5]: pipes fed with dry saturated steam have the coefficient of vapor (3, 4 and 5 regions, the third with the flow reversed, then 3 and 5 regions with one surface).
x[6], x[7]: pipes fed with wet steam of a quality of 0.5 have the coefficient after dryout, which changes to that of vapor up to 1.2 (3 regions; 5 regions with one surface and the flow reversed).
x[8]: quality 1.05 behind an inlet whose quality rises from 0.9 to 1. x[9], x[10]: quality 1.05 at a wall from 3 K colder to 1 K hotter than the steam (4 and 3 regions).
x[11]: steam at 250 bar and 720 K, above the critical pressure, has the coefficient of vapor.</p>
<p>x[12], x[13]: the model of <code>HeatAndMassTransfer</code>, fed with dry and with wet steam. x[14]: as x[6], 3 regions with one surface. x[15]: as x[9], 5 regions. x[16]: 3 regions, wet in the middle segment only, which <code>x_low</code> does not see: the coefficient of vapor.</p>
<p>Status: validated (reference: the correlations of Dittus and Boelter and of Groeneveld and Delorme and their joins written out outside Modelica with the properties of CoolProp).</p>
</html>"));
end DryVapor_Regions;
