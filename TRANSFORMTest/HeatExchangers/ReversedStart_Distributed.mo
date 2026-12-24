within TRANSFORMTest.HeatExchangers;
model ReversedStart_Distributed
  "The three distributed heat exchangers, started with flow from port_b to port_a on both sides"
  extends TRANSFORM.Icons.Example;
  package Medium = TRANSFORM.Media.Fluids.Sodium.LinearSodium_pT;
  model Geometry =
      TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.HeatExchanger.StraightPipeHX (
      nV=2,
      dimension_shell=0.03,
      dimension_tube=0.02,
      length_shell=2,
      length_tube=2);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT tube_a[3](
    redeclare each package Medium = Medium,
    each p=2e5,
    each T=600,
    each nPorts=1)
    annotation (Placement(transformation(extent={{-80,20},{-60,40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T tube_b[3](
    redeclare each package Medium = Medium,
    each m_flow=0.3,
    each T=600,
    each nPorts=1)
    annotation (Placement(transformation(extent={{80,20},{60,40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT shell_a[3](
    redeclare each package Medium = Medium,
    each p=3e5,
    each T=600,
    each nPorts=1)
    annotation (Placement(transformation(extent={{80,-40},{60,-20}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T shell_b[3](
    redeclare each package Medium = Medium,
    each m_flow=0.3,
    each T=600,
    each nPorts=1)
    annotation (Placement(transformation(extent={{-80,-40},{-60,-20}})));
  TRANSFORM.HeatExchangers.GenericDistributed_HX hx(
    redeclare package Medium_tube = Medium,
    redeclare package Medium_shell = Medium,
    redeclare package Material_tubeWall = TRANSFORM.Media.Solids.SS316,
    redeclare model Geometry = Geometry,
    p_a_start_tube=2e5,
    p_a_start_shell=3e5,
    T_a_start_tube=600,
    T_a_start_shell=600,
    m_flow_a_start_tube=-0.3,
    exposeState_a_tube=false,
    exposeState_a_shell=false,
    m_flow_a_start_shell=-0.3,
    energyDynamics=fill(Modelica.Fluid.Types.Dynamics.FixedInitial, 3))
    annotation (Placement(transformation(extent={{-10,40},{10,60}})));
  TRANSFORM.HeatExchangers.GenericDistributed_HX_withMass hx_withMass(
    redeclare package Medium_tube = Medium,
    redeclare package Medium_shell = Medium,
    redeclare package Material_wall = TRANSFORM.Media.Solids.SS316,
    redeclare model Geometry = Geometry,
    p_a_start_tube=2e5,
    p_a_start_shell=3e5,
    T_a_start_tube=600,
    T_a_start_shell=600,
    m_flow_a_start_tube=-0.3,
    exposeState_a_tube=false,
    exposeState_a_shell=false,
    m_flow_a_start_shell=-0.3,
    energyDynamics=fill(Modelica.Fluid.Types.Dynamics.FixedInitial, 3))
    annotation (Placement(transformation(extent={{-10,0},{10,20}})));
  TRANSFORM.HeatExchangers.GenericDistributed_HX_Rwall hx_Rwall(
    redeclare package Medium_tube = Medium,
    redeclare package Medium_shell = Medium,
    redeclare package Material_tubeWall = TRANSFORM.Media.Solids.SS316,
    redeclare model Geometry = Geometry,
    p_a_start_tube=2e5,
    p_a_start_shell=3e5,
    T_a_start_tube=600,
    T_a_start_shell=600,
    m_flow_a_start_tube=-0.3,
    exposeState_a_tube=false,
    exposeState_a_shell=false,
    m_flow_a_start_shell=-0.3,
    energyDynamics=fill(Modelica.Fluid.Types.Dynamics.FixedInitial, 3))
    annotation (Placement(transformation(extent={{-10,-40},{10,-20}})));
  SI.PressureDifference dps[6]={hx.tube.mediums[2].p - hx.tube.mediums[1].p,
      hx.shell.mediums[2].p - hx.shell.mediums[1].p,
      hx_withMass.tube.mediums[2].p - hx_withMass.tube.mediums[1].p,
      hx_withMass.shell.mediums[2].p - hx_withMass.shell.mediums[1].p,
      hx_Rwall.tube.mediums[2].p - hx_Rwall.tube.mediums[1].p,
      hx_Rwall.shell.mediums[2].p - hx_Rwall.shell.mediums[1].p}
    "Pressure at the port_b end above that at the port_a end: {tube, shell} of each heat exchanger";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x=dps)
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(tube_a[1].ports[1], hx.port_a_tube);
  connect(tube_b[1].ports[1], hx.port_b_tube);
  connect(shell_a[1].ports[1], hx.port_a_shell);
  connect(shell_b[1].ports[1], hx.port_b_shell);
  connect(tube_a[2].ports[1], hx_withMass.port_a_tube);
  connect(tube_b[2].ports[1], hx_withMass.port_b_tube);
  connect(shell_a[2].ports[1], hx_withMass.port_a_shell);
  connect(shell_b[2].ports[1], hx_withMass.port_b_shell);
  connect(tube_a[3].ports[1], hx_Rwall.port_a_tube);
  connect(tube_b[3].ports[1], hx_Rwall.port_b_tube);
  connect(shell_a[3].ports[1], hx_Rwall.port_a_shell);
  connect(shell_b[3].ports[1], hx_Rwall.port_b_shell);
  annotation (experiment(StopTime=10, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the default start pressures of <code>GenericDistributed_HX</code>, <code>GenericDistributed_HX_withMass</code> and
<code>GenericDistributed_HX_Rwall</code> with negative start flows: they rise toward the ports b, where the fluid enters. Sodium at one
temperature, 0.3 kg/s on each side.</p>
<p>x[1] to x[6]: pressure in the last volume above that in the first one, tube and shell side of the three heat exchangers.</p>
<p>Status: validated at the start (reference: 1 kPa more at the ports b than at the ports a); the rest of the run is
regression-locked only.</p>
</html>"));
end ReversedStart_Distributed;
