within TRANSFORMTest.Fluid.Pipes;
model Boiling_FlowThroughRest "The flow through a gently boiling pipe falls to zero and reverses"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  package Medium = Modelica.Media.Water.StandardWater;
  parameter Integer nV=5 "Number of volumes";
  parameter SI.Length D=0.01 "Diameter";
  parameter SI.Length L=8 "Length and height";
  parameter SI.AbsolutePressure p=7e6 "Pressure at the top";
  parameter SI.Temperature T_in=540 "Temperature of the water that enters, at both ends";
  parameter SI.MassFlowRate m_flow_up=1000*Modelica.Constants.pi*D^2/4 "Upward flow at the start";
  parameter SI.HeatFlowRate Q_flow=27e3*Modelica.Constants.pi*D*L "Heat to the pipe";
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  Modelica.Blocks.Sources.TimeTable m_flow_in(table=[0,m_flow_up; 60,m_flow_up; 135,-0.5*m_flow_up; 250,-0.5*m_flow_up])
    "Flow into the bottom: upward, zero at 110 s, then downward"
    annotation (Placement(transformation(extent={{-100,-2},{-80,18}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T bottom(
    redeclare package Medium = Medium,
    use_m_flow_in=true,
    T=T_in,
    nPorts=1) annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe(
    redeclare package Medium = Medium,
    use_HeatTransfer=true,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        dimension=D,
        length=L,
        nV=nV,
        angle=0.5*Modelica.Constants.pi),
    redeclare model FlowModel = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.TwoPhase_Developed_2Region_NumStable,
    redeclare model HeatTransfer = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas_TwoPhase_4Region,
    p_a_start=1.01*p,
    p_b_start=p,
    T_a_start=T_in,
    m_flow_a_start=m_flow_up)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT top(
    redeclare package Medium = Medium,
    p=p,
    T=T_in,
    nPorts=1) annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  Modelica.Thermal.HeatTransfer.Components.HeatCapacitor wall[nV](
    each C=140*L/nV,
    each T(start=T_in, fixed=true)) "Tube wall"
    annotation (Placement(transformation(extent={{-10,40},{10,60}})));
  Modelica.Thermal.HeatTransfer.Sources.FixedHeatFlow heat[nV](each Q_flow=Q_flow/nV)
    annotation (Placement(transformation(extent={{-50,30},{-30,50}})));
  SI.SpecificEnthalpy dh_up=pipe.mediums[nV].h - Medium.specificEnthalpy_pT(pipe.port_a.p, T_in)
    "Enthalpy that the water has taken up at the top; Q_flow/m_flow - g*L while the flow is steady and upward";
  SI.SpecificEnthalpy dh_down=pipe.mediums[1].h - Medium.specificEnthalpy_pT(p, T_in)
    "Enthalpy that the water has taken up at the bottom; Q_flow/m_flow + g*L while the flow is steady and downward";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={dh_up,dh_down,pipe.m_flows[3],wall[3].T,pipe.mediums[1].p})
    "Enthalpy rises, flow into the middle volume, its wall temperature, pressure at the bottom"
    annotation (Placement(transformation(extent={{60,80},{80,100}})));
equation
  connect(m_flow_in.y, bottom.m_flow_in) annotation (Line(points={{-79,8},{-60,8}}, color={0,0,127}));
  connect(bottom.ports[1], pipe.port_a) annotation (Line(points={{-40,0},{-10,0}}, color={0,127,255}));
  connect(pipe.port_b, top.ports[1]) annotation (Line(points={{10,0},{40,0}}, color={0,127,255}));
  connect(heat.port, wall.port) annotation (Line(points={{-30,40},{0,40}}, color={191,0,0}));
  connect(wall.port, pipe.heatPorts[:, 1]) annotation (Line(points={{0,40},{0,5}}, color={191,0,0}));
  annotation (
    experiment(StopTime=250, Interval=0.5, Tolerance=1e-07, __Dymola_Algorithm="Esdirk45a"),
    __OpenModelica_simulationFlags(noHomotopyOnFirstTry="()"),
    Documentation(info="<html>
<p>Regression test of a boiling pipe whose flow passes through zero. Water at 70 bar and 540 K enters a vertical tube (10 mm, 8 m, 5 volumes, two-phase flow model) that takes up a constant 27 kW/m2 through its wall. The flow into the bottom falls from 1000 kg/(m2.s) upward to zero at 110 s and on to 500 kg/(m2.s) downward, which it keeps from 135 s.</p>
<ul>
<li>x[1]: enthalpy that the water has taken up at the top. At the end of the steady upward flow it is Q_flow/m_flow - g*L.</li>
<li>x[2]: the same at the bottom. In steady downward flow it is Q_flow/m_flow + g*L.</li>
<li>x[3], x[4], x[5]: flow into the middle volume, its wall temperature, pressure at the bottom.</li>
</ul>
<p>Near zero flow friction, density and enthalpy change within a very small pressure difference, and a solver can stall there. The test therefore uses the solver that the help of the pipe flow models recommends, Esdirk45a in Dymola, and a tolerance of 1e-7.</p>
<p>Status: validated for x[1] at 59 s and x[2] at 250 s (reference: that energy balance), regression-locked otherwise.</p>
</html>"));
end Boiling_FlowThroughRest;
