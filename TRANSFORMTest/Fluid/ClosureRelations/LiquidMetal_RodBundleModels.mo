within TRANSFORMTest.Fluid.ClosureRelations;
model LiquidMetal_RodBundleModels "Correlations for liquid metal along rod bundles and a power law, picked in the heat transfer model of a pipe"
  extends TRANSFORM.Icons.Example;
  package Medium = TRANSFORM.Media.Fluids.Sodium.ConstantPropertyLiquidSodium;
  package HM = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
  package HS = HM.BaseClasses.SinglePhase;
  parameter SI.Length D_h=0.004 "Hydraulic diameter of the channel";
  parameter SI.Temperature Ts[2]={650,700} "Sodium temperatures of the two segments";
  parameter SI.Temperature T_wall=720 "Wall temperature";
  Medium.ThermodynamicState states[2]=Medium.setState_pT({2e5,2e5}, Ts);
  SI.Velocity vs[2]={5*time,-3*time} "Forward and backward, from rest";
  HM.Nus_SinglePhase_2Region_modelBased borishanskii(redeclare package Medium = Medium,
    redeclare model Nus_region1 = HS.Nu_LiquidMetal_Borishanskii(PDratio=1.2), redeclare model Nus_region2 = HS.Nu_LiquidMetal_Borishanskii(PDratio=1.2),
    nHT=2, states=states, vs=vs, dimensions={D_h,D_h}, crossAreas={2e-5,2e-5}, dlengths={0.5,0.5}, roughnesses={1e-5,1e-5}, surfaceAreas={{0.01},{0.02}}, Ts_start=Ts)
    annotation (Placement(transformation(extent={{-40,70},{-20,90}})));
  HM.Nus_SinglePhase_2Region_modelBased graberRieger(redeclare package Medium = Medium,
    redeclare model Nus_region1 = HS.Nu_LiquidMetal_GraberRieger(PDratio=1.3), redeclare model Nus_region2 = HS.Nu_LiquidMetal_GraberRieger(PDratio=1.3),
    nHT=2, states=states, vs=vs, dimensions={D_h,D_h}, crossAreas={2e-5,2e-5}, dlengths={0.5,0.5}, roughnesses={1e-5,1e-5}, surfaceAreas={{0.01},{0.02}}, Ts_start=Ts)
    annotation (Placement(transformation(extent={{-40,30},{-20,50}})));
  HM.Nus_SinglePhase_2Region_modelBased fftf(redeclare package Medium = Medium,
    redeclare model Nus_region1 = HS.Nu_LiquidMetal_FFTF(PDratio=1.25), redeclare model Nus_region2 = HS.Nu_LiquidMetal_FFTF(PDratio=1.25),
    nHT=2, states=states, vs=vs, dimensions={D_h,D_h}, crossAreas={2e-5,2e-5}, dlengths={0.5,0.5}, roughnesses={1e-5,1e-5}, surfaceAreas={{0.01},{0.02}}, Ts_start=Ts)
    annotation (Placement(transformation(extent={{-40,-10},{-20,10}})));
  HM.Nus_SinglePhase_2Region_modelBased modifiedSchad(redeclare package Medium = Medium,
    redeclare model Nus_region1 = HS.Nu_LiquidMetal_modifiedSchad(PDratio=1.15), redeclare model Nus_region2 = HS.Nu_LiquidMetal_modifiedSchad(PDratio=1.15),
    nHT=2, states=states, vs=vs, dimensions={D_h,D_h}, crossAreas={2e-5,2e-5}, dlengths={0.5,0.5}, roughnesses={1e-5,1e-5}, surfaceAreas={{0.01},{0.02}}, Ts_start=Ts)
    annotation (Placement(transformation(extent={{-40,-50},{-20,-30}})));
  HM.Nus_SinglePhase_2Region_modelBased powerLaw(redeclare package Medium = Medium,
    redeclare model Nus_region1 = HS.Nu_PowerLaw(A=0, alpha=1, beta=1, D=5.5), redeclare model Nus_region2 = HS.Nu_PowerLaw(A=0.025, alpha=0.8, beta=0.75, D=7),
    nHT=2, states=states, vs=vs, dimensions={D_h,D_h}, crossAreas={2e-5,2e-5}, dlengths={0.5,0.5}, roughnesses={1e-5,1e-5}, surfaceAreas={{0.01},{0.02}}, Ts_start=Ts)
    annotation (Placement(transformation(extent={{-40,-90},{-20,-70}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall[5,2,1](each T=T_wall) annotation (Placement(transformation(extent={{40,-10},{20,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={borishanskii.Nus[1, 1],graberRieger.Nus[1, 1],fftf.Nus[2, 1],modifiedSchad.Nus[1, 1],powerLaw.Nus[1, 1],
        fftf.heatPorts[2, 1].Q_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(wall[1, :, :].port, borishanskii.heatPorts) annotation (Line(points={{20,0},{0,0},{0,80},{-20,80}}, color={191,0,0}));
  connect(wall[2, :, :].port, graberRieger.heatPorts) annotation (Line(points={{20,0},{0,0},{0,40},{-20,40}}, color={191,0,0}));
  connect(wall[3, :, :].port, fftf.heatPorts) annotation (Line(points={{20,0},{-20,0}}, color={191,0,0}));
  connect(wall[4, :, :].port, modifiedSchad.heatPorts) annotation (Line(points={{20,0},{0,0},{0,-40},{-20,-40}}, color={191,0,0}));
  connect(wall[5, :, :].port, powerLaw.heatPorts) annotation (Line(points={{20,0},{0,0},{0,-80},{-20,-80}}, color={191,0,0}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the liquid metal correlations and for <code>Nu_PowerLaw</code> in <code>Nus_SinglePhase_2Region_modelBased</code>. Sodium with constant properties
flows along rod bundles, forward in the first segment and backward in the second, from rest to 5 and 3 m/s.</p>
<p>x[1] to x[4]: Nusselt numbers of Borishanskii, Graber and Rieger, Kazimi and Carelli, and Schad (modified), each with a pitch-to-diameter ratio of its own.
x[5]: a power law with a constant, joined to a constant value for laminar flow. x[6]: heat flow of a wall with the correlation of Kazimi and Carelli.</p>
<p>Status: validated (reference: the published equations, calculated outside Modelica).</p>
</html>"));
end LiquidMetal_RodBundleModels;
