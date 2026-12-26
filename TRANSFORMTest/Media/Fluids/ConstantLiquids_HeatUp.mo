within TRANSFORMTest.Media.Fluids;
model ConstantLiquids_HeatUp "Volumes of liquids with constant properties that are heated"
  extends TRANSFORM.Icons.Example;
  parameter SI.Volume V=2 "Volume of each liquid";
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume na(
    redeclare package Medium = TRANSFORM.Media.Fluids.Sodium.ConstantPropertyLiquidSodium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=V),
    Q_gen=1e+08*time) annotation (Placement(transformation(extent={{-40,50},{-20,70}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT p_na(redeclare package Medium = TRANSFORM.Media.Fluids.Sodium.ConstantPropertyLiquidSodium, p=2e5, nPorts=1)
    annotation (Placement(transformation(extent={{30,50},{10,70}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume flibe(
    redeclare package Medium = TRANSFORM.Media.Fluids.FLiBe.ConstantPropertyLiquidFLiBe,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=V),
    Q_gen=3e+08*time) annotation (Placement(transformation(extent={{-40,15},{-20,35}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT p_flibe(redeclare package Medium = TRANSFORM.Media.Fluids.FLiBe.ConstantPropertyLiquidFLiBe, p=2e5, nPorts=1)
    annotation (Placement(transformation(extent={{30,15},{10,35}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume fluoroborate(
    redeclare package Medium = TRANSFORM.Media.Fluids.NaFNaBF4.ConstantPropertyLiquidNaFNaBF4,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=V),
    Q_gen=2e+08*time) annotation (Placement(transformation(extent={{-40,-20},{-20,0}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT p_fluoroborate(redeclare package Medium = TRANSFORM.Media.Fluids.NaFNaBF4.ConstantPropertyLiquidNaFNaBF4, p=2e5, nPorts=1)
    annotation (Placement(transformation(extent={{30,-20},{10,0}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume pbli(
    redeclare package Medium = TRANSFORM.Media.Fluids.PbLi.ConstantPropertyLiquidPbLi,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=V),
    Q_gen=1.5e+08*time) annotation (Placement(transformation(extent={{-40,-55},{-20,-35}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT p_pbli(redeclare package Medium = TRANSFORM.Media.Fluids.PbLi.ConstantPropertyLiquidPbLi, p=2e5, nPorts=1)
    annotation (Placement(transformation(extent={{30,-55},{10,-35}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={na.medium.T,flibe.medium.T,fluoroborate.medium.T,pbli.medium.T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(p_na.ports[1], na.port_b) annotation (Line(points={{10,60},{-24,60}}, color={0,127,255}));
  connect(p_flibe.ports[1], flibe.port_b) annotation (Line(points={{10,25},{-24,25}}, color={0,127,255}));
  connect(p_fluoroborate.ports[1], fluoroborate.port_b) annotation (Line(points={{10,-10},{-24,-10}}, color={0,127,255}));
  connect(p_pbli.ports[1], pbli.port_b) annotation (Line(points={{10,-45},{-24,-45}}, color={0,127,255}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the liquids with constant properties. Four volumes of 2 m3, held at 2 bar, are heated with a power that rises from 0; no start temperature is set, so each starts at the default of its medium.</p>
<p>x[1] to x[4]: temperature of sodium, FLiBe, NaF-NaBF4 and lead-lithium. By hand it is <code>T_default + a*t^2/(2*V*d*cp)</code> with the power <code>a*t</code>.</p>
<p>Status: validated (reference: energy balance by hand).</p>
</html>"));
end ConstantLiquids_HeatUp;
