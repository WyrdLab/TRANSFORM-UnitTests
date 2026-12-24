within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model ClassicalCylinder_TransientMethods "Cooling tubes and the four 1-D methods of Cylinder_FD, with few and with many nodes"
  extends TRANSFORM.Icons.Example;
  package CM = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.ClassicalMethod;
  package Methods = CM.Cylindrical.SolutionMethods;
  import Modelica.Constants.pi;
  parameter SI.Time t_end=100 "Length of the run";
  constant SI.Length height=0.06 "Length of the tubes";
  model Tube = CM.Cylinder_FD (
      redeclare package Material = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_8000_cp_500,
      energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
      r_inner=0.01,
      r_outer=0.03,
      length=height);
  model Cooled "Tube at 500 K, cooled at the outer surface by a fluid at 300 K"
    parameter Integer nR;
    parameter Boolean atEnds "= true for nodes on the end faces";
    parameter SI.Length zs[3]=if atEnds then {0,0.5*height,height} else {height/6,height/2,5*height/6};
    parameter SI.CoefficientOfHeatTransfer alphas[3]={300,1000,3000} "Bottom, middle and top";
    replaceable model Method = Methods.NodeCentered_1DRadial constrainedby CM.Cylindrical.BaseClasses.Partial_FDCond_Cylinder;
    Tube tube(nR=nR, nZ=3, zs=zs, Tref=500, redeclare model SolutionMethod_FD = Method);
    CM.BoundaryConditions.Convection_FD film(nNodes=3, alphas=alphas, Areas=tube.solutionMethod.A_outer);
    CM.BoundaryConditions.FixedTemperature_FD fluid(nNodes=3, T=fill(300, 3));
  equation
    connect(tube.heatPorts_outer, film.port_a);
    connect(film.port_b, fluid.port);
  end Cooled;
  Cooled node5(nR=5, atEnds=true);
  Cooled node20(nR=20, atEnds=true, alphas={300,600,3000});
  Cooled volume5(nR=5, atEnds=false, redeclare model Method = Methods.AxVolCentered_1DRadial);
  Cooled volume20(nR=20, atEnds=false, redeclare model Method = Methods.AxVolCentered_1DRadial);
  // Insulated tubes with half a cosine along the axis, of another size at each radius
  Tube axial_node4(nR=3, nZ=4, Ts_start={{500 + 40*i*cos(pi*(j - 1)/3) for j in 1:4} for i in 1:3}, redeclare model SolutionMethod_FD = Methods.NodeCentered_1DAxial);
  Tube axial_node16(nR=3, nZ=16, Ts_start={{500 + 40*i*cos(pi*(j - 1)/15) for j in 1:16} for i in 1:3}, redeclare model SolutionMethod_FD = Methods.NodeCentered_1DAxial);
  Tube axial_volume4(nR=3, nZ=4, zs={(j - 0.5)/4*height for j in 1:4}, Ts_start={{500 + 40*i*cos(pi*(j - 0.5)/4) for j in 1:4} for i in 1:3},
    redeclare model SolutionMethod_FD = Methods.AxVolCentered_1DAxial);
  Tube axial_volume16(nR=3, nZ=16, zs={(j - 0.5)/16*height for j in 1:16}, Ts_start={{500 + 40*i*cos(pi*(j - 0.5)/16) for j in 1:16} for i in 1:3},
    redeclare model SolutionMethod_FD = Methods.AxVolCentered_1DAxial);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={node5.tube.solutionMethod.Ts[1, 1],node20.tube.solutionMethod.Ts[1, 2],volume5.tube.solutionMethod.Ts[1, 2],
        volume20.tube.solutionMethod.Ts[1, 2],axial_node4.solutionMethod.Ts[1, 1],axial_node16.solutionMethod.Ts[2, 1],axial_volume4.solutionMethod.Ts[3, 4],axial_volume16.solutionMethod.Ts[1, 1],axial_node4.solutionMethod.Ts[3, 2]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=100, Interval=1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the methods <code>NodeCentered_1DRadial</code>, <code>AxVolCentered_1DRadial</code>, <code>NodeCentered_1DAxial</code> and
<code>AxVolCentered_1DAxial</code> of <code>Cylinder_FD</code> while tubes of 20 mm inner and 60 mm outer diameter and 60 mm length cool down.</p>
<p>Tubes at 500 K, insulated inside and cooled from outside by a fluid at 300 K, where the coefficient differs with the height. x[1], x[2]: inner surface at the bottom with 5
nodes and at the middle height with 20 nodes along the radius, nodes on the end faces. x[3], x[4]: inner surface at the middle height with 5 and 20 nodes, nodes at the centers of the axial volumes.
Insulated tubes with half a period of a cosine along the axis, which keeps its shape and fades. x[5], x[6]: bottom with 4 and 16 nodes along the axis, nodes on the end
faces. x[7], x[8]: topmost volume of 4 and lowest volume of 16. x[9]: second of the 4 nodes on the end faces, outer surface.</p>
<p>Status: validated (reference: the balances of the nodes solved by eigenvalues outside Modelica for x[1] to x[4], which tend to the exact solution of the tube; the fading
of a cosine profile on a grid for x[5] to x[9]).</p>
</html>"));
end ClassicalCylinder_TransientMethods;
