within TRANSFORMTest.Fluid.ClosureRelations;
model LumpedRadiation "Radiation between wall and fluid in the lumped heat transfer models"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Air.DryAirNasa;
  parameter Integer nSurfaces=3 "Surfaces with their own temperature, area, emissivity and correction factor";
  parameter Integer nParallel=7;
  parameter SI.Temperature T_fluid=600;
  parameter SI.Area surfaceAreas[nSurfaces]={0.3,1.1,2.7};
  parameter SI.Emissivity epsilons[nSurfaces]={0.15,0.5,0.95};
  parameter Real CFs[nSurfaces]={1,0.5,2} "Correction factors, on the convection only";
  constant Real sigma(unit="W/(m2.K4)") = 5.670374419e-8 "Stefan-Boltzmann constant (CODATA 2018)";
  SI.Temperature Ts_wall[nSurfaces]={250 + 50*(i - 1) + 1150*time for i in 1:nSurfaces} "From colder to hotter than the fluid";
  TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.Lumped.Alphas heatTransfer(
    redeclare package Medium = Medium,
    state=Medium.setState_pTX(1e5, T_fluid, Medium.X_default),
    v=1,
    dimension=0.1,
    crossArea=0.01,
    nParallel=nParallel,
    nSurfaces=nSurfaces,
    surfaceAreas=surfaceAreas,
    alpha0=10,
    use_RadHT=true,
    epsilons=epsilons,
    CFs=CFs) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall[nSurfaces](each use_port=true)
    annotation (Placement(transformation(extent={{50,-10},{30,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=4,
    x=cat(1, heatTransfer.Q_flows_radHT, {heatTransfer.heatPorts[3].Q_flow}),
    x_reference=cat(1, {epsilons[i]*sigma*surfaceAreas[i]*(Ts_wall[i]^4 - T_fluid^4) for i in 1:nSurfaces},
        {nParallel*surfaceAreas[3]*(CFs[3]*10*(Ts_wall[3] - T_fluid) + epsilons[3]*sigma*(Ts_wall[3]^4 - T_fluid^4))}))
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  wall.T_ext = Ts_wall;
  connect(wall.port, heatTransfer.heatPorts) annotation (Line(points={{30,0},{10,0}}, color={191,0,0}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test for <code>use_RadHT = true</code> in
<code>TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.Lumped</code>. The fluid is at 600 K; the first wall goes from 250 K to
1400 K, the others are 50 K and 100 K hotter, so the heat flows change direction. The three surfaces have different areas,
emissivities and correction factors.</p>
<p>x[1] to x[3]: radiation heat flow rate of each surface. x[4]: heat flow rate at the third heat port, convection and
radiation of all seven parallel components.</p>
<p>Status: validated (reference: <code>epsilon*sigma*A*(T_wall^4 - T_fluid^4)</code>, the Stefan-Boltzmann law).</p>
</html>"));
end LumpedRadiation;
