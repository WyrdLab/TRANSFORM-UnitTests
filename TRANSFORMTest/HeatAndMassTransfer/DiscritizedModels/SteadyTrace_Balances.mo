within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model SteadyTrace_Balances
  "Steady trace-substance balances in the conduction walls and solid volumes follow the steady answer"
  extends TRANSFORM.Icons.Example;
  // Plane walls of 4 volumes between C_a at x = 0 (ramped 1 -> 2 mol/m3) and C = 0 at x = L, no source.
  // Fick's law with a constant diffusion coefficient gives C(x) = C_a*(1 - x/L). Port a1 exposes the
  // state of volume 1 (the default), so the volumes sit at x/L = 0, 0.375, 0.625 and 0.875:
  // Cs = C_a*{1, 0.625, 0.375, 0.125}. The 2-D wall has a steady energy balance only; its trace
  // balance follows energyDynamics by default.
  // Solid volumes fed nC_gen = 0.5 -> 1 mol/s and drained through R = 1 s/m3 to C = 2 mol/m3:
  // C = 2 + nC_gen*R. x[6] sums the scaled amounts nCs_scaled = C*V/C_nominal (C_nominal = 1e-6 mol/m3) of one
  // volume of each class: the solid volumes (V = 1 m3) and wall volumes of 0.025, 0.0125 and 0.00625 m3.
  package Mat = TRANSFORM.Media.Solids.CustomSolids.Lambda_1_d_7990_cp_500;
  package Geo = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  package DM = TRANSFORM.HeatAndMassTransfer.DiscritizedModels;
  package MBC = TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Mass;
  import Modelica.Fluid.Types.Dynamics;
  Modelica.Blocks.Sources.Ramp C_a(height=1, duration=10, offset=1) "Concentration at x = 0";
  Modelica.Blocks.Sources.Ramp n_gen(height=0.5, duration=10, offset=0.5) "Feed of the solid volumes";
  DM.HMTransfer_1D wall1D(traceDynamics=Dynamics.SteadyState, redeclare package Material = Mat,
    redeclare model Geometry = Geo.Plane_1D(nX=4, length_x=0.1, length_y=1, length_z=1),
    redeclare model DiffusionCoeff =
      TRANSFORM.Media.ClosureModels.MassDiffusionCoefficient.Models.GenericCoefficient(D_ab0=1e-6));
  DM.HMTransfer_2D wall2D(energyDynamics=Dynamics.SteadyState, redeclare package Material = Mat,
    redeclare model Geometry = Geo.Plane_2D(nX=4, nY=2, length_x=0.1, length_y=1, length_z=1),
    redeclare model DiffusionCoeff =
      TRANSFORM.Media.ClosureModels.MassDiffusionCoefficient.Models.GenericCoefficient(D_ab0=1e-6));
  DM.HMTransfer_3D wall3D(traceDynamics=Dynamics.SteadyState, redeclare package Material = Mat,
    redeclare model Geometry = Geo.Plane_3D(nX=4, nY=2, nZ=2, length_x=0.1, length_y=1, length_z=1),
    redeclare model DiffusionCoeff =
      TRANSFORM.Media.ClosureModels.MassDiffusionCoefficient.Models.GenericCoefficient(D_ab0=1e-6));
  MBC.Concentration hi1(use_port=true), lo1(C={0}), hi2(use_port=true), lo2(C={0}), hi3(use_port=true), lo3(C={0});
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature T2(T=300) "Fixes the steady 2-D wall's temperature";
  TRANSFORM.HeatAndMassTransfer.Volumes.UnitVolume_wTraceMass vol(traceDynamics=Dynamics.SteadyState, V=1, d=7990,
    cp=500, nC_gen={n_gen.y});
  TRANSFORM.HeatAndMassTransfer.Volumes.UnitVolume_wTraceMass_withMedia volMedia(traceDynamics=Dynamics.SteadyState,
    V=1, redeclare package Material = Mat, nC_gen={n_gen.y});
  TRANSFORM.HeatAndMassTransfer.Resistances.Mass.Specified_Resistance res(R_val={1}), resMedia(R_val={1});
  MBC.Concentration sink(C={2}), sinkMedia(C={2});
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={wall1D.Cs[2, 1], wall2D.Cs[3, 2, 1],
    wall3D.Cs[4, 2, 2, 1], vol.C[1], volMedia.C[1], vol.nCs_scaled[1] + volMedia.nCs_scaled[1] +
    wall1D.nCs_scaled[2, 1] + wall2D.nCs_scaled[3, 2, 1] + wall3D.nCs_scaled[4, 2, 2, 1]});
equation
  connect(C_a.y, hi1.C_ext[1]);
  connect(C_a.y, hi2.C_ext[1]);
  connect(C_a.y, hi3.C_ext[1]);
  connect(hi1.port, wall1D.portM_a1);
  connect(wall1D.portM_b1, lo1.port);
  for j in 1:2 loop
    connect(hi2.port, wall2D.portM_a1[j]);
    connect(wall2D.portM_b1[j], lo2.port);
    connect(T2.port, wall2D.port_a1[j]);
    for k in 1:2 loop
      connect(hi3.port, wall3D.portM_a1[j, k]);
      connect(wall3D.portM_b1[j, k], lo3.port);
    end for;
  end for;
  connect(vol.portM, res.port_a);
  connect(res.port_b, sink.port);
  connect(volMedia.portM, resMedia.port_a);
  connect(resMedia.port_b, sinkMedia.port);
  annotation (experiment(StopTime=10, __Dymola_NumberOfIntervals=100, Tolerance=1e-6, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Trace-substance balances set to steady state (<code>traceDynamics = SteadyState</code>, or a steady
<code>energyDynamics</code> that <code>traceDynamics</code> follows) in <code>HMTransfer_1D</code>,
<code>HMTransfer_2D</code>, <code>HMTransfer_3D</code>, <code>UnitVolume_wTraceMass</code> and
<code>UnitVolume_wTraceMass_withMedia</code>. The walls give the straight-line profile of Fick's law, the
volumes the balance of feed and drain. Status: validated (reference: Fick's law and the volume balance,
by hand).</p>
</html>"));
end SteadyTrace_Balances;
