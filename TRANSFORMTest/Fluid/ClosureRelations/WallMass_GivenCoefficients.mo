within TRANSFORMTest.Fluid.ClosureRelations;
model WallMass_GivenCoefficients "Two dissolved substances pass between water and wall with given coefficients"
  extends TRANSFORM.Icons.Example;
  package Water = Modelica.Media.Water.ConstantPropertyLiquidWater(extraPropertiesNames={"A","B"}) "Density 995.586 kg/m3";
  package MM = TRANSFORM.Fluid.ClosureRelations.MassTransfer.Models;
  parameter SI.DiffusionCoefficient D_ab[2]={2e-9,5e-9} "Diffusion coefficients of the substances in the water";
  parameter SI.MolarMass MMs[2]={0.02,0.05};
  parameter SI.Area areas[2]={0.1,0.3} "Wall of one pipe in each segment";
  Water.ThermodynamicState states[2]=Water.setState_pTX(fill(1e5, 2), {300,320});
  Real CsM[2,2]={{1e-4*(1 + time),2e-4},{3e-4,1.5e-4*(1 + time)}} "kg of substance in 1 kg of water";
  MM.DistributedPipe_TraceMass_1D.AlphasM alphas(redeclare package Medium = Water, nMT=2, nParallel=3, states=states, Ts_wall={300,320}, CsM_fluid=CsM, vs={1,-2},
    dimensions={0.02,0.03}, crossAreas={3e-4,7e-4}, dlengths={1.5,3}, roughnesses={1e-5,1e-5}, surfaceAreas=areas, CsM_start=zeros(2, 2), MMs=MMs,
    alphasM0={{1e-5,2.5e-5},{4e-5,3e-5}},
    redeclare model DiffusionCoeff = TRANSFORM.Media.ClosureModels.MassDiffusionCoefficient.Models.GenericCoefficient(D_abs0=D_ab))
    annotation (Placement(transformation(extent={{-40,60},{-20,80}})));
  MM.DistributedPipe_TraceMass_1D.Shs shs(redeclare package Medium = Water, nMT=2, nParallel=3, states=states, Ts_wall={300,320}, CsM_fluid=CsM, vs={1,-2},
    dimensions={0.02,0.03}, crossAreas={3e-4,7e-4}, dlengths={1.5,3}, roughnesses={1e-5,1e-5}, surfaceAreas=areas, CsM_start=zeros(2, 2), MMs=MMs,
    Shs0={{50,70},{60*(1 + time),90}}, use_DefaultDimension=false, dimensions0={0.004,0.006},
    redeclare model DiffusionCoeff = TRANSFORM.Media.ClosureModels.MassDiffusionCoefficient.Models.GenericCoefficient(D_abs0=D_ab))
    annotation (Placement(transformation(extent={{-40,20},{-20,40}})));
  MM.DistributedPipe_TraceMass_1D.Ideal ideal(redeclare package Medium = Water, nMT=2, nParallel=3, states=states, Ts_wall={300,320}, CsM_fluid=CsM, vs={1,-2},
    dimensions={0.02,0.03}, crossAreas={3e-4,7e-4}, dlengths={1.5,3}, roughnesses={1e-5,1e-5}, surfaceAreas=areas, CsM_start=zeros(2, 2), MMs=MMs)
    annotation (Placement(transformation(extent={{-40,-20},{-20,0}})));
  MM.DistributedPipe_TraceMass_1D_MultiTransferSurface.AlphasM one(redeclare package Medium = Water, nMT=2, nSurfaces=2, nParallel=3, states=states,
    Ts_wall=fill(300, 2, 2), CsM_fluid=CsM, vs={1,-2}, dimensions={0.02,0.03}, crossAreas={3e-4,7e-4}, dlengths={1.5,3}, roughnesses={1e-5,1e-5},
    surfaceAreas={{0.1,0.2},{0.3,0.5}}, CsM_start=zeros(2, 2), iC={2}, MMs={0.05}, alphasM0={{{1e-5},{2e-5}},{{3.5e-5},{4e-5}}})
    "Only the second substance passes" annotation (Placement(transformation(extent={{-40,-60},{-20,-40}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Mass.Concentration_multi C_alphas(nPorts=2, nC=2, C={{8,1},{2,9}})
    annotation (Placement(transformation(extent={{60,60},{40,80}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Mass.Concentration_multi C_shs(nPorts=2, nC=2, C={{8,1},{2,9}})
    annotation (Placement(transformation(extent={{60,20},{40,40}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Mass.Concentration_multi C_ideal(nPorts=2, nC=2, C={{8,1},{2,9}})
    annotation (Placement(transformation(extent={{60,-20},{40,0}})));
  TRANSFORM.HeatAndMassTransfer.Resistances.Mass.Plane layer[2](each nC=2, each L=0.001, crossArea={0.2,0.4}, each D_ab={1e-9,3e-9})
    "Layers outside the walls that have the concentration of the water" annotation (Placement(transformation(extent={{20,-20},{0,0}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Mass.Concentration C_one[2,2](each nC=1, C={{{8},{1}},{{2},{9}}})
    annotation (Placement(transformation(extent={{60,-60},{40,-40}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={alphas.massPorts[1].n_flow[1],alphas.massPorts[2].n_flow[2],alphas.mC_flows[2, 1],shs.massPorts[2].n_flow[1],
        shs.massPorts[1].n_flow[2]*time,ideal.nC_flows[1, 1],ideal.massPorts[2].C[2],one.massPorts[2, 2].n_flow[1],one.mC_flows[2, 1, 2]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(C_alphas.port, alphas.massPorts) annotation (Line(points={{40,70},{-20,70}}, color={0,140,72}));
  connect(C_shs.port, shs.massPorts) annotation (Line(points={{40,30},{-20,30}}, color={0,140,72}));
  connect(C_ideal.port, layer.port_a) annotation (Line(points={{40,-10},{17,-10}}, color={0,140,72}));
  connect(layer.port_b, ideal.massPorts) annotation (Line(points={{3,-10},{-20,-10}}, color={0,140,72}));
  connect(C_one.port, one.massPorts) annotation (Line(points={{40,-50},{-20,-50}}, color={0,140,72}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>AlphasM</code>, <code>Shs</code> and <code>Ideal</code> of <code>MassTransfer.Models.DistributedPipe_TraceMass_1D</code> and for
<code>AlphasM</code> of <code>DistributedPipe_TraceMass_1D_MultiTransferSurface</code>. Water with two substances of 20 and 50 g/mol in three parallel pipes with two
segments; two of the concentrations in the water double. The concentrations at the wall are in part higher and in part lower than those in the water.</p>
<p>x[1], x[2]: molar flow rates of all three pipes with given coefficients, x[3]: mass flow rate of one pipe. x[4], x[5]: molar flow rates with given Sherwood
numbers and lengths, x[5] times the time in seconds. x[6]: molar flow rate through a layer outside a wall that has the concentration of the water, x[7]: that concentration. x[8], x[9]: molar and
mass flow rate where only the second substance passes and each segment has two walls.</p>
<p>Status: validated (reference: transfer in proportion to the difference of the concentrations, by hand).</p>
</html>"));
end WallMass_GivenCoefficients;
