within TRANSFORMTest.Fluid.FittingsAndResistances;
model SpacerGrid_Blockage "Three spacer grids with blockage 0.2, 0.3 and 0.45, the Reynolds number from 1e4 to 1e5"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  Modelica.Blocks.Sources.Ramp m_flow_set(height=13.95, duration=1, offset=1.55) "Mass flow rate"
    annotation (Placement(transformation(extent={{-90,10},{-70,30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(
    redeclare package Medium = Medium, use_m_flow_in=true, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-50,-10},{-30,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpacerGrid grid[3](
    redeclare each package Medium = Medium,
    epsilon={0.2,0.3,0.45},
    each crossArea=2e-3,
    each dimension=0.011) "In series"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(
    redeclare package Medium = Medium, p=1e6, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{50,-10},{30,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={grid[1].K,grid[2].K,grid[3].K,grid[3].dp})
    annotation (Placement(transformation(extent={{70,70},{90,90}})));
equation
  connect(m_flow_set.y, source.m_flow_in);
  connect(source.ports[1], grid[1].port_a);
  connect(grid[1].port_b, grid[2].port_a);
  connect(grid[2].port_b, grid[3].port_a);
  connect(grid[3].port_b, sink.ports[1]);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the loss coefficient of <code>SpacerGrid</code>: water at 300 K through three grids in series, bundle flow area 20 cm2,
hydraulic diameter 11 mm.</p>
<p>x[1] to x[3]: loss coefficient with a blockage of 0.2, 0.3 and 0.45. The last one starts at the upper limit <code>K = 2</code>.
x[4]: pressure drop of the third grid.</p>
<p>Status: validated (reference: K = min(Cv*epsilon^2, 2) with the published fit of Cv, by hand).</p>
</html>"));
end SpacerGrid_Blockage;
