within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model ParabolicFluxMass_2D3D "Trace substances in cylinders divided in two and three dimensions with ParabolicFluxMass, exact in each direction"
  extends TRANSFORM.Icons.Example;
  constant Modelica.Units.SI.Time tau=1 "Time in which the concentration rises by 1 mol/m3";
  package Mat = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_8000_cp_500;
  package Geo = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  package DM = TRANSFORM.HeatAndMassTransfer.DiscritizedModels;
  package MBC = TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Mass;
  package Diff = TRANSFORM.Media.ClosureModels.MassDiffusionCoefficient.Models;
  import Modelica.Fluid.Types.Dynamics;
  SI.Concentration C_a=1 + time/tau "Concentration at the first face, substance 1";
  Real n_ppp=1e-6*(1 + time) "Source of both substances per unit volume [mol/(m3.s)]";
  // Thick layer without a source, flow along the radius (dimension 1)
  DM.HMTransfer_2D radial2(nC=2, traceDynamics=Dynamics.SteadyState,
    exposeState_a1=false, exposeState_a2=false, redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_2D_r_z(nR=3, nZ=2, r_inner=0.1, r_outer=0.475, length_z=0.5),
    redeclare model DiffusionModel = DM.BaseClasses.Dimensions_2.ParabolicFluxMass,
    redeclare model DiffusionCoeff = Diff.GenericCoefficient(D_abs0={1e-6,3e-6}));
  MBC.Concentration_multi r2a(nPorts=2, nC=2, use_port=true, C_ext={{C_a,0} for k in 1:2}), r2b(nPorts=2, nC=2, C=fill({0,2}, 2));
  DM.HMTransfer_3D radial3(nC=2, traceDynamics=Dynamics.SteadyState,
    exposeState_a1=false, exposeState_a2=false, exposeState_a3=false, redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_3D(nR=3, nTheta=2, nZ=1, r_inner=0.1, r_outer=0.475, angle_theta=2, length_z=0.5),
    redeclare model DiffusionModel = DM.BaseClasses.Dimensions_3.ParabolicFluxMass,
    redeclare model DiffusionCoeff = Diff.GenericCoefficient(D_abs0={1e-6,3e-6}));
  MBC.Concentration_multi r3a[2](each nPorts=1, each nC=2, each use_port=true, C_ext={{{C_a,0}} for j in 1:2}), r3b[2](each nPorts=1, each nC=2, each C={{0,2}});
  // Uniform source, flow along the axis or around it
  DM.HMTransfer_2D axial2(nC=2, traceDynamics=Dynamics.SteadyState,
    exposeState_a1=false, exposeState_a2=false, redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_2D_r_z(nR=2, nZ=4, r_inner=0.1, r_outer=0.2, length_z=1.2),
    redeclare model DiffusionModel = DM.BaseClasses.Dimensions_2.ParabolicFluxMass,
    redeclare model InternalMassModel = DM.BaseClasses.Dimensions_2.VolumetricMassGeneration(n_ppp={n_ppp,n_ppp}),
    redeclare model DiffusionCoeff = Diff.GenericCoefficient(D_abs0={1e-6,3e-6}));
  MBC.Concentration_multi z2a(nPorts=2, nC=2, use_port=true, C_ext={{C_a,0} for i in 1:2}), z2b(nPorts=2, nC=2, C=fill({0,2}, 2));
  DM.HMTransfer_3D axial3(nC=2, traceDynamics=Dynamics.SteadyState,
    exposeState_a1=false, exposeState_a2=false, exposeState_a3=false, redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_3D(nR=2, nTheta=1, nZ=4, r_inner=0.1, r_outer=0.2, angle_theta=2, length_z=1.2),
    redeclare model DiffusionModel = DM.BaseClasses.Dimensions_3.ParabolicFluxMass,
    redeclare model InternalMassModel = DM.BaseClasses.Dimensions_3.VolumetricMassGeneration(n_ppp={n_ppp,n_ppp}),
    redeclare model DiffusionCoeff = Diff.GenericCoefficient(D_abs0={1e-6,3e-6}));
  MBC.Concentration_multi z3a[2](each nPorts=1, each nC=2, each use_port=true, C_ext={{{C_a,0}} for i in 1:2}), z3b[2](each nPorts=1, each nC=2, each C={{0,2}});
  DM.HMTransfer_3D arc3(nC=2, traceDynamics=Dynamics.SteadyState,
    exposeState_a1=false, exposeState_a2=false, exposeState_a3=false, redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_3D(nR=1, nTheta=4, nZ=2, r_inner=0.5, r_outer=0.7, angle_theta=2, length_z=0.5),
    redeclare model DiffusionModel = DM.BaseClasses.Dimensions_3.ParabolicFluxMass,
    redeclare model InternalMassModel = DM.BaseClasses.Dimensions_3.VolumetricMassGeneration(n_ppp={n_ppp,n_ppp}),
    redeclare model DiffusionCoeff = Diff.GenericCoefficient(D_abs0={1e-6,3e-6}));
  MBC.Concentration_multi t3a(nPorts=2, nC=2, use_port=true, C_ext={{C_a,0} for k in 1:2}), t3b(nPorts=2, nC=2, C=fill({0,2}, 2));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={sum(radial2.portM_a1.n_flow[1]),sum(radial2.portM_a1.n_flow[2]),
        sum(radial3.portM_a1.n_flow[1]),axial2.Cs[1, 1, 1],axial2.Cs[2, 3, 2],axial3.Cs[2, 1, 2, 1],arc3.Cs[1, 1, 2, 1],arc3.Cs[1, 3, 1, 2]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(r2a.port, radial2.portM_a1);
  connect(radial2.portM_b1, r2b.port);
  connect(z2a.port, axial2.portM_a2);
  connect(axial2.portM_b2, z2b.port);
  for j in 1:2 loop
    connect(r3a[j].port, radial3.portM_a1[j, :]);
    connect(radial3.portM_b1[j, :], r3b[j].port);
    connect(z3a[j].port, axial3.portM_a3[j, :]);
    connect(axial3.portM_b3[j, :], z3b[j].port);
  end for;
  connect(t3a.port, arc3.portM_a2[1, :]);
  connect(arc3.portM_b2[1, :], t3b.port);
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>ParabolicFluxMass</code> in two and three dimensions, in each direction, with two substances whose diffusion
coefficients are 1e-6 and 3e-6 m2/s. The first substance has 1 to 2 mol/m3 at the first face and none at the other, the second none and
2 mol/m3.</p>
<p>x[1], x[2]: flow of each substance along the radius of a thick cylinder layer in 2-D. x[3]: the same layer over an arc of 2 rad in 3-D, first substance.
x[4], x[5]: average concentration of slice 1 (first substance) and slice 3 (second) of a tube with a uniform source and diffusion along
its axis, in 2-D. x[6]: slice 2 of the same tube in 3-D. x[7], x[8]: average concentration of sector 1 (first substance) and sector 3 (second) of an arc
with a uniform source and diffusion around the axis.</p>
<p>Status: validated (reference: exact solutions, 2*pi*D*L*dC/ln(r_outer/r_inner) for the layer and the average of a parabola over a
volume for the source).</p>
</html>"));
end ParabolicFluxMass_2D3D;
