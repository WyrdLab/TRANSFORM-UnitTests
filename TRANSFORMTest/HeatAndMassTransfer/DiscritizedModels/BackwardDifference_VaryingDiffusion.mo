within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model BackwardDifference_VaryingDiffusion "Diffusion through walls that are hotter on one side, with BackwardDifferenceMass_1O"
  extends TRANSFORM.Icons.Example;
  package Geo = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  package DM = TRANSFORM.HeatAndMassTransfer.DiscritizedModels;
  package Dim1 = DM.BaseClasses.Dimensions_1;
  package BC = TRANSFORM.HeatAndMassTransfer.BoundaryConditions;
  import Modelica.Fluid.Types.Dynamics;
  parameter SI.Time t_end=100 "Length of the run";
  model Wall = DM.HMTransfer_1D (
      nC=2,
      exposeState_a1=false,
      exposeState_b1=false,
      energyDynamics=Dynamics.SteadyState,
      traceDynamics=Dynamics.SteadyState,
      T_a1_start=600,
      T_b1_start=900,
      redeclare package Material = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_8000_cp_500,
      redeclare model ConductionModel = Dim1.BackwardDifference_1O,
      redeclare model DiffusionModel = Dim1.BackwardDifferenceMass_1O,
      redeclare model DiffusionCoeff = TRANSFORM.Media.ClosureModels.MassDiffusionCoefficient.Models.ArrheniusEquation (
            use_RecordData=false,
            D_abs0={4e-6,2e-6},
            Eas={2e4,3e4})) "Steady wall whose diffusion coefficients rise with the temperature";
  Wall uneven(redeclare model Geometry = Geo.Plane_1D (nX=5, dxs={0.002,0.004,0.003,0.006,0.005}, length_y=0.5, length_z=0.8)) "Five layers of unequal thickness"
    annotation (Placement(transformation(extent={{-10,20},{10,40}})));
  Wall fine(redeclare model Geometry = Geo.Plane_1D (nX=40, length_x=0.02, length_y=0.5, length_z=0.8)) "The same wall in 40 layers"
    annotation (Placement(transformation(extent={{-10,-40},{10,-20}})));
  BC.Heat.Temperature cold[2](each T=600);
  BC.Heat.Temperature hot[2](each use_port=true, each T_ext=700 + 300*time/t_end);
  BC.Mass.Concentration rich[2](each nC=2, each C={8,5});
  BC.Mass.Concentration lean[2](each nC=2, each C={2,1});
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={uneven.portM_a1.n_flow[1]*1e6,uneven.portM_a1.n_flow[2]*1e6,uneven.Cs[3, 1],uneven.Cs[4, 2],
        fine.portM_a1.n_flow[1]*1e6,fine.portM_a1.n_flow[2]*1e6})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(cold[1].port, uneven.port_a1);
  connect(hot[1].port, uneven.port_b1);
  connect(cold[2].port, fine.port_a1);
  connect(hot[2].port, fine.port_b1);
  connect(rich[1].port, uneven.portM_a1);
  connect(lean[1].port, uneven.portM_b1);
  connect(rich[2].port, fine.portM_a1);
  connect(lean[2].port, fine.portM_b1);
  annotation (experiment(StopTime=100, Interval=1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>BackwardDifferenceMass_1O</code> with a diffusion coefficient that is not the same in neighboring volumes. Two substances diffuse, steady, through a plane
wall of 20 mm that is 600 K on one side and heats up from 700 to 1000 K on the other. Their coefficients follow the Arrhenius equation at the temperature of each volume.</p>
<p>x[1], x[2]: molar flow rates of both substances in 1e-6 mol/s, five layers of unequal thickness. x[3], x[4]: first concentration in the third and second concentration in the fourth layer.
x[5], x[6]: as x[1], x[2], for 40 equal layers.</p>
<p>Status: validated (reference: for five layers the steps in series with the mean coefficient of the two neighbors, by hand; for 40 layers the integral of 1/D over the wall).</p>
</html>"));
end BackwardDifference_VaryingDiffusion;
