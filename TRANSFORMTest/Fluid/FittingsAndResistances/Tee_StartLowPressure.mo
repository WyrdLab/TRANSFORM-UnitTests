within TRANSFORMTest.Fluid.FittingsAndResistances;
model Tee_StartLowPressure "Start of a wye at 3 bar with 3 and 1 kg/s drawn from its legs, all values default"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT supply(redeclare package Medium = Medium, p=3e5, T=293.15, nPorts=1)
    annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.TeeJunctionVolumeLoss tee(redeclare package Medium = Medium, V=2e-4, d_run=0.05, d_branch=0.04,
    angle=0.78539816339745, p_start=3e5, T_start=293.15)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T straight(redeclare package Medium = Medium, m_flow=-3, T=293.15, nPorts=1)
    annotation (Placement(transformation(extent={{80,-10},{60,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T branch(redeclare package Medium = Medium, m_flow=-1, T=293.15, nPorts=1)
    annotation (Placement(transformation(extent={{-50,40},{-30,60}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={tee.K_run,tee.K_branch})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(supply.ports[1], tee.port_1) annotation (Line(points={{-60,0},{-10,0}}, color={0,127,255}));
  connect(tee.port_2, straight.ports[1]) annotation (Line(points={{10,0},{60,0}}, color={0,127,255}));
  connect(branch.ports[1], tee.port_3) annotation (Line(points={{-30,50},{0,50},{0,10}}, color={0,127,255}));
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of the start: the simplified equation of the first solution takes <code>Rnom</code> times the flow from the pressure in each leg, which must stay far above zero.</p>
<p>x[1], x[2]: loss coefficients of the straight leg and of the branch.</p>
<p>Status: validated (reference: equations of Crane for dividing flow, by hand).</p>
</html>"));
end Tee_StartLowPressure;
