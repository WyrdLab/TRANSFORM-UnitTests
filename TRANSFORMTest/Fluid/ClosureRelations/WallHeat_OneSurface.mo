within TRANSFORMTest.Fluid.ClosureRelations;
model WallHeat_OneSurface "Heat transfer with given coefficients and Nusselt numbers, turbulent, laminar and backward flow"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Air.SimpleAir "Constant heat capacity, viscosity and conductivity";
  package HM = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D;
  parameter SI.Temperature Ts[2]={300,325} "Gas temperatures of the two segments";
  parameter SI.Length Ds[2]={0.02,0.03} "Hydraulic diameters";
  parameter SI.Area areas[2]={0.01,0.04} "Wall of one pipe in each segment";
  parameter SI.Temperature Ts_wall[2]={350,310} "The first wall is warmer than the gas, the second one cooler";
  Medium.ThermodynamicState states[2]={Medium.setState_pTX(2e5, Ts[i], Medium.X_default) for i in 1:2};
  Real f=1 - 2*time "1 to -1";
  SI.Velocity vs[2]={15*f,7.5*f} "Turbulent, laminar, at rest and backward";
  HM.Alphas alphas(redeclare package Medium = Medium, nHT=2, nParallel=3, states=states, vs=vs, dimensions=Ds, crossAreas={3e-4,7e-4}, dlengths={0.5,1.5},
    roughnesses={1e-5,1e-5}, surfaceAreas=areas, Ts_start=Ts, CF={1.2,0.7}, alphas0={15*(2 - time),40.5})
    annotation (Placement(transformation(extent={{-40,60},{-20,80}})));
  HM.Nus nus(redeclare package Medium = Medium, nHT=2, nParallel=3, states=states, vs=vs, dimensions=Ds, crossAreas={3e-4,7e-4}, dlengths={0.5,1.5},
    roughnesses={1e-5,1e-5}, surfaceAreas=areas, Ts_start=Ts, Nus0={5*(2 - time),12}, use_DefaultDimension=false, dimensions0={0.004,0.007}, use_LambdaState=false,
    lambdas0={0.03,0.05})
    annotation (Placement(transformation(extent={{-40,20},{-20,40}})));
  HM.Nus_SinglePhase_2Region regions(redeclare package Medium = Medium, nHT=2, nParallel=3, states=states, vs=vs, dimensions=Ds, crossAreas={3e-4,7e-4},
    dlengths={0.5,1.5}, roughnesses={1e-5,1e-5}, surfaceAreas=areas, Ts_start=Ts, Nus_lam={4.36,3.66})
    annotation (Placement(transformation(extent={{-40,-20},{-20,0}})));
  HM.Ideal ideal(redeclare package Medium = Medium, nHT=2, nParallel=3, states=states, vs=vs, dimensions=Ds, crossAreas={3e-4,7e-4}, dlengths={0.5,1.5},
    roughnesses={1e-5,1e-5}, surfaceAreas=areas, Ts_start=Ts)
    annotation (Placement(transformation(extent={{-40,-60},{-20,-40}})));
  TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.Lumped.Ideal volume(redeclare package Medium = Medium, state=states[2], nParallel=5, nSurfaces=2, v=vs[2],
    dimension=0.03, crossArea=7e-4, surfaceAreas={0.01,0.02})
    annotation (Placement(transformation(extent={{-40,-100},{-20,-80}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature_multi wall_alphas(nPorts=2, T=Ts_wall) annotation (Placement(transformation(extent={{60,60},{40,80}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature_multi wall_nus(nPorts=2, T=Ts_wall) annotation (Placement(transformation(extent={{60,20},{40,40}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature_multi wall_regions(nPorts=2, T=Ts_wall) annotation (Placement(transformation(extent={{60,-20},{40,0}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature_multi wall_ideal(nPorts=2, T=Ts_wall) annotation (Placement(transformation(extent={{60,-60},{40,-40}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature_multi wall_volume(nPorts=2, T=Ts_wall) annotation (Placement(transformation(extent={{60,-100},{40,-80}})));
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Plane plate_ideal[2](each L=0.003, crossArea={0.02,0.05}, lambda={1.5*(1 + time),2.5})
    "Plates outside the walls that are at the gas temperature" annotation (Placement(transformation(extent={{20,-60},{0,-40}})));
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Plane plate_volume[2](each L=0.003, crossArea={0.02,0.05}, lambda={1.5*(1 + time),2.5})
    annotation (Placement(transformation(extent={{20,-100},{0,-80}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={alphas.heatPorts[1].Q_flow,alphas.Nus[1],nus.heatPorts[1].Q_flow,nus.alphas[1],regions.heatPorts[1].Q_flow,
        regions.heatPorts[2].Q_flow,regions.Nus[2],ideal.Q_flows[1],volume.Q_flows[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(wall_alphas.port, alphas.heatPorts) annotation (Line(points={{40,70},{-20,70}}, color={191,0,0}));
  connect(wall_nus.port, nus.heatPorts) annotation (Line(points={{40,30},{-20,30}}, color={191,0,0}));
  connect(wall_regions.port, regions.heatPorts) annotation (Line(points={{40,-10},{-20,-10}}, color={191,0,0}));
  connect(wall_ideal.port, plate_ideal.port_a) annotation (Line(points={{40,-50},{17,-50}}, color={191,0,0}));
  connect(plate_ideal.port_b, ideal.heatPorts) annotation (Line(points={{3,-50},{-20,-50}}, color={191,0,0}));
  connect(wall_volume.port, plate_volume.port_a) annotation (Line(points={{40,-90},{17,-90}}, color={191,0,0}));
  connect(plate_volume.port_b, volume.heatPorts) annotation (Line(points={{3,-90},{-20,-90}}, color={191,0,0}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Alphas</code>, <code>Nus</code>, <code>Nus_SinglePhase_2Region</code> and <code>Ideal</code> of
<code>HeatTransfer.Models.DistributedPipe_1D</code> and for <code>Lumped.Ideal</code>. Air at 2 bar in three parallel pipes with two segments; the
flow falls to zero at 0.5 s and is reversed after it.</p>
<p>x[1], x[2]: heat flow of all three pipes and Nusselt number with a coefficient that falls. x[3], x[4]: heat flow and coefficient with a Nusselt number, a length
and a conductivity of their own. x[5], x[6]: heat flow of a warm and of a cool wall with a laminar and a turbulent Nusselt number, x[7]: the Nusselt number of the
second segment. x[8], x[9]: heat flow into one pipe and into one of five volumes whose walls are at the gas temperature, through a plate outside.</p>
<p>Status: validated (reference: Newton's law of cooling, the equation of Dittus and Boelter and conduction through a plate, by hand).</p>
</html>"));
end WallHeat_OneSurface;
