within TRANSFORMTest.Fluid.Machines;
model TurboPump_Regions "The two turbo pumps give the same number to each of the eight octants of speed and flow"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  parameter SI.AngularVelocity omega_nominal=120 "Rated speed";
  parameter SI.MassFlowRate m_flow_nominal=14 "Rated mass flow rate";
  parameter Real radius=0.7 "sqrt(alpha^2 + v^2)";
  SI.Angle phi=Modelica.Constants.pi/4*(time - 4) "Angle atan2(v, alpha), from -180 to 180 deg";
  TRANSFORM.Fluid.Machines.TurboPump pumpS(redeclare package Medium = Medium,
    omega_nominal=omega_nominal, m_flow_nominal=m_flow_nominal, dp_nominal=1.5e5, d_nominal=Medium.d_const,
    p_a_start=20e5, p_b_start=21.5e5, V=0.01) "Suter curves";
  TRANSFORM.Fluid.Machines.TurboPump_homologouscurves pumpH(redeclare package Medium = Medium,
    omega_nominal=omega_nominal, m_flow_nominal=m_flow_nominal, dp_nominal=1.5e5, d_nominal=Medium.d_const,
    p_a_start=20e5, p_b_start=21.5e5, V=0.01) "Homologous curves";
  Modelica.Blocks.Sources.RealExpression omega(y=radius*omega_nominal*cos(phi)) "Speed";
  Modelica.Blocks.Sources.RealExpression m_flow(y=-radius*m_flow_nominal*sin(phi)) "Flow taken from the outlets, negative";
  Modelica.Mechanics.Rotational.Sources.Speed drive[2](each exact=true);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet(redeclare package Medium = Medium, p=20e5, T=300, nPorts=2);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T outlet[2](redeclare each package Medium = Medium,
    each use_m_flow_in=true, each T=300, each nPorts=1);
  Real region_S=pumpS.region "Octant given by TurboPump";
  Real region_H=pumpH.region "Octant given by TurboPump_homologouscurves";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={region_S,region_H})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(omega.y, drive[1].w_ref);
  connect(omega.y, drive[2].w_ref);
  connect(drive[1].flange, pumpS.shaft);
  connect(drive[2].flange, pumpH.shaft);
  connect(m_flow.y, outlet[1].m_flow_in);
  connect(m_flow.y, outlet[2].m_flow_in);
  connect(inlet.ports[1], pumpS.port_a);
  connect(inlet.ports[2], pumpH.port_a);
  connect(pumpS.port_b, outlet[1].ports[1]);
  connect(pumpH.port_b, outlet[2].ports[1]);
  annotation (experiment(StopTime=8, Interval=0.02, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Speed and flow are led once around the origin in 8 s, one octant per second, from reverse rotation without flow through reverse flow to normal pumping and back. <code>unitTests.x</code>: the octant that each pump reports, compared in the middle of each octant with 5, 6, 7, 8, 1, 2, 3 and 4: counted from the line of zero flow and forward rotation in the direction of rising flow.</p>
<p>Status: validated (reference: the numbers by hand).</p>
</html>"));
end TurboPump_Regions;
