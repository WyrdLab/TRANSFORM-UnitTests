within TRANSFORMTest.Media.Fluids;
model ConstantLiquids_DefaultStart "Volumes of the molten salts and lead-lithium with constant properties that set no start temperature"
  extends TRANSFORM.Icons.Example;
  package FLiBe = TRANSFORM.Media.Fluids.FLiBe.ConstantPropertyLiquidFLiBe;
  package NaBF = TRANSFORM.Media.Fluids.NaFNaBF4.ConstantPropertyLiquidNaFNaBF4;
  package PbLi = TRANSFORM.Media.Fluids.PbLi.ConstantPropertyLiquidPbLi;
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volume_FLiBe(
    redeclare package Medium = FLiBe,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.4),
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    Q_gen=1.5e6) annotation (Placement(transformation(extent={{-70,30},{-50,50}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volume_NaBF(
    redeclare package Medium = NaBF,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.6),
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    Q_gen=-1.2e6) annotation (Placement(transformation(extent={{-70,-10},{-50,10}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volume_PbLi(
    redeclare package Medium = PbLi,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.5),
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    Q_gen=8e5) annotation (Placement(transformation(extent={{-70,-50},{-50,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT boundary_FLiBe(
    redeclare package Medium = FLiBe,
    nPorts=1) annotation (Placement(transformation(extent={{0,30},{-20,50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT boundary_NaBF(
    redeclare package Medium = NaBF,
    nPorts=1) annotation (Placement(transformation(extent={{0,-10},{-20,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT boundary_PbLi(
    redeclare package Medium = PbLi,
    nPorts=1) annotation (Placement(transformation(extent={{0,-50},{-20,-30}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={volume_FLiBe.medium.T,volume_NaBF.medium.T,volume_PbLi.medium.T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(volume_FLiBe.port_b, boundary_FLiBe.ports[1]) annotation (Line(points={{-54,40},{-20,40}}, color={0,127,255}));
  connect(volume_NaBF.port_b, boundary_NaBF.ports[1]) annotation (Line(points={{-54,0},{-20,0}}, color={0,127,255}));
  connect(volume_PbLi.port_b, boundary_PbLi.ports[1]) annotation (Line(points={{-54,-40},{-20,-40}}, color={0,127,255}));
  annotation (experiment(StopTime=50, Interval=1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of the default temperature <code>T_default</code> of three liquids with constant properties: a volume whose start temperature is not set must start inside the range of the
medium.</p>
<p>x[1] to x[3]: temperature of a volume of FLiBe, NaF-NaBF4 and lead-lithium that starts at the temperature at which the constants are taken, 950, 813 and 743 K. The first and the third
are heated, the second is cooled.</p>
<p>Status: validated (reference: energy balance of a liquid of constant density by hand).</p>
</html>"));
end ConstantLiquids_DefaultStart;
