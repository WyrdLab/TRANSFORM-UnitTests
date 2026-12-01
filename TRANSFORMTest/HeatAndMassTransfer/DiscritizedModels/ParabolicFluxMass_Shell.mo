within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model ParabolicFluxMass_Shell "Tracer through a thick layer with ParabolicFluxMass, three state layouts"
  extends TRANSFORM.Icons.Example;
  package Mat=TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_8000_cp_500;
  package Geo=TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  package BC=TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat;
  package MBC=TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Mass;
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.HMTransfer_1D w1(
    exposeState_a1=true,
    exposeState_b1=false,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_1D_r(nR=3,r_inner=1,r_outer=4.75,length_z=1),
    redeclare model ConductionModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.ParabolicFlux,
    redeclare model DiffusionModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.ParabolicFluxMass,
    redeclare model DiffusionCoeff = TRANSFORM.Media.ClosureModels.MassDiffusionCoefficient.Models.GenericCoefficient(D_ab0=1e-6));
  BC.Temperature h_w1a(T=400), h_w1b(T=300);
  MBC.Concentration m_w1a(C={1}), m_w1b(C={0});
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.HMTransfer_1D w2(
    exposeState_a1=false,
    exposeState_b1=true,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_1D_r(nR=3,r_inner=1,r_outer=4.75,length_z=1),
    redeclare model ConductionModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.ParabolicFlux,
    redeclare model DiffusionModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.ParabolicFluxMass,
    redeclare model DiffusionCoeff = TRANSFORM.Media.ClosureModels.MassDiffusionCoefficient.Models.GenericCoefficient(D_ab0=1e-6));
  BC.Temperature h_w2a(T=400), h_w2b(T=300);
  MBC.Concentration m_w2a(C={1}), m_w2b(C={0});
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.HMTransfer_1D w3(
    exposeState_a1=false,
    exposeState_b1=false,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Cylinder_1D_r(nR=3,r_inner=1,r_outer=4.75,length_z=1),
    redeclare model ConductionModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.ParabolicFlux,
    redeclare model DiffusionModel = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.ParabolicFluxMass,
    redeclare model DiffusionCoeff = TRANSFORM.Media.ClosureModels.MassDiffusionCoefficient.Models.GenericCoefficient(D_ab0=1e-6));
  BC.Temperature h_w3a(T=400), h_w3b(T=300);
  MBC.Concentration m_w3a(C={1}), m_w3b(C={0});
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=3,
    x={w1.portM_a1.n_flow[1], w2.portM_a1.n_flow[1], w3.portM_a1.n_flow[1]},
    x_reference=fill(2*Modelica.Constants.pi*1e-6/log(4.75), 3))
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(w1.port_a1, h_w1a.port);
  connect(w1.port_b1, h_w1b.port);
  connect(w1.portM_a1, m_w1a.port);
  connect(w1.portM_b1, m_w1b.port);
  connect(w2.port_a1, h_w2a.port);
  connect(w2.port_b1, h_w2b.port);
  connect(w2.portM_a1, m_w2a.port);
  connect(w2.portM_b1, m_w2b.port);
  connect(w3.port_a1, h_w3a.port);
  connect(w3.port_b1, h_w3b.port);
  connect(w3.portM_a1, m_w3a.port);
  connect(w3.portM_b1, m_w3b.port);
  annotation (experiment(StopTime=1e9, Tolerance=1e-8), Documentation(info="<html>
<p>The tracer flow through a thick layer equals the exact value with three volumes.</p>
</html>"));
end ParabolicFluxMass_Shell;
