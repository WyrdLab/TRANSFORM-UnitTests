within TRANSFORMTest.Fluid.Pipes;
model Condensing_ConstantInputs "Steam condenses to water in a cooled pipe: with constant inputs the outlet flow stays constant"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  parameter Integer nV=10;
  parameter SI.Length D=0.01;
  parameter SI.Length L=8;
  parameter SI.Pressure p=70e5;
  parameter SI.MassFlowRate m_flow=300*0.25*Modelica.Constants.pi*D^2;
  SI.HeatFlux q=2e5*min(1, max(0, (time - 20)/100)) "Cooling of the wall, constant from 120 s on";
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe(
    redeclare package Medium = Medium,
    use_HeatTransfer=true,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        dimension=D, length=L, nV=nV, angle=Modelica.Constants.pi/2),
    redeclare model HeatTransfer = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas_TwoPhase_4Region,
    p_a_start=1.01*p, p_b_start=p, T_a_start=700, T_b_start=701, m_flow_a_start=m_flow)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(redeclare package Medium = Medium, m_flow=m_flow, T=700, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(redeclare package Medium = Medium, p=p, T=540, nPorts=1)
    annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  Modelica.Thermal.HeatTransfer.Components.HeatCapacitor wall[nV](each C=8000*500*Modelica.Constants.pi*(0.006^2 - 0.005^2)*L/nV, each T(start=710, fixed=true))
    annotation (Placement(transformation(extent={{-10,30},{10,50}})));
  Modelica.Thermal.HeatTransfer.Sources.PrescribedHeatFlow cooling[nV](Q_flow=fill(-q*Modelica.Constants.pi*D*L/nV, nV))
    annotation (Placement(transformation(extent={{-50,20},{-30,40}})));
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={pipe.port_b.m_flow/m_flow,wall[2].T,wall[3].T,wall[5].T,wall[8].T,wall[10].T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source.ports[1], pipe.port_a) annotation (Line(points={{-40,0},{-10,0}}, color={0,127,255}));
  connect(pipe.port_b, sink.ports[1]) annotation (Line(points={{10,0},{40,0}}, color={0,127,255}));
  connect(cooling.port, wall.port) annotation (Line(points={{-30,30},{0,30}}, color={191,0,0}));
  connect(wall.port, pipe.heatPorts[:, 1]) annotation (Line(points={{0,30},{0,5}}, color={191,0,0}));
  annotation (experiment(StopTime=200, Interval=1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Steam at 70 bar and 700 K flows up a pipe of 10 mm and 8 m. Its wall is cooled, slowly rising to 200 kW/m2 at 120 s, so that all steam condenses. After that nothing changes any more, and the outlet flow has to settle at the
inlet flow. A heat transfer coefficient that falls when the steam becomes drier makes the place of condensation wander, and the outlet flow swings.</p>
<p>x[1]: outlet flow over inlet flow, -1 when it is steady. x[2] to x[6]: wall temperature of the volumes 2, 3, 5, 8 and 10: superheated steam, condensing steam and water.</p>
<p>Status: validated (reference: at the end the outlet flow of -1, and the wall temperatures from the heat balance of the pipe and the correlations of Shah and of Dittus and Boelter, written out outside Modelica with the properties of CoolProp).</p>
</html>"));
end Condensing_ConstantInputs;
