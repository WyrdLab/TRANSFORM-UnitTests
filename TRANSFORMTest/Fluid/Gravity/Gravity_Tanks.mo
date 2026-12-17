within TRANSFORMTest.Fluid.Gravity;
model Gravity_Tanks
  "Pressure at the bottom of closed tanks under the gravity of systemTF"
  extends TRANSFORM.Icons.Example;
  // Tanks at rest, or nearly so (0.1 kg/s through the thermocline): the pressure at the bottom is that at the surface plus rho*g*level. The fifth
  // value is the pressure from which the lower zone of the thermocline starts; it uses the gravity at
  // the start, g_n_start.
  package Medium = TRANSFORM.Media.Fluids.DOWTHERM.LinearDOWTHERM_A_95C;
  parameter SI.Acceleration g_start=1.62 "Gravity at the start, that of the moon";
  parameter SI.Time t_end=10 "End of the run";
  SI.Acceleration g=g_start*(1 + time/t_end) "Gravity during the run, doubled at the end";
  inner TRANSFORM.Fluid.SystemTF systemTF(g_n_start=g_start, g_n=g)
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  import Modelica.Fluid.Types.Dynamics;
  package Water = Modelica.Media.Water.StandardWater;
  parameter SI.Temperature T=368.15;
  parameter SI.Pressure p=1e5 "Pressure at the liquid surface";
  TRANSFORM.Fluid.Volumes.ExpansionTank tank(
    redeclare package Medium = Medium,
    massDynamics=Dynamics.FixedInitial,
    A=1,
    p_start=p,
    level_start=3,
    T_start=T) annotation (Placement(transformation(extent={{-70,30},{-50,50}})));
  TRANSFORM.Fluid.Volumes.ExpansionTank_1Port tank_1Port(
    redeclare package Medium = Medium,
    massDynamics=Dynamics.FixedInitial,
    A=1,
    p_start=p,
    level_start=3,
    T_start=T,
    dheight=2) annotation (Placement(transformation(extent={{-10,30},{10,50}})));
  TRANSFORM.Fluid.Volumes.DumpTank dumpTank(
    redeclare package Medium = Medium,
    massDynamics=Dynamics.FixedInitial,
    energyDynamics=Dynamics.FixedInitial,
    A=1,
    p_start=p,
    level_start=3,
    T_start=T) annotation (Placement(transformation(extent={{50,30},{70,50}})));
  TRANSFORM.Fluid.Volumes.Thermocline thermocline(
    redeclare package Medium = Medium,
    A=1,
    length=6,
    p_start=p,
    m_flow_upper=0.1,
    T_start_upper=T + 50,
    T_start_lower=T) annotation (Placement(transformation(extent={{-70,-50},{-50,-30}})));
  TRANSFORM.Fluid.Volumes.Pressurizer pressurizer(
    redeclare package Medium = Water,
    redeclare model DrumType = TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.DrumTypes.Traditional (r_1=1, r_2=1, h_2=1, r_3=1),
    redeclare model BulkEvaporation = TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.Evaporation.ConstantTimeDelay (tau=15),
    redeclare model BulkCondensation = TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.Condensation.ConstantTimeDelay (tau=15),
    redeclare model MassTransfer_VL = TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.PhaseInterface.ConstantMassTransportCoefficient (alphaD0=0),
    redeclare model HeatTransfer_VL = TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.PhaseInterface.ConstantHeatTransferCoefficient (alpha0=0),
    redeclare model HeatTransfer_WL = TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.HeatTransfer.ConstantHeatTransferCoefficient (alpha0=100),
    redeclare model HeatTransfer_WV = TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.HeatTransfer.ConstantHeatTransferCoefficient (alpha0=100),
    energyDynamics=Dynamics.FixedInitial,
    massDynamics=Dynamics.FixedInitial,
    p_start=70e5,
    Vfrac_liquid_start=0.6) annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT reservoir(redeclare package Medium = Medium, p=p, T=T, nPorts=2)
    annotation (Placement(transformation(extent={{-100,-50},{-80,-30}})));
  inner TRANSFORM.Fluid.System system annotation (Placement(transformation(extent={{-70,80},{-50,100}})));
  SI.Density rho=Medium.density(tank.state_liquid) "Density of the liquid at T";
  SI.Density rho_upper=Medium.density(thermocline.volume_upper.state_liquid);
  SI.Density rho_lower=Medium.density(thermocline.volume_lower.state_liquid);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={(tank.port_a.p - p)/(rho*g*3) - 1,
      (tank_1Port.port.p - p)/(rho*g*(3 + 2)) - 1,
      (dumpTank.port_b.p - p)/(rho*g*3) - 1,
      (thermocline.volume_lower.port.p - p)/(g*(rho_upper*thermocline.volume_upper.level + rho_lower*
        thermocline.volume_lower.level)) - 1,
      (thermocline.volume_lower.p_start - p)/(Medium.density_pT(p, T + 50)*g_start*3) - 1,
      (pressurizer.surgePort.p - pressurizer.p)/(pressurizer.rho_liquid*g*pressurizer.level) - 1,
      (dumpTank.p - p)/(rho*g*1.5) - 1})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(reservoir.ports[1], thermocline.port_upper) annotation (Line(points={{-80,-40},{-76,-40},{-76,-20},{-60,-20},{-60,-30}}, color={0,127,255}));
  connect(reservoir.ports[2], thermocline.port_lower) annotation (Line(points={{-80,-40},{-76,-40},{-76,-60},{-60,-60},{-60,-50}}, color={0,127,255}));
  annotation (experiment(StopTime=10, Interval=0.1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: the expansion, dump and thermocline tanks and the pressurizer take gravity from <code>TRANSFORM.Fluid.SystemTF</code>, also when it changes in time, and their start pressures take <code>g_n_start</code>.</p>
</html>"));
end Gravity_Tanks;
