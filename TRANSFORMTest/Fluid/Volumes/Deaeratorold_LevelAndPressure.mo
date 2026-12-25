within TRANSFORMTest.Fluid.Volumes;
model Deaeratorold_LevelAndPressure "Lying and standing vessel of the class Deaeratorold: pressure, level and static head at the drain"
  extends TRANSFORM.Icons.Example;
  package Water = Modelica.Media.Water.WaterIF97_ph;
  parameter SI.Time t_end=1000 "Length of the run";
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.Deaeratorold lying(
    redeclare package Medium = Water,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    p_start=6e5,
    level_start=-0.2,
    rint=0.8,
    L=5) "Lying vessel that fills" annotation (Placement(transformation(extent={{-50,-10},{-30,10}})));
  TRANSFORM.Fluid.Volumes.Deaeratorold standing(
    redeclare package Medium = Water,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    p_start=9e5,
    level_start=0.3,
    DrumOrientation=1,
    rint=0.6,
    L=2.4) "Standing vessel that loses water and steam" annotation (Placement(transformation(extent={{50,-10},{70,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h feed[2](
    redeclare package Medium = Water,
    each use_m_flow_in=true,
    h={5e5,7e5},
    each nPorts=1) annotation (Placement(transformation(extent={{-90,40},{-70,60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h steam[2](
    redeclare package Medium = Water,
    m_flow={0.7,-0.2},
    h={2.8e6,2.7e6},
    each nPorts=1) annotation (Placement(transformation(extent={{20,40},{0,60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h drain[2](
    redeclare package Medium = Water,
    m_flow={-1.5,-1},
    each h=6e5,
    each nPorts=1) annotation (Placement(transformation(extent={{-90,-60},{-70,-40}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow heat[2](each use_port=true) annotation (Placement(transformation(extent={{20,-60},{0,-40}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={lying.medium.p/1e5,lying.level,(lying.drain.p - lying.medium.p)/1e3,standing.medium.p/1e5,standing.level,
        (standing.drain.p - standing.medium.p)/1e3})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  feed.m_flow_in = {3 - 1.2*time/t_end,0.4 + 0.3*time/t_end};
  heat.Q_flow_ext = {2e5 - 5e5*time/t_end,4e5*time/t_end};
  connect(feed[1].ports[1], lying.feed);
  connect(feed[2].ports[1], standing.feed);
  connect(steam[1].ports[1], lying.steam);
  connect(steam[2].ports[1], standing.steam);
  connect(drain[1].ports[1], lying.drain);
  connect(drain[2].ports[1], standing.drain);
  connect(heat[1].port, lying.heatPort);
  connect(heat[2].port, standing.heatPort);
  annotation (experiment(StopTime=1000, Interval=5, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>TRANSFORM.Fluid.Volumes.Deaeratorold</code>. Feed water, steam, drain and heat flow of two vessels are given; the flow of feed water and the heat flow change in time.
The lying vessel takes in water and steam, and its heat flow changes from heating to cooling. The standing one gives off steam and drains more than it is fed.</p>
<p>x[1], x[2]: pressure in bar and level above the centerline of the lying vessel. x[3]: static head at its drain, at the bottom, in kPa. x[4] to x[6]: the same for the standing vessel.</p>
<p>Status: validated (reference: balances of mass and energy with IAPWS-IF97, solved outside Modelica).</p>
</html>"));
end Deaeratorold_LevelAndPressure;
