within TRANSFORMTest.Fluid.FittingsAndResistances;
model StaticHead_Reversal
  "Inclined PipeLoss and ElevationChange, and a NominalLoss with water near boiling, forward and backward"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{70,70},{90,90}})));
  SI.MassFlowRate m_flow=0.4*cos(Modelica.Constants.pi*time) "From 0.4 to -0.4 kg/s";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T warm[2](redeclare each package Medium = Medium, each use_m_flow_in=true, each m_flow_in=m_flow, each T=350, each nPorts=1)
    annotation (Placement(transformation(extent={{-60,20},{-40,40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT cold[2](redeclare each package Medium = Medium, each p=2e5, each T=300, each nPorts=1)
    annotation (Placement(transformation(extent={{60,20},{40,40}})));
  TRANSFORM.Fluid.FittingsAndResistances.PipeLoss pipe(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.PipeLossResistance.Circle (
        dimension_avg=0.04, dlength=8, angle=Modelica.Constants.pi/6),
    K_ab=1.5,
    K_ba=2.5) "Rises by 4 m" annotation (Placement(transformation(extent={{-10,20},{10,40}})));
  TRANSFORM.Fluid.FittingsAndResistances.ElevationChange down(redeclare package Medium = Medium, dheight=-6, use_arrivingFluid=true) "Falls by 6 m"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT swing(redeclare package Medium = Medium, use_p_in=true, p_in=1e6 + 5e5*cos(Modelica.Constants.pi*time), T=440, nPorts=1) "From 15 to 5 bar"
    annotation (Placement(transformation(extent={{-60,-50},{-40,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT hot(redeclare package Medium = Medium, p=1e6, T=440, nPorts=1) "10 bar, boils below 7.3 bar"
    annotation (Placement(transformation(extent={{60,-50},{40,-30}})));
  TRANSFORM.Fluid.FittingsAndResistances.NominalLoss loss(redeclare package Medium = Medium, dp_nominal=1e5, m_flow_nominal=2, p_nominal=1e6, T_nominal=400)
    annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={pipe.dp,pipe.dp_g,down.port_a.p - down.port_b.p,loss.port_a.m_flow})
    annotation (Placement(transformation(extent={{80,-90},{100,-70}})));
equation
  connect(warm[1].ports[1], pipe.port_a);
  connect(pipe.port_b, cold[1].ports[1]);
  connect(warm[2].ports[1], down.port_a);
  connect(down.port_b, cold[2].ports[1]);
  connect(swing.ports[1], loss.port_a);
  connect(loss.port_b, hot.ports[1]);
  annotation (experiment(StopTime=1, Interval=0.005, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of the static head and of the density of the arriving fluid. Water of 350 K flows with 0.4 kg/s through a <code>PipeLoss</code> of 8 m x 40 mm that rises by 4 m
(<code>K_ab</code> = 1.5, <code>K_ba</code> = 2.5) and through an <code>ElevationChange</code> that falls by 6 m into 2 bar; until t = 1 s the flow turns, and water of 300 K flows back.
A <code>NominalLoss</code> (2 kg/s at 1 bar, 10 bar and 400 K) lies between water of 440 K at 15 to 5 bar and at 10 bar.</p>
<p>x[1]: pressure drop of the pipe. x[2]: its static head. x[3]: pressure difference of the elevation. x[4]: flow of the <code>NominalLoss</code>.</p>
<p>Status: validated (reference: density*gravity*height, Swamee-Jain friction, and the flow in proportion to the root of density times pressure drop, by hand with IAPWS-IF97 properties of the fluid where it enters).</p>
</html>"));
end StaticHead_Reversal;
