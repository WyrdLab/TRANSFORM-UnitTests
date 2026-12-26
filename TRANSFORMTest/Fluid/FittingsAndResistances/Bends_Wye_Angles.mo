within TRANSFORMTest.Fluid.FittingsAndResistances;
model Bends_Wye_Angles
  "Bends with a negative angle, equal limits of laminar and turbulent flow, a wye of 60 deg, a closed MultiPort"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{70,70},{90,90}})));
  SI.MassFlowRate m_flow=1.2*cos(Modelica.Constants.pi*time) "From 1.2 to -1.2 kg/s";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source[2](redeclare each package Medium = Medium, each use_m_flow_in=true, each m_flow_in=m_flow, each T=320, each nPorts=1)
    annotation (Placement(transformation(extent={{-60,20},{-40,40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink[2](redeclare each package Medium = Medium, each p=3e5, each T=290, each nPorts=1)
    annotation (Placement(transformation(extent={{60,20},{40,40}})));
  TRANSFORM.Fluid.FittingsAndResistances.MiterBend miter(redeclare package Medium = Medium, dimension=0.03, angle=-0.7)
    annotation (Placement(transformation(extent={{-10,20},{10,40}})));
  TRANSFORM.Fluid.FittingsAndResistances.Elbow elbow(redeclare package Medium = Medium, dimension=0.03, radius=0.06, angle=-1.3, roughness=4e-5, Re_lam=2300, Re_turb=2300)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  Real q=0.2 + 0.6*time "Share of the branch in the flow";
  Real K_wye[2]={TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.Tees.K_branchDiverging_Crane(0.1, 0.1, 1 - q, q, Modelica.Constants.pi/3),
      TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.Tees.K_branchDiverging_Crane(0.1, 0.08, 1 - q, q, Modelica.Constants.pi/3)} "Branch as wide as the run and of 80 % of its diameter";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T fill(redeclare package Medium = Medium, m_flow=0, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-70},{-40,-50}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volume(
    redeclare package Medium = Medium,
    p_start=2e5,
    T_start=340,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.5))
    annotation (Placement(transformation(extent={{-10,-70},{10,-50}})));
  TRANSFORM.Fluid.FittingsAndResistances.MultiPort closed(redeclare package Medium = Medium, nPorts_b=0) "Closed end"
    annotation (Placement(transformation(extent={{36,-70},{44,-50}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={miter.dp,elbow.dp,K_wye[1],K_wye[2],volume.medium.p})
    annotation (Placement(transformation(extent={{80,-90},{100,-70}})));
equation
  connect(source[1].ports[1], miter.port_a);
  connect(miter.port_b, sink[1].ports[1]);
  connect(source[2].ports[1], elbow.port_a);
  connect(elbow.port_b, sink[2].ports[1]);
  connect(fill.ports[1], volume.port_a);
  connect(volume.port_b, closed.port_a);
  annotation (experiment(StopTime=1, Interval=0.005, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of small cases of the fittings. Water of 320 K at 1.2 kg/s through a <code>MiterBend</code> of -0.7 rad and an <code>Elbow</code> of -1.3 rad (30 mm, radius 60 mm) with <code>Re_lam = Re_turb</code>, both into 3 bar; until t = 1 s the flow turns and water of 290 K
flows back. Two wyes of 60 deg, with a branch as wide as the run and of 80 % of its diameter, with 20 to 80 % of the flow in the branch. A volume with a <code>MultiPort</code> without <code>ports_b</code>.</p>
<p>x[1], x[2]: pressure drops of the bends. x[3], x[4]: loss coefficients of the branches. x[5]: pressure of the volume, which stays.</p>
<p>Status: validated (reference: Rennels and Hudson for the bends, Crane, Technical Paper No. 410 for the wyes, by hand; the closed end by its mass balance).</p>
</html>"));
end Bends_Wye_Angles;
