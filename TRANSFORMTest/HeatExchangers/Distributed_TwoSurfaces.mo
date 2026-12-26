within TRANSFORMTest.HeatExchangers;
model Distributed_TwoSurfaces
  "Distributed heat exchangers with one node in the tube wall, a second surface on each side and two trace substances"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater (extraPropertiesNames={"a","b"}, C_nominal={1,1});
  model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.HeatExchanger.StraightPipeHX (
      nV=2,
      dimension_tube=0.02,
      length_tube=2,
      th_wall=0.001,
      nTubes=3,
      dimension_shell=0.05,
      length_shell=2,
      nSurfaces_shell=2,
      nSurfaces_tube=2,
      surfaceArea_shell={3*Modelica.Constants.pi*0.022*2,0.5},
      surfaceArea_tube={Modelica.Constants.pi*0.02*2,0.1});
  model Alphas_tube = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas (alpha0=3000);
  model Alphas_shell = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Alphas (alpha0=2000);
  parameter Modelica.Fluid.Types.Dynamics dynamics[3]=fill(Modelica.Fluid.Types.Dynamics.FixedInitial, 3);
  TRANSFORM.HeatExchangers.GenericDistributed_HX hx(
    redeclare package Medium_tube = Medium,
    redeclare package Medium_shell = Medium,
    redeclare package Material_tubeWall = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_7990_cp_500,
    redeclare model Geometry = Geometry,
    redeclare model HeatTransfer_tube = Alphas_tube,
    redeclare model HeatTransfer_shell = Alphas_shell,
    adiabaticDims={false,true},
    energyDynamics=dynamics,
    p_a_start_tube=2e5,
    p_a_start_shell=2e5,
    T_a_start_tube=300,
    T_a_start_shell=300,
    m_flow_a_start_tube=0.2,
    m_flow_a_start_shell=0.3) "Heat only" annotation (Placement(transformation(extent={{-20,20},{20,60}})));
  TRANSFORM.HeatExchangers.GenericDistributed_HX_withMass hxM(
    redeclare package Medium_tube = Medium,
    redeclare package Medium_shell = Medium,
    redeclare package Material_wall = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_7990_cp_500,
    redeclare model Geometry = Geometry,
    redeclare model HeatTransfer_tube = Alphas_tube,
    redeclare model HeatTransfer_shell = Alphas_shell,
    adiabaticDims={false,true},
    adiabaticDimsMT={false,true},
    energyDynamics=dynamics,
    traceDynamics=dynamics,
    p_a_start_tube=2e5,
    p_a_start_shell=2e5,
    T_a_start_tube=300,
    T_a_start_shell=300,
    m_flow_a_start_tube=0.2,
    m_flow_a_start_shell=0.3,
    nC=2,
    use_TraceMassTransfer_shell=true,
    use_TraceMassTransfer_tube=true,
    redeclare model DiffusionCoeff_wall =
        TRANSFORM.Media.ClosureModels.MassDiffusionCoefficient.Models.GenericCoefficient (D_ab0=1e-6),
    redeclare model TraceMassTransfer_tube =
        TRANSFORM.Fluid.ClosureRelations.MassTransfer.Models.DistributedPipe_TraceMass_1D_MultiTransferSurface.AlphasM (alphaM0={1e-3,3e-3}),
    redeclare model TraceMassTransfer_shell =
        TRANSFORM.Fluid.ClosureRelations.MassTransfer.Models.DistributedPipe_TraceMass_1D_MultiTransferSurface.AlphasM (alphaM0={2e-3,5e-4}))
    "Heat and trace substances" annotation (Placement(transformation(extent={{-20,-60},{20,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T tube_in[2](
    redeclare package Medium = Medium,
    each m_flow=0.2,
    each T=350,
    each C={0.02,0.05},
    each nPorts=1) annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT tube_out[2](
    redeclare package Medium = Medium,
    each p=2e5,
    each T=350,
    each nPorts=1) annotation (Placement(transformation(extent={{80,-10},{60,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T shell_in[2](
    redeclare package Medium = Medium,
    each m_flow=0.3,
    each T=300,
    each C={0,0},
    each nPorts=1) annotation (Placement(transformation(extent={{80,30},{60,50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT shell_out[2](
    redeclare package Medium = Medium,
    each p=2e5,
    each T=300,
    each nPorts=1) annotation (Placement(transformation(extent={{-80,30},{-60,50}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow heat_shell[2](Q_flow={400,900})
    "Heat into the second surface of the shell side" annotation (Placement(transformation(extent={{-60,-90},{-40,-70}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Mass.MassFlow trace_shell[2](each nC=2, n_flow={{1e-3,4e-3},{2e-3,7e-3}})
    "Trace substances into the second surface of the shell side" annotation (Placement(transformation(extent={{-30,-90},{-10,-70}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Mass.MassFlow trace_tube[2](each nC=2, n_flow={{5e-5,2e-4},{1e-4,3e-4}})
    "Trace substances into the second surface of the tubes" annotation (Placement(transformation(extent={{0,-90},{20,-70}})));
  SI.HeatFlowRate Q_flow=-sum(hx.tube.heatPorts[:, 1].Q_flow) "Heat from the tubes to the shell side";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={Q_flow,hxM.shell.mediums[2].T,hxM.shell.Cs[2, 1],hxM.shell.Cs[2, 2],hxM.tube.Cs[2, 1],hxM.tube.Cs[2, 2]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(tube_in[1].ports[1], hx.port_a_tube);
  connect(tube_in[2].ports[1], hxM.port_a_tube);
  connect(hx.port_b_tube, tube_out[1].ports[1]);
  connect(hxM.port_b_tube, tube_out[2].ports[1]);
  connect(shell_in[1].ports[1], hx.port_a_shell);
  connect(shell_in[2].ports[1], hxM.port_a_shell);
  connect(hx.port_b_shell, shell_out[1].ports[1]);
  connect(hxM.port_b_shell, shell_out[2].ports[1]);
  connect(heat_shell.port, hxM.heatPorts_addShell[:, 1]);
  connect(trace_shell.port, hxM.massPorts_addShell1[:, 1]);
  connect(trace_tube.port, hxM.massPorts_addTube1[:, 1]);
  annotation (experiment(StopTime=200, Interval=1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>GenericDistributed_HX</code> and <code>GenericDistributed_HX_withMass</code> with heat transfer coefficients on both sides
of a tube wall that has one radial node, the default of the geometry, and no conduction along the tube. Counter flow, two volumes, three tubes; water at
350 K enters the tubes and at 300 K the shell side, everything starts at 300 K without trace substances.</p>
<p>In the second exchanger two trace substances with different coefficients pass through the wall too, and heat and both substances enter through the
second surface of the shell side, the substances also through that of the tubes, with different rates in every volume.</p>
<p>x[1]: heat flow of the first exchanger. x[2]: shell outlet temperature of the second. x[3], x[4]: the two substances at its shell outlet.
x[5], x[6]: the same at its tube outlet.</p>
<p>Status: validated at 200 s (reference: balances of the four volumes with the exact resistance of a round wall, solved outside Modelica).</p>
</html>"));
end Distributed_TwoSurfaces;
