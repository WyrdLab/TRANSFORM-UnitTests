within TRANSFORMTest.Fluid.Volumes;
model Volume_EnthalpyStart "Volumes and a pipe that start from an enthalpy, with media whose states are pressure and temperature"
  extends TRANSFORM.Icons.Example;
  package Air = Modelica.Media.Air.SimpleAir;
  package Salt = TRANSFORM.Media.Fluids.FLiNaK.LinearFLiNaK_pT;
  package Water = Modelica.Media.Water.StandardWater;
  model TwoRegions "Closed vessel with a level"
    extends TRANSFORM.Fluid.Volumes.BaseClasses.PartialTwoVolume_wlevel(
      level=V_liquid/A,
      V_vapor=3 - V_liquid);
    constant Modelica.Units.SI.Area A=1 "Cross section of the vessel";
  equation
    medium_vapor.p = medium_liquid.p;
    mb_liquid = 0;
    mb_vapor = 0;
    Ub_liquid = -medium_liquid.p*der(V_liquid);
    Ub_vapor = -medium_vapor.p*der(V_vapor);
    mXib_liquid = zeros(Medium.nXi);
    mXib_vapor = zeros(Medium.nXi);
    mCb_liquid = zeros(Medium.nC);
    mCb_vapor = zeros(Medium.nC);
  end TwoRegions;
  inner TRANSFORM.Fluid.SystemTF systemTF(g_n=0) annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TwoRegions twoRegions(
    redeclare package Medium = Salt,
    use_T_start=false,
    p_liquid_start=1e5,
    p_vapor_start=1e5,
    h_liquid_start=1.2e6,
    h_vapor_start=1.4e6,
    level_start=1,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "Base class of the boiler drum, with a medium whose states are pressure and temperature" annotation (Placement(transformation(extent={{-10,60},{10,80}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume gas(
    redeclare package Medium = Air,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=2),
    use_T_start=false,
    p_start=3e5,
    h_start=5e4,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation (Placement(transformation(extent={{-70,20},{-50,40}})));
  TRANSFORM.Fluid.Volumes.MixingVolume gas_T(
    redeclare package Medium = Air,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=2),
    use_T_start=true,
    T_start=320,
    p_start=3e5,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "Starts from a temperature" annotation (Placement(transformation(extent={{-10,20},{10,40}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume water(
    redeclare package Medium = Water,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=2),
    use_T_start=false,
    p_start=3e5,
    h_start=3e5,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) "Medium whose states are pressure and enthalpy" annotation (Placement(transformation(extent={{50,20},{70,40}})));
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe(
    redeclare package Medium = Salt,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        dimension=0.05,
        length=3,
        nV=2),
    use_Ts_start=false,
    p_a_start=1e5,
    p_b_start=1e5,
    h_a_start=1.1e6,
    h_b_start=1.3e6,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial) annotation (Placement(transformation(extent={{-10,-40},{10,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h closed(
    redeclare package Medium = Salt,
    m_flow=0,
    h=1.1e6,
    nPorts=1) annotation (Placement(transformation(extent={{-70,-40},{-50,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph open(
    redeclare package Medium = Salt,
    p=1e5,
    h=1.3e6,
    nPorts=1) annotation (Placement(transformation(extent={{70,-40},{50,-20}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={gas.medium.T,gas_T.medium.T,water.medium.T,pipe.mediums[1].T,pipe.mediums[2].T,twoRegions.medium_liquid.T,twoRegions.medium_vapor.T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(closed.ports[1], pipe.port_a) annotation (Line(points={{-50,-30},{-10,-30}}, color={0,127,255}));
  connect(pipe.port_b, open.ports[1]) annotation (Line(points={{10,-30},{50,-30}}, color={0,127,255}));
  annotation (experiment(StopTime=10, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>use_T_start = false</code> in the volumes and <code>use_Ts_start = false</code> in the pipes, with
<code>energyDynamics = FixedInitial</code>. Nothing flows and no heat is exchanged, so the start temperatures stay.</p>
<p>x[1]: air that starts from an enthalpy. x[2]: air that starts from a temperature. x[3]: water, whose states are pressure and enthalpy. x[4], x[5]: the two
halves of a pipe with a molten salt whose start enthalpy changes along the pipe. x[6], x[7]: the lower and the upper region of a vessel with a level, each
with its own start enthalpy.</p>
<p>Status: validated (reference: temperature of the given enthalpy, by hand from the constant heat capacities, and for water from another code).</p>
</html>"));
end Volume_EnthalpyStart;
