within TRANSFORMTest.Media.Fluids;
model ConstantLiquids_StoredHeat "Volumes of the liquids with constant properties, heated or flushed with cooler liquid"
  extends TRANSFORM.Icons.Example;
  package Na = TRANSFORM.Media.Fluids.Sodium.ConstantPropertyLiquidSodium;
  package FLiBe = TRANSFORM.Media.Fluids.FLiBe.ConstantPropertyLiquidFLiBe;
  package NaBF = TRANSFORM.Media.Fluids.NaFNaBF4.ConstantPropertyLiquidNaFNaBF4;
  package PbLi = TRANSFORM.Media.Fluids.PbLi.ConstantPropertyLiquidPbLi;
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volume_Na(
    redeclare package Medium = Na,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=1),
    p_start=1e5,
    T_start=700,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    Q_gen=1e6) "Heated" annotation (Placement(transformation(extent={{-70,40},{-50,60}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volume_FLiBe(
    redeclare package Medium = FLiBe,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.4),
    p_start=2e5,
    T_start=880,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    Q_gen=1.5e6) "Heated" annotation (Placement(transformation(extent={{-70,10},{-50,30}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volume_NaBF(
    redeclare package Medium = NaBF,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.6),
    p_start=3e5,
    T_start=750,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    Q_gen=1.2e6) "Heated" annotation (Placement(transformation(extent={{-70,-20},{-50,0}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volume_PbLi(
    redeclare package Medium = PbLi,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.5),
    p_start=4e5,
    T_start=600,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    Q_gen=8e5) "Heated" annotation (Placement(transformation(extent={{-70,-50},{-50,-30}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume flushed(
    redeclare package Medium = FLiBe,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.1),
    p_start=1e5,
    T_start=1000,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "Cooler liquid flows through" annotation (Placement(transformation(extent={{-10,-90},{10,-70}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT boundary_Na(
    redeclare package Medium = Na,
    p=1e5,
    T=700,
    nPorts=1) annotation (Placement(transformation(extent={{0,40},{-20,60}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT boundary_FLiBe(
    redeclare package Medium = FLiBe,
    p=2e5,
    T=880,
    nPorts=1) annotation (Placement(transformation(extent={{0,10},{-20,30}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT boundary_NaBF(
    redeclare package Medium = NaBF,
    p=3e5,
    T=750,
    nPorts=1) annotation (Placement(transformation(extent={{0,-20},{-20,0}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT boundary_PbLi(
    redeclare package Medium = PbLi,
    p=4e5,
    T=600,
    nPorts=1) annotation (Placement(transformation(extent={{0,-50},{-20,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(
    redeclare package Medium = FLiBe,
    m_flow=4,
    T=900,
    nPorts=1) annotation (Placement(transformation(extent={{-60,-90},{-40,-70}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(
    redeclare package Medium = FLiBe,
    p=1e5,
    T=900,
    nPorts=1) annotation (Placement(transformation(extent={{60,-90},{40,-70}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={volume_Na.medium.T,volume_FLiBe.medium.T,volume_NaBF.medium.T,volume_PbLi.medium.T,flushed.medium.T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(volume_Na.port_b, boundary_Na.ports[1]) annotation (Line(points={{-54,50},{-20,50}}, color={0,127,255}));
  connect(volume_FLiBe.port_b, boundary_FLiBe.ports[1]) annotation (Line(points={{-54,20},{-20,20}}, color={0,127,255}));
  connect(volume_NaBF.port_b, boundary_NaBF.ports[1]) annotation (Line(points={{-54,-10},{-20,-10}}, color={0,127,255}));
  connect(volume_PbLi.port_b, boundary_PbLi.ports[1]) annotation (Line(points={{-54,-40},{-20,-40}}, color={0,127,255}));
  connect(source.ports[1], flushed.port_a) annotation (Line(points={{-40,-80},{-6,-80}}, color={0,127,255}));
  connect(flushed.port_b, sink.ports[1]) annotation (Line(points={{6,-80},{40,-80}}, color={0,127,255}));
  annotation (experiment(StopTime=100, Interval=1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the heat stored by the liquids with constant properties.</p>
<p>x[1] to x[4]: temperature of a volume of sodium, FLiBe, NaF-NaBF4 and lead-lithium that is heated with constant power. x[5]: temperature of a volume of FLiBe at 1000 K
through which 4 kg/s of FLiBe of 900 K flow.</p>
<p>Status: validated (reference: energy balance of a liquid of constant density, <code>d*V*cp*der(T) = Q + m_flow*cp*(T_in - T)</code>, by hand).</p>
</html>"));
end ConstantLiquids_StoredHeat;
