within TRANSFORMTest.Fluid.ClosureRelations;
model WallHeat_TurbulentCorrelations "Correlations of Dittus-Boelter and Sieder-Tate for water with warm and cool walls"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  package HM = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
  parameter SI.Pressure ps[2]={20e5,25e5} "Pressures of the two segments";
  parameter SI.Temperature Ts[2]={350,410} "Water temperatures of the two segments";
  parameter SI.Temperature Ts_wall[2,2]={{450,310},{380,480}} "Wall temperatures of both surfaces";
  Medium.ThermodynamicState states[2]=Medium.setState_pT(ps, Ts);
  Real f=1 - 2*time "1 to -1";
  SI.Velocity vs[2]={2*f,0.7*f} "Forward, at rest and backward";
  HM.Nus_DittusBoelter_Simple simple(redeclare package Medium = Medium, nHT=2, nSurfaces=2, nParallel=3, states=states, vs=vs, dimensions={0.02,0.03}, crossAreas={3e-4,7e-4},
    dlengths={0.5,1.5}, roughnesses={1e-5,1e-5}, surfaceAreas={{0.01,0.02},{0.03,0.04}}, Ts_start=Ts, As0={{0.023,0.03},{0.025,0.02}}, Bs0={{0.8,0.75},{0.78,0.82}},
    Cs0={{0.4,0.3},{0.35,0.45}})
    annotation (Placement(transformation(extent={{-40,40},{-20,60}})));
  HM.Nus_SinglePhase_2Region_modelBased dittusBoelter(redeclare package Medium = Medium,
    redeclare model Nus_region2 = HM.BaseClasses.SinglePhase.Nu_DittusBoelter(A=0.0243),
    nHT=2, nSurfaces=2, nParallel=3, states=states, vs=vs, dimensions={0.02,0.03}, crossAreas={3e-4,7e-4},
    dlengths={0.5,1.5}, roughnesses={1e-5,1e-5}, surfaceAreas={{0.01,0.02},{0.03,0.04}}, Ts_start=Ts)
    annotation (Placement(transformation(extent={{-40,-10},{-20,10}})));
  HM.Nus_SinglePhase_2Region_modelBased siederTate(redeclare package Medium = Medium,
    redeclare model Nus_region2 = HM.BaseClasses.SinglePhase.Nu_SiederTate(A=0.023),
    nHT=2, nSurfaces=2, nParallel=3, states=states, vs=vs, dimensions={0.02,0.03}, crossAreas={3e-4,7e-4},
    dlengths={0.5,1.5}, roughnesses={1e-5,1e-5}, surfaceAreas={{0.01,0.02},{0.03,0.04}}, Ts_start=Ts)
    annotation (Placement(transformation(extent={{-40,-60},{-20,-40}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall_simple[2,2](T=Ts_wall) annotation (Placement(transformation(extent={{40,40},{20,60}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall_dittusBoelter[2,2](T=Ts_wall) annotation (Placement(transformation(extent={{40,-10},{20,10}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall_siederTate[2,2](T=Ts_wall) annotation (Placement(transformation(extent={{40,-60},{20,-40}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={simple.Nus[1, 2],simple.heatPorts[2, 1].Q_flow,dittusBoelter.Nus[2, 1],dittusBoelter.heatPorts[1, 1].Q_flow,
        siederTate.Nus[1, 1],siederTate.Nus[1, 2],siederTate.Nus[2, 1],siederTate.heatPorts[2, 2].Q_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(wall_simple.port, simple.heatPorts) annotation (Line(points={{20,50},{-20,50}}, color={191,0,0}));
  connect(wall_dittusBoelter.port, dittusBoelter.heatPorts) annotation (Line(points={{20,0},{-20,0}}, color={191,0,0}));
  connect(wall_siederTate.port, siederTate.heatPorts) annotation (Line(points={{20,-50},{-20,-50}}, color={191,0,0}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Nus_DittusBoelter_Simple</code> and, in <code>Nus_SinglePhase_2Region_modelBased</code>, for <code>Nu_DittusBoelter</code>,
<code>Nu_SiederTate</code> and <code>Nu_Laminar</code>. Water at 20 and 25 bar in three parallel pipes with two segments and two walls each. The flow falls to zero at
0.5 s, where the Nusselt number is the laminar one, and is reversed after it.</p>
<p>x[1], x[2]: Nusselt number and heat flow with a factor and exponents of their own. x[3], x[4]: the same from Dittus and Boelter with the factor 0.0243.
x[5] to x[7]: Nusselt numbers of Sieder and Tate at a wall that is 100 K warmer, 40 K cooler and 30 K cooler than the water, x[8]: heat flow of a
warm wall.</p>
<p>Status: validated (reference: the published equations, calculated outside Modelica with steam properties of IAPWS-IF97).</p>
</html>"));
end WallHeat_TurbulentCorrelations;
