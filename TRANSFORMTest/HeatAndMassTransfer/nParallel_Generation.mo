within TRANSFORMTest.HeatAndMassTransfer;
model nParallel_Generation "Heat and mass generation in solids with nParallel above 1"
  extends TRANSFORM.Icons.Example;
  package Mat = TRANSFORM.Media.Solids.CustomSolids.Lambda_1_d_7990_cp_500;
  package Geo = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  package DM = TRANSFORM.HeatAndMassTransfer.DiscritizedModels;
  package BC = TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat;
  parameter Real q_ppp = 1e6 "Heat generation per unit volume [W/m3]";
  parameter Real n_ppp = 1 "Mass generation per unit volume [mol/(m3.s)]";
  parameter Real I = 1000 "Current of one bar in the ohmic case [A]";
  // Plane wall of Nellis and Klein, figure 1-8 (TRANSFORM.HeatAndMassTransfer.Examples.ExamplesFrom_NellisAndKlein),
  // one wall and two in parallel; both faces at fixed temperatures.
  DM.Conduction_1D wall_1(nParallel=1, energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    exposeState_a1=false, exposeState_b1=false, redeclare package Material = Mat,
    redeclare model Geometry = Geo.Plane_1D(nX=10, length_x=0.01, length_y=1, length_z=1),
    redeclare model InternalHeatModel = DM.BaseClasses.Dimensions_1.VolumetricHeatGeneration(q_ppp=2e6));
  DM.Conduction_1D wall_N(nParallel=2, energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    exposeState_a1=false, exposeState_b1=false, redeclare package Material = Mat,
    redeclare model Geometry = Geo.Plane_1D(nX=10, length_x=0.01, length_y=1, length_z=1),
    redeclare model InternalHeatModel = DM.BaseClasses.Dimensions_1.VolumetricHeatGeneration(q_ppp=2e6));
  BC.Temperature hot_1(T=353.15), cold_1(T=293.15), hot_N(T=353.15), cold_N(T=293.15);
  // The same wall heated by a current: one wall with I, three in parallel with 3*I (the current of all walls).
  DM.Conduction_1D ohm_1(nParallel=1, energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    exposeState_a1=false, exposeState_b1=false, redeclare package Material = TRANSFORM.Media.Solids.Copper.OFHC_RRR200,
    redeclare model Geometry = Geo.Plane_1D(nX=4, length_x=0.1, length_y=0.01, length_z=0.01),
    redeclare model InternalHeatModel = DM.BaseClasses.Dimensions_1.OhmicHeatGeneration(I=I));
  DM.Conduction_1D ohm_N(nParallel=3, energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyStateInitial,
    exposeState_a1=false, exposeState_b1=false, redeclare package Material = TRANSFORM.Media.Solids.Copper.OFHC_RRR200,
    redeclare model Geometry = Geo.Plane_1D(nX=4, length_x=0.1, length_y=0.01, length_z=0.01),
    redeclare model InternalHeatModel = DM.BaseClasses.Dimensions_1.OhmicHeatGeneration(I=3*I));
  BC.Temperature ohmEnds_1[2](each T=300), ohmEnds_N[2](each T=300);
  // Closed bodies, three in parallel, uniform generation: T = T_start + q_ppp*t/(d*cp), C = n_ppp*t.
  DM.Conduction_2D body2D(nParallel=3, energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    Ts_start=fill(300, 2, 2), redeclare package Material = Mat,
    redeclare model Geometry = Geo.Plane_2D(nX=2, nY=2, length_x=0.1, length_y=0.1, length_z=0.1),
    redeclare model InternalHeatModel = DM.BaseClasses.Dimensions_2.VolumetricHeatGeneration(q_ppp=q_ppp));
  DM.Conduction_3D body3D(nParallel=3, energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    Ts_start=fill(300, 2, 2, 2), redeclare package Material = Mat,
    redeclare model Geometry = Geo.Plane_3D(nX=2, nY=2, nZ=2, length_x=0.1, length_y=0.1, length_z=0.1),
    redeclare model InternalHeatModel = DM.BaseClasses.Dimensions_3.VolumetricHeatGeneration(q_ppp=q_ppp));
  DM.HMTransfer_1D bodyMass(nParallel=3, energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    Ts_start=fill(300, 2), Cs_start=fill(0, 2, 1), redeclare package Material = Mat,
    redeclare model Geometry = Geo.Plane_1D(nX=2, length_x=0.1, length_y=0.1, length_z=0.1),
    redeclare model InternalMassModel = DM.BaseClasses.Dimensions_1.VolumetricMassGeneration(n_ppp={n_ppp}));
  DM.HMTransfer_2D bodyMass2D(nParallel=3, energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    Ts_start=fill(300, 2, 2), Cs_start=fill(0, 2, 2, 1), redeclare package Material = Mat,
    redeclare model Geometry = Geo.Plane_2D(nX=2, nY=2, length_x=0.1, length_y=0.1, length_z=0.1),
    redeclare model InternalMassModel = DM.BaseClasses.Dimensions_2.VolumetricMassGeneration(n_ppp={n_ppp}));
  DM.HMTransfer_3D bodyMass3D(nParallel=3, energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    Ts_start=fill(300, 2, 2, 2), Cs_start=fill(0, 2, 2, 2, 1), redeclare package Material = Mat,
    redeclare model Geometry = Geo.Plane_3D(nX=2, nY=2, nZ=2, length_x=0.1, length_y=0.1, length_z=0.1),
    redeclare model InternalMassModel = DM.BaseClasses.Dimensions_3.VolumetricMassGeneration(n_ppp={n_ppp}));
  // A lumped volume, two in parallel, fed 2 mol/s in total: C = (2/2)*t/V.
  TRANSFORM.HeatAndMassTransfer.Volumes.UnitVolume_wTraceMass_withMedia unitVolume(nParallel=2, V=1,
    redeclare package Material = Mat, C_start={0}, traceDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial);
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Mass.MassFlow feed(n_flow={2});
  final parameter Real dTdt = q_ppp/(7990*500) "Heating rate of a closed body [K/s]";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={
    max(abs(wall_N.materials.T - wall_1.materials.T)),
    max(abs(ohm_N.materials.T - ohm_1.materials.T)),
    max(abs(body2D.materials.T - fill(300 + dTdt*time, 2, 2))),
    max(abs(body3D.materials.T - fill(300 + dTdt*time, 2, 2, 2))),
    max({max(abs(bodyMass.Cs[:, 1] - fill(n_ppp*time, 2))),
      max(abs(bodyMass2D.Cs[:, :, 1] - fill(n_ppp*time, 2, 2))),
      max(abs(bodyMass3D.Cs[:, :, :, 1] - fill(n_ppp*time, 2, 2, 2)))}),
    unitVolume.C[1] - time});
