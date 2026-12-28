within TRANSFORMTest.Fluid.Pipes;
model Condensing_BoilingLine "Volumes of a cooled vertical pipe pass the boiling line at a tolerance of 1e-4"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  replaceable package Medium = Modelica.Media.Water.StandardWater (smoothModel=true)
    constrainedby Modelica.Media.Interfaces.PartialTwoPhaseMedium;
  parameter Integer nV=10 "Number of volumes";
  parameter SI.Length D=0.01 "Diameter";
  parameter SI.Length L=8 "Length and height";
  parameter SI.AbsolutePressure p=7e6 "Pressure at the top";
  parameter SI.Temperature T_in=700 "Temperature of the steam at both ends";
  parameter SI.MassFlowRate m_flow=300*Modelica.Constants.pi*D^2/4 "Flow into the bottom";
  parameter SI.CoefficientOfHeatTransfer alpha=2000 "Coefficient between fluid and wall";
  parameter SI.HeatFlux q=2e5 "Heat flux to the cooling from 120 s on";
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T bottom(
    redeclare package Medium = Medium,
    m_flow=m_flow,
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
    redeclare model FlowModel = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.TwoPhase_Developed_2Region_NumStable (
        useUpstreamScheme=false),
    redeclare model HeatTransfer = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas (
        alpha0=alpha),
    p_a_start=1.01*p,
    p_b_start=p,
    T_a_start=T_in,
    m_flow_a_start=m_flow)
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
  Modelica.Blocks.Sources.Ramp cooling(
    height=-q*Modelica.Constants.pi*D*L/nV,
    duration=100,
    startTime=20) "Heat to the wall of one volume"
    annotation (Placement(transformation(extent={{-90,30},{-70,50}})));
  Modelica.Thermal.HeatTransfer.Sources.PrescribedHeatFlow heat[nV]
    annotation (Placement(transformation(extent={{-50,30},{-30,50}})));
  SI.SpecificEnthalpy dh=Medium.specificEnthalpy_pT(pipe.port_a.p, T_in) - pipe.mediums[nV].h
    "Enthalpy that the steam has given up at the top; q*pi*D*L/m_flow + g*L while the flow is steady";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={dh,pipe.port_b.m_flow/m_flow,wall[5].T,wall[nV].T,pipe.port_a.p - p})
    "Enthalpy given up, outlet over inlet flow, wall temperature in the middle and at the top, pressure drop"
    annotation (Placement(transformation(extent={{60,80},{80,100}})));
equation
  connect(bottom.ports[1], pipe.port_a) annotation (Line(points={{-40,0},{-10,0}}, color={0,127,255}));
  connect(pipe.port_b, top.ports[1]) annotation (Line(points={{10,0},{40,0}}, color={0,127,255}));
  for i in 1:nV loop
    connect(cooling.y, heat[i].Q_flow) annotation (Line(points={{-69,40},{-50,40}}, color={0,0,127}));
  end for;
  connect(heat.port, wall.port) annotation (Line(points={{-30,40},{0,40}}, color={191,0,0}));
  connect(wall.port, pipe.heatPorts[:, 1]) annotation (Line(points={{0,40},{0,5}}, color={191,0,0}));
  annotation (
    experiment(StopTime=300, Interval=0.5, Tolerance=1e-04, __Dymola_Algorithm="Dassl"),
    __OpenModelica_simulationFlags(noHomotopyOnFirstTry="()"),
    Documentation(info="<html>
<p>Validation test of a vertical pipe in which steam condenses, at the default tolerance of 1e-4. Steam at 70 bar and 700 K enters the bottom of a tube (10 mm, 8 m, 10 volumes, two-phase flow model) with 300 kg/(m2.s). The cooling of the wall rises to 200 kW/m2 between 20 and 120 s. The volumes then pass from steam to a boiling mixture, and the last one to water.</p>
<p>The test uses the two settings that the help of the pipe names for this: <code>smoothModel = true</code> in the medium and <code>useUpstreamScheme = false</code> in the flow model. With neither of them the run stands still when the last volume reaches the boiling line.</p>
<ul>
<li>x[1]: enthalpy that the steam has given up at the top. In steady flow it is q*pi*D*L/m_flow + g*L.</li>
<li>x[2]: flow out of the top over the flow into the bottom; -1 in steady flow.</li>
<li>x[3], x[4]: wall temperature of the volumes 5 and 10. In steady flow the wall is q/alpha = 100 K colder than the fluid.</li>
<li>x[5]: pressure drop. The last half volume counts with the mean density of the water inside and the steam of the boundary.</li>
</ul>
<p>Status: validated for x[1] to x[4] at 300 s (reference: heat and mass balance, with the properties of CoolProp), regression-locked otherwise.</p>
</html>"));
end Condensing_BoilingLine;
