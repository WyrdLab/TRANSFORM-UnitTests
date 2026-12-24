within TRANSFORMTest.HeatAndMassTransfer.Resistances;
model MassPlane_Slab "Diffusion of two substances into a slab built from lumped volumes and plane resistances"
  extends TRANSFORM.Icons.Example;
  model Slab "One side at a fixed concentration, the other closed, nParallel slabs"
    parameter Integer n=5 "# of volumes";
    parameter Real nParallel=3 "# of slabs";
    parameter SI.Length L=0.01 "Thickness";
    parameter SI.Area A=0.1 "Area of one slab";
    parameter SI.DiffusionCoefficient D[2]={2e-8,8e-8} "Diffusion coefficients";
    TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Mass.Concentration side(nC=2, C={8,3});
    TRANSFORM.HeatAndMassTransfer.Resistances.Mass.Plane surface(
      nC=2,
      L=0.5*L/n,
      crossArea=nParallel*A,
      D_ab=D);
    TRANSFORM.HeatAndMassTransfer.Resistances.Mass.Plane plane[n - 1](
      each nC=2,
      each L=L/n,
      each crossArea=nParallel*A,
      each D_ab=D);
    TRANSFORM.HeatAndMassTransfer.Volumes.UnitVolume_wTraceMass volume[n](
      each nParallel=nParallel,
      each V=A*L/n,
      each d=2000,
      each cp=900,
      each nC=2,
      each C_start={2,5},
      each energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
      each traceDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial);
    SI.Concentration C_mean[2]={sum(volume.C[k])/n for k in 1:2} "Mean concentrations";
  equation
    connect(side.port, surface.port_a);
    connect(surface.port_b, volume[1].portM);
    connect(volume[1:n - 1].portM, plane.port_a);
    connect(plane.port_b, volume[2:n].portM);
  end Slab;
  Slab coarse(n=5);
  Slab fine(n=20);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={fine.C_mean[1],fine.C_mean[2],coarse.C_mean[1],coarse.C_mean[2],sum(coarse.volume.nCs_scaled[1])*1e-6,
        fine.surface.port_a.n_flow[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1000, Interval=5, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Resistances.Mass.Plane</code> and <code>Volumes.UnitVolume_wTraceMass</code>. Two substances diffuse into three equal
slabs that start with a uniform concentration; one side is kept at another concentration and the other side is closed. The first substance goes in, the
second comes out.</p>
<p>x[1], x[2]: mean concentrations with 20 volumes. x[3], x[4]: the same with 5 volumes. x[5]: moles of the first substance in one slab with 5
volumes. x[6]: flow of the first substance into all slabs with 20 volumes.</p>
<p>Status: validated (reference: series solution of the diffusion equation for 20 volumes; exact solution of the five balance equations for 5 volumes,
both calculated outside Modelica).</p>
</html>"));
end MassPlane_Slab;
