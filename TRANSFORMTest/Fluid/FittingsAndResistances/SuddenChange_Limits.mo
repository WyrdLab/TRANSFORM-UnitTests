within TRANSFORMTest.Fluid.FittingsAndResistances;
model SuddenChange_Limits
  "Sudden change of area: ducts that are not round, equal areas and very slow flow"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  Modelica.Blocks.Sources.Sine m_flow(amplitude=0.01, f=0.5) "Mass flow rate through both adaptors"
    annotation (Placement(transformation(extent={{-90,-10},{-70,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(
    redeclare package Medium = Medium,
    use_m_flow_in=true,
    T=300,
    nPorts=1)
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.SharpEdgedAdaptor duct(
    redeclare package Medium = Medium,
    use_Dimension=false,
    crossAreas_ab={2e-4,1e-4},
    perimeters_ab={0.204,0.04})
    "Slot of 100 x 2 mm to a square duct of 10 x 10 mm, whose area is smaller and hydraulic diameter larger"
    annotation (Placement(transformation(extent={{-30,-10},{-10,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.SharpEdgedAdaptor nearlyEqual(
    redeclare package Medium = Medium, dimensions_ab={0.0095,0.01}) "Round, 9.5 to 10 mm"
    annotation (Placement(transformation(extent={{10,-10},{30,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(
    redeclare package Medium = Medium,
    p=1e5,
    T=300,
    nPorts=1)
    annotation (Placement(transformation(extent={{70,-10},{50,10}})));
  SI.ReynoldsNumber Re=10^(1.5*time) "Reynolds number from 1 to 1000";
  Real ratio=0.6 + 0.2*time "Area ratio from 0.6 to 1";
  Real K_Re[2]={TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.Orifices.K_suddenExpansion({0.5,1}, Re),
      TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.Orifices.K_suddenContraction({1,0.5}, Re)}
    "Loss coefficients at an area ratio of 0.5: {expansion, contraction}";
  Real K_ratio[2]={TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.Orifices.K_suddenExpansion({ratio,1}, 1000),
      TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.Orifices.K_suddenContraction({1,ratio}, 1000)}
    "Loss coefficients at a Reynolds number of 1000: {expansion, contraction}";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={duct.dp,duct.v_a,duct.v_b,nearlyEqual.dp,K_Re[1],K_Re[2],K_ratio[1],K_ratio[2]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(m_flow.y, source.m_flow_in);
  connect(source.ports[1], duct.port_a);
  connect(duct.port_b, nearlyEqual.port_a);
  connect(nearlyEqual.port_b, sink.ports[1]);
  annotation (experiment(StopTime=2, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>SharpEdgedAdaptor</code> and the loss coefficients <code>K_suddenExpansion</code> and
<code>K_suddenContraction</code> outside their table. Water with constant properties, the flow a sine of 0.01 kg/s through zero.</p>
<p>x[1]: pressure drop from a slot of 100 x 2 mm into a square duct of 10 x 10 mm; the Reynolds number in the duct reaches 1000. x[2], x[3]:
velocities in the slot and in the duct. x[4]: pressure drop from 9.5 to 10 mm, round. x[5], x[6]: coefficients of an expansion and
a contraction to half the area while the Reynolds number rises from 1 to 1000. x[7], x[8]: the same at 1000 while the area ratio goes
from 0.6 to 1.</p>
<p>Status: validated (reference: by hand from the tabulated coefficients at the nodes of the table, 30/Re below 10, zero at equal areas,
and the velocity from the flow area).</p>
</html>"));
end SuddenChange_Limits;
