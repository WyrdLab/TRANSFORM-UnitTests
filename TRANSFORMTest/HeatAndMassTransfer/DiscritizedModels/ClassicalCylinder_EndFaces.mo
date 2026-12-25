within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model ClassicalCylinder_EndFaces "End faces of the ClassicalMethod cylinder: node areas, heat flow and average temperatures"
  extends TRANSFORM.Icons.Example;
  package CM = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.ClassicalMethod;
  parameter Integer nR=5 "Nodes along the radius";
  parameter Integer nZ=3 "Nodes along the axis";
  // Solid rod, 20 mm radius, 50 mm long, hotter toward the top and the surface at the start
  CM.Cylinder_FD rod(
    r_inner=0,
    r_outer=0.02,
    length=0.05,
    nR=nR,
    nZ=nZ,
    redeclare package Material = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_7990_cp_500,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    Ts_start={{400 + 10*(i - 1) + 50*(j - 1) for j in 1:nZ} for i in 1:nR});
  CM.BoundaryConditions.Convection_constantArea_2DCyl top(
    nNodes=nR,
    alphas=fill(500, nR),
    isAxial=false,
    r_inner=0,
    r_outer=0.02);
  CM.BoundaryConditions.FixedTemperature_FD air(nNodes=nR, T=fill(300, nR));
  // Ring, 10 to 20 mm radius
  CM.BoundaryConditions.Convection_constantArea_2DCyl ring(
    nNodes=4,
    alphas=fill(500, 4),
    isAxial=false,
    r_inner=0.01,
    r_outer=0.02);
  CM.BoundaryConditions.FixedTemperature_FD ring_a(nNodes=4, T={400,410,420,430}) "One side";
  CM.BoundaryConditions.FixedTemperature_FD ring_b(nNodes=4, T=fill(300, 4)) "Other side";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={top.A_node[1],top.A_node[nR],sum(top.port_a.Q_flow),sum(ring.port_a.Q_flow),
        rod.solutionMethod.T_topAvg,rod.solutionMethod.T_bottomAvg,rod.solutionMethod.Ts[1, nZ]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(rod.heatPorts_top, top.port_a);
  connect(top.port_b, air.port);
  connect(ring_a.port, ring.port_a);
  connect(ring.port_b, ring_b.port);
  annotation (experiment(StopTime=100, Interval=1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Convection_constantArea_2DCyl</code> at an end face, and for the average temperatures of the end faces that
<code>Cylinder_FD</code> reports. A solid rod with 5 nodes along the radius and 3 along the axis is cooled at its top by air at 300 K. A node of the
end face stands for the ring from halfway to its inner neighbor to halfway to its outer one.</p>
<p>x[1], x[2]: area of the node on the axis and at the edge. x[3]: heat into the air. x[4]: heat through the face of a ring between fixed
temperatures. x[5], x[6]: average temperature of the top and bottom nodes. x[7]: temperature of the top node on the axis. The start values of
x[1] to x[7] are known by hand; the cooling after that is compared with its baseline.</p>
<p>Status: validated (reference: areas of the rings, heat flows and averages of the start temperatures, by hand).</p>
</html>"));
end ClassicalCylinder_EndFaces;
