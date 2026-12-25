within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model ClassicalCylinder_SteadyMethods "Steady rods with a uniform heat source and the four 1-D methods of Cylinder_FD"
  extends TRANSFORM.Icons.Example;
  package CM = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.ClassicalMethod;
  package Methods = CM.Cylindrical.SolutionMethods;
  parameter SI.Time t_end=1 "Length of the run";
  parameter Real q(unit="W/m3")=8e6 "Heat source at the end of the run";
  model Rod = CM.Cylinder_FD (
      redeclare package Material = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_8000_cp_500,
      energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
      r_outer=0.02,
      length=0.12,
      Tref=400,
      use_q_ppp=true);
  // Heat leaves at the outer surface, with another coefficient at each height
  Rod radial_node(nR=4, nZ=3, redeclare model SolutionMethod_FD = Methods.NodeCentered_1DRadial);
  Rod radial_volume(nR=9, nZ=3, zs={0.015,0.05,0.095}, redeclare model SolutionMethod_FD = Methods.AxVolCentered_1DRadial);
  CM.BoundaryConditions.Convection_FD film_node(nNodes=3, alphas={500,1000,2000}, Areas=radial_node.solutionMethod.A_outer);
  CM.BoundaryConditions.Convection_FD film_volume(nNodes=3, alphas={500,1000,2000}, Areas=radial_volume.solutionMethod.A_outer);
  CM.BoundaryConditions.FixedTemperature_FD coolant[2](each nNodes=3, each T={300,310,320});
  // Heat leaves at the end faces, held at 300 and 350 K
  Rod axial_node(nR=3, nZ=7, redeclare model SolutionMethod_FD = Methods.NodeCentered_1DAxial);
  Rod axial_volume(nR=3, nZ=4, zs={0.015,0.045,0.075,0.105}, redeclare model SolutionMethod_FD = Methods.AxVolCentered_1DAxial);
  CM.BoundaryConditions.FixedTemperature_FD bottom[2](each nNodes=3, each T=fill(300, 3));
  CM.BoundaryConditions.FixedTemperature_FD top[2](each nNodes=3, each T=fill(350, 3));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={radial_node.solutionMethod.Ts[1, 1],radial_node.solutionMethod.Ts[3, 3],radial_volume.solutionMethod.Ts[1, 2],
        sum(film_volume.port_a.Q_flow),axial_node.solutionMethod.Ts[2, 4],sum(axial_node.heatPorts_bottom.Q_flow),axial_volume.solutionMethod.Ts[1, 2],sum(axial_volume.heatPorts_top.Q_flow)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  radial_node.q_ppp_input = fill(q*time/t_end, 4, 3);
  radial_volume.q_ppp_input = fill(q*time/t_end, 9, 3);
  axial_node.q_ppp_input = fill(q*time/t_end, 3, 7);
  axial_volume.q_ppp_input = fill(q*time/t_end, 3, 4);
  connect(radial_node.heatPorts_outer, film_node.port_a);
  connect(film_node.port_b, coolant[1].port);
  connect(radial_volume.heatPorts_outer, film_volume.port_a);
  connect(film_volume.port_b, coolant[2].port);
  connect(axial_node.heatPorts_bottom, bottom[1].port);
  connect(axial_node.heatPorts_top, top[1].port);
  connect(axial_volume.heatPorts_bottom, bottom[2].port);
  connect(axial_volume.heatPorts_top, top[2].port);
  annotation (experiment(StopTime=1, Interval=0.02, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the methods <code>NodeCentered_1DRadial</code>, <code>AxVolCentered_1DRadial</code>, <code>NodeCentered_1DAxial</code> and
<code>AxVolCentered_1DAxial</code> of <code>Cylinder_FD</code> with a steady energy balance, and for <code>Convection_FD</code>. Rods of 40 mm diameter and 120 mm length
with a uniform heat source that rises from 0 to 8 MW/m3. The temperature between the nodes is then a parabola, which the methods give exactly with any number of nodes.</p>
<p>Two rods are cooled at the outer surface, where the coefficient and the coolant temperature differ with the height. x[1], x[2]: axis at the bottom and third of four
nodes at the top, nodes on the end faces. x[3], x[4]: axis at the middle height, and heat into the coolant, nodes at the centers of three volumes of 30, 40 and 50 mm.
Two rods are held at 300 K at the bottom and 350 K at the top. x[5], x[6]: middle of the rod, and heat into its bottom, nodes on the end faces. x[7], x[8]: second of four
volumes, and heat into the top. There the two temperatures belong to the centers of the end volumes.</p>
<p>Status: validated (reference: exact solution of steady conduction with a uniform source, by hand).</p>
</html>"));
end ClassicalCylinder_SteadyMethods;
