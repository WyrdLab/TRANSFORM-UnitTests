within TRANSFORMTest.HeatAndMassTransfer.Geometry;
model ClosedRings "Rings of 6, 12, 13 and 24 sectors are closed: heat runs both ways around"
  extends TRANSFORM.Icons.Example;
  package Mat = TRANSFORM.Media.Solids.CustomSolids.Lambda_50_d_7990_cp_500;
  package Geo = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  model Ring "Ring heated in sector 1 and cooled in sector nSink, its ends connected"
    parameter Integer n "Sectors";
    parameter Integer nSink "Cooled sector";
    input SI.HeatFlowRate Q "Heat into sector 1";
    TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_1D ring(
      redeclare package Material = Mat,
      energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
      T_a1_start=300,
      redeclare model Geometry = Geo.Cylinder_1D_theta(nTheta=n, r_inner=0.1, r_outer=0.12, length_z=0.5),
      redeclare model InternalHeatModel =
          TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.GenericHeatGeneration (
           Q_gens={if i == 1 then Q else 0 for i in 1:n}));
    TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature sink(T=300);
    SI.TemperatureDifference dT=ring.materials[1].T - 300 "Heated above cooled sector";
    Real share=ring.Q_flows_1[2]/Q "Part of the heat that runs from sector 1 to sector 2";
  equation
    connect(ring.port_a1, ring.port_b1);
    connect(sink.port, ring.port_external[nSink]);
  end Ring;
  model Shapes "All shapes divided around the axis or from pole to pole: how many of their lines of volumes are closed"
    parameter Integer nTheta=6 "Volumes around the axis";
    parameter Integer nPhi=4 "Volumes from pole to pole";
    parameter SI.Angle angle_theta=2*Modelica.Constants.pi "Angle around the axis";
    parameter SI.Angle angle_phi=Modelica.Constants.pi "Angle from the pole";
    Geo.Cylinder_1D_theta c_theta(nTheta=nTheta, angle_theta=angle_theta);
    Geo.Cylinder_2D_r_theta c_r_theta(nR=2, nTheta=nTheta, angle_theta=angle_theta);
    Geo.Cylinder_2D_theta_z c_theta_z(nTheta=nTheta, nZ=2, angle_theta=angle_theta);
    Geo.Cylinder_3D c_3D(nR=2, nTheta=nTheta, nZ=2, angle_theta=angle_theta);
    Geo.Sphere_1D_theta s_theta(nTheta=nTheta, angle_theta=angle_theta);
    Geo.Sphere_2D_r_theta s_r_theta(nR=2, nTheta=nTheta, angle_theta=angle_theta);
    Geo.Sphere_2D_theta_phi s_theta_phi(nTheta=nTheta, nPhi=nPhi, angle_theta=angle_theta, angle_phi=angle_phi);
    Geo.Sphere_2D_r_phi s_r_phi(nR=2, nPhi=nPhi, angle_phi=angle_phi);
    Geo.Sphere_3D s_3D(nR=2, nTheta=nTheta, nPhi=nPhi, angle_theta=angle_theta, angle_phi=angle_phi);
    Real nRings=count({c_theta.closedDim_1}) + count(c_r_theta.closedDim_2) + count(c_theta_z.closedDim_1) + sum(count(c_3D.closedDim_2[i, :]) for i in 1:2)
       + count({s_theta.closedDim_1}) + count(s_r_theta.closedDim_2) + count(s_theta_phi.closedDim_1) + sum(count(s_3D.closedDim_2[i, :]) for i in 1:2)
      "Closed lines around the axis: 1 + 2 + 2 + 4 for the cylinders, 1 + 2 + 3*nPhi for the spheres";
    Real nPoles=count(s_r_phi.closedDim_2) + count(s_theta_phi.closedDim_2) + sum(count(s_3D.closedDim_3[i, :]) for i in 1:2)
      "Closed lines from pole to pole: 2 + 3*nTheta";
  end Shapes;
  SI.HeatFlowRate Q=100*(1 + time) "Heat into sector 1 of each ring";
  Ring ring6(n=6, nSink=4, Q=Q);
  Ring ring12(n=12, nSink=7, Q=Q);
  Ring ring13(n=13, nSink=7, Q=Q);
  Ring ring24(n=24, nSink=13, Q=Q);
  Shapes whole "Whole circles and spheres";
  Shapes typed(nTheta=4, nPhi=2, angle_theta=6.2831853, angle_phi=3.1415927) "The same with angles as a user types them";
  Shapes short(nTheta=4, nPhi=2, angle_theta=2*Modelica.Constants.pi - 1e-5, angle_phi=Modelica.Constants.pi - 1e-5) "Not quite closed";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=10, x={ring6.dT,ring12.dT,ring13.dT,ring24.dT,ring12.share,ring13.share,whole.nRings,whole.nPoles,typed.nRings + typed.nPoles,32 - short.nRings - short.nPoles})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
protected
  function count "Number of true elements"
    input Boolean b[:];
    output Real n;
  algorithm
    n := sum(if b[i] then 1.0 else 0.0 for i in 1:size(b, 1));
  end count;
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for whole circles divided into sectors, for numbers of sectors whose angles do not add up to exactly 2&pi; in floating-point
numbers. Four steady rings in one dimension are heated in sector 1 with 100 to 200 W and cooled at 300 K on the opposite side, sector 7 of 13
in the odd one.</p>
<p>x[1] to x[4]: heated above cooled sector for 6, 12, 13 and 24 sectors. x[5], x[6]: part of the heat that runs from sector 1 to sector 2, for
12 and 13 sectors: 1/2 and 7/13. x[7]: number of closed lines around the axis in all cylinders and spheres, with 6 volumes each, 24. x[8]: number
of closed lines from pole to pole in the spheres, with 4 volumes each, 20. x[9]: both together for angles typed as 6.2831853 and 3.1415927,
which must count as whole, and 4 volumes around the axis and 2 from pole to pole, 32. x[10]: number of open lines for the same volumes with
angles 1e-5 rad short, which must all be open, 32.</p>
<p>Status: validated (reference: two thermal resistances in parallel, by hand).</p>
</html>"));
end ClosedRings;
