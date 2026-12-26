within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model ModelicaMethod_RingStates "Closed rings and a shell from pole to pole with the states at the other ports than in ModelicaMethod_Ring"
  extends TRANSFORM.Icons.Example;
  package Geo = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  package MM = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.ModelicaMethod;
  package Mat = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_8000_cp_500;
  import Modelica.Constants.pi;
  import Modelica.Fluid.Types.Dynamics;
  parameter SI.Angle dtheta[5]={0.6,1.0,1.4,0.9,2*pi - 3.9} "Unequal sectors of a ring";
  parameter SI.Power Q[5]={300,0,0,-200,-100} "Heat of the sectors: what goes in comes out";
  parameter SI.Power Q_shell[4]={400,-100,-350,50} "Heat of the parts of the shell";
  MM.Conduction_1D ring(
    exposeState_a1=false,
    exposeState_b1=true,
    energyDynamics=Dynamics.FixedInitial,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_1D_theta (nTheta=5, r_inner=0.04, r_outer=0.05, length_z=0.1, dthetas=dtheta),
    Q_gen=Q,
    T_a1_start=400) "Seam at the first sector";
  MM.Conduction_12D ring2(
    use_dim1=false,
    use_dim2=true,
    energyDynamics=Dynamics.FixedInitial,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_2D_r_theta (nR=1, nTheta=5, r_inner=0.04, r_outer=0.06, length_z=0.1, dthetas={dtheta}),
    Q_gen={Q},
    Ts_start=fill(500, 1, 5)) "Seam at the last sector";
  MM.Conduction_123D ring3(
    use_dim1=false,
    use_dim2=true,
    exposeState_a2=false,
    exposeState_b2=true,
    energyDynamics=Dynamics.FixedInitial,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_3D (nR=1, nTheta=5, nZ=1, r_inner=0.03, r_outer=0.05, length_z=0.1, dthetas={{{dtheta[j]} for j in 1:5}}),
    Q_gen={{{Q[j]} for j in 1:5}},
    Ts_start=fill(600, 1, 5, 1)) "Seam at the first sector";
  MM.Conduction_123D shell(
    use_dim1=false,
    use_dim3=true,
    exposeState_b3=true,
    energyDynamics=Dynamics.FixedInitial,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Sphere_3D (nR=1, nTheta=1, nPhi=4, r_inner=0.08, r_outer=0.1),
    Q_gen={{Q_shell}},
    Ts_start=fill(700, 1, 1, 4)) "Shell from pole to pole, states at both poles";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={ring.unitCell[1].T,ring.unitCell[5].T,ring2.unitCell[1, 1].T,ring2.unitCell[1, 4].T,ring3.unitCell[1, 1, 1].T,
        shell.unitCell[1, 1, 1].T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(ring.port_b1, ring.port_a1);
  connect(ring2.port_b2, ring2.port_a2);
  connect(ring3.port_b2, ring3.port_a2);
  annotation (experiment(StopTime=400, Interval=4, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the closed geometries in <code>DiscritizedModels.ModelicaMethod</code>: the rings of <code>ModelicaMethod_Ring</code> with the state at the other of the two
joined ports, and the spherical shell from pole to pole with <code>Conduction_123D</code>. Which port has the state does not change the result.</p>
<p>x[1], x[2]: temperatures of the first and the last sector with <code>Conduction_1D</code>, state at <code>port_b1</code>. x[3], x[4]: first and fourth sector of a thicker ring with
<code>Conduction_12D</code>, state at <code>port_a2</code>. x[5]: first sector with <code>Conduction_123D</code>, state at <code>port_b2</code>. x[6]: part at the pole of the shell, states at both poles.</p>
<p>Status: validated (reference: network of the sectors, solved outside Modelica).</p>
</html>"));
end ModelicaMethod_RingStates;
