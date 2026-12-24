within TRANSFORMTest.Fluid.TraceSubstances;
model Trace_FreeStart "Start values of trace substances and fission products with free initial conditions"
  extends TRANSFORM.Icons.Example;
  // Each balance is written for an amount divided by a nominal value. A tool may choose this amount or the
  // concentration as state; the given start value must hold with both.
  import Modelica.Fluid.Types.Dynamics;
  import TRANSFORM.HeatAndMassTransfer.DiscritizedModels;
  import TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  package Medium = Modelica.Media.Air.DryAirNasa (extraPropertiesNames={"Trace"}, C_nominal={1e-3});
  package Material = TRANSFORM.Media.Solids.CustomSolids.Lambda_1_d_7990_cp_500;
  parameter SI.Power Q=4e8 "Fission power before the start";
  parameter SI.Volume V=2 "Fuel volume";
  parameter SI.Concentration C_start=5 "Start concentration of the solids";
  parameter Real n_ppp=1e-4 "Source in the solids [mol/(m3.s)]";
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Nuclear.ReactorKinetics.Reactivity.FissionProducts products(
    redeclare record Data = TRANSFORM.Nuclear.ReactorKinetics.Data.FissionProducts.fissionProducts_TeIXe_U235,
    Q_fission=0,
    Q_fission_start=Q,
    V=V,
    V_start=V,
    SigmaF_start=15) "Shut down at the start" annotation (Placement(transformation(extent={{-80,40},{-60,60}})));
  TRANSFORM.Nuclear.ReactorKinetics.PointKinetics_L1_powerBased kinetics(
    redeclare record Data_FP = TRANSFORM.Nuclear.ReactorKinetics.Data.FissionProducts.fissionProducts_TeIXe_U235,
    Q_nominal=Q,
    specifyPower=true,
    V=V,
    SigmaF_start=15) "Constant power" annotation (Placement(transformation(extent={{-40,40},{-20,60}})));
  DiscritizedModels.HMTransfer_1D wall_1D(
    use_nCs_scaled=true,
    redeclare package Material = Material,
    redeclare model Geometry = Models.Plane_1D (nX=2, length_x=0.1, length_y=0.1, length_z=0.1),
    redeclare model InternalMassModel = DiscritizedModels.BaseClasses.Dimensions_1.VolumetricMassGeneration (n_ppp={n_ppp}),
    C_a1_start={C_start}) annotation (Placement(transformation(extent={{0,40},{20,60}})));
  DiscritizedModels.HMTransfer_2D wall_2D(
    use_nCs_scaled=true,
    redeclare package Material = Material,
    redeclare model Geometry = Models.Plane_2D (nX=2, nY=2, length_x=0.1, length_y=0.1, length_z=0.1),
    redeclare model InternalMassModel = DiscritizedModels.BaseClasses.Dimensions_2.VolumetricMassGeneration (n_ppp={n_ppp}),
    Cs_start=fill(C_start, 2, 2, 1)) annotation (Placement(transformation(extent={{40,40},{60,60}})));
  DiscritizedModels.HMTransfer_3D wall_3D(
    use_nCs_scaled=true,
    redeclare package Material = Material,
    redeclare model Geometry = Models.Plane_3D (nX=2, nY=2, nZ=2, length_x=0.1, length_y=0.1, length_z=0.1),
    redeclare model InternalMassModel = DiscritizedModels.BaseClasses.Dimensions_3.VolumetricMassGeneration (n_ppp={n_ppp}),
    Cs_start=fill(C_start, 2, 2, 2, 1)) annotation (Placement(transformation(extent={{80,40},{100,60}})));
  TRANSFORM.HeatAndMassTransfer.Volumes.UnitVolume_wTraceMass volume(
    V=2,
    d=1000,
    cp=500,
    C_start={C_start},
    nC_gen={2*n_ppp}) annotation (Placement(transformation(extent={{0,0},{20,20}})));
  TRANSFORM.HeatAndMassTransfer.Volumes.UnitVolume_wTraceMass_withMedia volume_withMedia(
    V=2,
    redeclare package Material = Material,
    C_start={C_start},
    nC_gen={2*n_ppp}) annotation (Placement(transformation(extent={{40,0},{60,20}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(
    redeclare package Medium = Medium,
    m_flow=0.002,
    T=320,
    C={1},
    nPorts=1) annotation (Placement(transformation(extent={{-80,-50},{-60,-30}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe(
    redeclare package Medium = Medium,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        nV=3, dimension=1, length=50),
    energyDynamics=Dynamics.SteadyState,
    massDynamics=Dynamics.SteadyState,
    traceDynamics=Dynamics.DynamicFreeInitial,
    p_a_start=1e5,
    T_a_start=320,
    m_flow_a_start=0.002,
    Cs_start=fill(0.25, 3, 1)) "Steady mass balance" annotation (Placement(transformation(extent={{-40,-50},{-20,-30}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance(redeclare package Medium = Medium, R=1)
    annotation (Placement(transformation(extent={{0,-50},{20,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(
    redeclare package Medium = Medium,
    p=1e5,
    T=320,
    nPorts=1) annotation (Placement(transformation(extent={{60,-50},{40,-30}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={products.mCs[3],kinetics.fissionProducts.mCs[3],wall_1D.Cs[2, 1],wall_2D.Cs[2, 1, 1],
        wall_3D.Cs[2, 1, 2, 1],volume.C[1],volume_withMedia.C[1],pipe.Cs[3, 1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source.ports[1], pipe.port_a) annotation (Line(points={{-60,-40},{-40,-40}}, color={0,127,255}));
  connect(pipe.port_b, resistance.port_a) annotation (Line(points={{-20,-40},{3,-40}}, color={0,127,255}));
  connect(resistance.port_b, outlet.ports[1]) annotation (Line(points={{17,-40},{40,-40}}, color={0,127,255}));
  annotation (experiment(StopTime=36000, Interval=360, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the start values with <code>traceDynamics = DynamicFreeInitial</code> of <code>Reactivity.FissionProducts</code>, alone and in
<code>PointKinetics_L1_powerBased</code>, <code>HMTransfer_1D</code>, <code>HMTransfer_2D</code> and <code>HMTransfer_3D</code> with <code>use_nCs_scaled = true</code>,
<code>UnitVolume_wTraceMass</code>, <code>UnitVolume_wTraceMass_withMedia</code> and a pipe with a steady mass balance.</p>
<p>x[1]: xenon-135 after a shutdown from equilibrium at 400 MW. x[2]: xenon-135 at a constant 400 MW. x[3] to x[7]: concentration of closed walls and volumes with a
constant source. x[8]: concentration in the last of three pipe volumes of air, from 0.25 at the start, with 1 entering.</p>
<p>Status: validated (reference: exact solutions of the balances, calculated by hand).</p>
</html>"));
end Trace_FreeStart;
