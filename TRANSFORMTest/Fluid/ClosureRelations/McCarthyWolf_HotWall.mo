within TRANSFORMTest.Fluid.ClosureRelations;
model McCarthyWolf_HotWall "Gas with walls much hotter than the gas, flow forward, laminar and backward"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Air.SimpleAir "Constant heat capacity, viscosity and conductivity";
  package HM = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
  parameter SI.Temperature Ts[2]={300,350} "Gas temperatures of the two segments";
  parameter SI.Length D=0.02;
  parameter SI.Length dlengths[2]={0.5,1.5};
  parameter Medium.ThermodynamicState states[2]={Medium.setState_pTX(2e5, Ts[i], Medium.X_default) for i in 1:2};
  SI.Velocity v=30*(1 - time) "30 to -30 m/s";
  HM.Nus_McCartyWolf_Simple simple(
    redeclare package Medium = Medium,
    nHT=2,
    nSurfaces=2,
    nParallel=3,
    states=states,
    vs={v,v},
    dimensions={D,D},
    crossAreas=fill(0.25*Modelica.Constants.pi*D^2, 2),
    dlengths=dlengths,
    roughnesses={1e-5,1e-5},
    surfaceAreas={{0.01,0.02},{0.03,0.04}},
    Ts_start=Ts) annotation (Placement(transformation(extent={{-40,20},{-20,40}})));
  HM.Nus_SinglePhase_2Region_modelBased modelBased(
    redeclare package Medium = Medium,
    redeclare model Nus_region2 = HM.BaseClasses.SinglePhase.Nu_McCarthyWolf (A=0.023, gamma=-0.5),
    nHT=2,
    nSurfaces=2,
    nParallel=3,
    states=states,
    vs={v,v},
    dimensions={D,D},
    crossAreas=fill(0.25*Modelica.Constants.pi*D^2, 2),
    dlengths=dlengths,
    roughnesses={1e-5,1e-5},
    surfaceAreas={{0.01,0.02},{0.03,0.04}},
    Ts_start=Ts) annotation (Placement(transformation(extent={{-40,-40},{-20,-20}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall_simple[2,2](T={{600,900},{1200,320}})
    annotation (Placement(transformation(extent={{40,20},{20,40}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall_modelBased[2,2](T={{600,900},{1200,320}})
    annotation (Placement(transformation(extent={{40,-40},{20,-20}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={simple.Nus[1, 1],simple.Nus[2, 1],simple.heatPorts[1, 2].Q_flow,simple.heatPorts[2, 2].Q_flow,modelBased.Nus[2,
        1],modelBased.heatPorts[1, 2].Q_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(wall_simple.port, simple.heatPorts) annotation (Line(points={{20,30},{-20,30}}, color={191,0,0}));
  connect(wall_modelBased.port, modelBased.heatPorts) annotation (Line(points={{20,-30},{-20,-30}}, color={191,0,0}));
  annotation (experiment(StopTime=2, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Nus_McCartyWolf_Simple</code> and <code>Nu_McCarthyWolf</code>: air at 2 bar in three parallel pipes of 20 mm, with gas
at 300 and 350 K in two segments and walls from 320 to 1200 K. The velocity goes from 30 m/s forward to 30 m/s backward.</p>
<p>x[1], x[2]: Nusselt number of the first surface in each segment, at every Reynolds number the turbulent formula. x[3], x[4]: heat flow from the
second surface; the wall of the second segment is colder than the gas. x[5]: Nusselt number with laminar flow at low velocity and other
coefficients (0.023 and -0.5). x[6]: heat flow with them.</p>
<p>Status: validated (reference: the formula with the constant properties of the medium, by hand).</p>
</html>"));
end McCarthyWolf_HotWall;