equation
  connect(hot_1.port, wall_1.port_a1);
  connect(wall_1.port_b1, cold_1.port);
  connect(hot_N.port, wall_N.port_a1);
  connect(wall_N.port_b1, cold_N.port);
  connect(ohmEnds_1[1].port, ohm_1.port_a1);
  connect(ohm_1.port_b1, ohmEnds_1[2].port);
  connect(ohmEnds_N[1].port, ohm_N.port_a1);
  connect(ohm_N.port_b1, ohmEnds_N[2].port);
  connect(feed.port, unitVolume.portM);
  annotation (experiment(StopTime=10, Interval=0.1, Tolerance=1e-6, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Components with <code>nParallel</code> = N must behave as N identical components in parallel
(<code>TRANSFORM.UsersGuide.nParallel</code>). Each tracked value is zero when they do:</p>
<ul>
<li><code>x[1]</code>: the plane wall of Nellis and Klein (figure 1-8, 2e6 W/m3), two walls in parallel against one; largest node temperature difference.</li>
<li><code>x[2]</code>: a copper bar heated by a current, three bars carrying three times the current against one bar.</li>
<li><code>x[3]</code>, <code>x[4]</code>: closed 2-D and 3-D bodies, three in parallel, against the heating of a closed body, q_ppp*t/(d*cp).</li>
<li><code>x[5]</code>: closed 1-D, 2-D and 3-D bodies with mass generation, three in parallel, against n_ppp*t; the largest error of the three.</li>
<li><code>x[6]</code>: a lumped volume with trace substance, two in parallel fed with the flow of both, against the flow of one over its volume.</li>
</ul>
</html>"));
end nParallel_Generation;
