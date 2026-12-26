within TRANSFORMTest.Fluid.Gravity;
model Gravity_FittingsAndVolumes
  "Fittings and volumes under the gravity of systemTF"
  extends TRANSFORM.Icons.Example;
  // Liquid columns of height h: the pressure difference is rho*g*h. Gas between two reservoirs at the
  // same pressure: the density difference drives it, and friction balances g*h*d_rho. In the PipeLoss the cold gas
  // sinks, with its own static head. Every value is the
  // error of one component, over what a hand calculation gives.
  package Medium = TRANSFORM.Media.Fluids.DOWTHERM.LinearDOWTHERM_A_95C;
  parameter SI.Acceleration g_start=1.62 "Gravity at the start, that of the moon";
  parameter SI.Time t_end=10 "End of the run";
  SI.Acceleration g=g_start*(1 + time/t_end) "Gravity during the run, doubled at the end";
  inner TRANSFORM.Fluid.SystemTF systemTF(g_n_start=g_start, g_n=g)
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  package Gas = Modelica.Media.IdealGases.SingleGases.He;
  parameter SI.Length h=2 "Height of every component";
  parameter SI.Temperature T=368.15;
  parameter SI.Temperature T_hot=873.15 "Gas at the lower ports";
  parameter SI.Temperature T_cold=773.15 "Gas at the upper ports";
  parameter SI.Pressure p=1e5;
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(
    redeclare package Medium = Medium,
    m_flow=0.1,
    T=T,
    nPorts=1) annotation (Placement(transformation(extent={{-90,30},{-70,50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(
    redeclare package Medium = Medium,
    p=p,
    T=T,
    nPorts=1) annotation (Placement(transformation(extent={{-10,30},{10,50}})));
  TRANSFORM.Fluid.FittingsAndResistances.ElevationChange elevation(redeclare package Medium = Medium, dheight=h) annotation (Placement(transformation(extent={{-50,50},{-30,70}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volume(
    redeclare package Medium = Medium,
    p_start=p,
    T_start=T,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=1, dheight=h)) annotation (Placement(transformation(extent={{30,50},{50,70}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume_1Port volume_1Port(
    redeclare package Medium = Medium,
    p_start=p,
    T_start=T,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=1, dheight=h)) annotation (Placement(transformation(extent={{30,10},{50,30}})));
  TRANSFORM.Fluid.Volumes.MixingVolume mixingVolume(
    redeclare package Medium = Medium,
    p_start=p,
    T_start=T,
    nPorts_a=1,
    nPorts_b=1,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=1, dheight=h)) annotation (Placement(transformation(extent={{70,10},{90,30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T noFlow[2](
    redeclare each package Medium = Medium,
    each m_flow=0,
    each T=T,
    each nPorts=1) annotation (Placement(transformation(extent={{70,50},{90,70}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT hot(redeclare package Medium = Gas, p=p, T=T_hot, nPorts=3) annotation (Placement(transformation(extent={{-90,-50},{-70,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT cold(redeclare package Medium = Gas, p=p, T=T_cold, nPorts=3) annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  TRANSFORM.Fluid.FittingsAndResistances.Buoyancy_specifyFriction buoyancy_f(
    redeclare package Medium = Gas,
    f=0.04,
    dimension=0.5,
    length=h,
    angle=Modelica.Constants.pi/2) annotation (Placement(transformation(extent={{-50,-30},{-30,-10}})));
  TRANSFORM.Fluid.FittingsAndResistances.Buoyancy_withFriction buoyancy(
    redeclare package Medium = Gas,
    m_flow_start=0.001,
    dimension=0.5,
    length=h,
    angle=Modelica.Constants.pi/2) annotation (Placement(transformation(extent={{-50,-60},{-30,-40}})));
  TRANSFORM.Fluid.FittingsAndResistances.PipeLoss pipeLoss(
    redeclare package Medium = Gas,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.PipeLossResistance.Circle (
        dimension_avg=0.5, dlength=h, angle=Modelica.Constants.pi/2)) annotation (Placement(transformation(extent={{-50,-90},{-30,-70}})));
  final parameter SI.Density rho=Medium.density(Medium.setState_pTX(p, T)) "Density of the liquid";
  final parameter SI.Density d_cold=Gas.density(Gas.setState_pTX(p, T_cold)) "Density of the cold gas, which sinks through the pipe";
  final parameter SI.Density d_rho=Gas.density(Gas.setState_pTX(p, T_cold)) - Gas.density(Gas.setState_pTX(p, T_hot))
    "Density difference of the gas";
  Real e_volumes[3]={(volume.port_a.p - volume.port_b.p)/(rho*g*h) - 1,
      (volume_1Port.port.p - volume_1Port.medium.p)/(rho*g*h/2) - 1,
      (mixingVolume.port_a[1].p - mixingVolume.port_b[1].p)/(rho*g*h) - 1};
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={(elevation.port_a.p - elevation.port_b.p)/(rho*g*h) - 1,
      sqrt(e_volumes*e_volumes),
      buoyancy_f.m_flow/(Modelica.Constants.pi/4*0.5^2*sqrt(2*Gas.density(buoyancy_f.state)*g*h*d_rho/(0.04*h/0.5))) - 1,
      buoyancy.fRe2/buoyancy.Re^2*(h/0.5)*0.5*Gas.density(buoyancy.state)*buoyancy.v^2/(g*h*d_rho) - 1,
      pipeLoss.dp_g/(g*h*d_cold) - 1})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source.ports[1], elevation.port_a) annotation (Line(points={{-70,40},{-60,40},{-60,60},{-47,60}}, color={0,127,255}));
  connect(elevation.port_b, sink.ports[1]) annotation (Line(points={{-33,60},{16,60},{16,40},{10,40}}, color={0,127,255}));
  connect(noFlow[1].ports[1], mixingVolume.port_a[1]) annotation (Line(points={{90,60},{94,60},{94,36},{68,36},{68,20},{74,20}}, color={0,127,255}));
  connect(noFlow[2].ports[1], mixingVolume.port_b[1]) annotation (Line(points={{90,60},{96,60},{96,20},{86,20}}, color={0,127,255}));
  connect(hot.ports[1], buoyancy_f.port_a) annotation (Line(points={{-70,-40},{-60,-40},{-60,-20},{-50,-20}}, color={0,127,255}));
  connect(hot.ports[2], buoyancy.port_a) annotation (Line(points={{-70,-40},{-60,-40},{-60,-50},{-50,-50}}, color={0,127,255}));
  connect(hot.ports[3], pipeLoss.port_a) annotation (Line(points={{-70,-40},{-60,-40},{-60,-80},{-50,-80}}, color={0,127,255}));
  connect(cold.ports[1], buoyancy_f.port_b) annotation (Line(points={{10,-40},{16,-40},{16,-20},{-30,-20}}, color={0,127,255}));
  connect(cold.ports[2], buoyancy.port_b) annotation (Line(points={{10,-40},{16,-40},{16,-56},{-30,-56},{-30,-50}}, color={0,127,255}));
  connect(cold.ports[3], pipeLoss.port_b) annotation (Line(points={{10,-40},{16,-40},{16,-80},{-30,-80}}, color={0,127,255}));
  annotation (experiment(StopTime=10, Interval=0.1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: the fittings and volumes whose pressures depend on a height take gravity from <code>TRANSFORM.Fluid.SystemTF</code>, also when it changes in time.</p>
</html>"));
end Gravity_FittingsAndVolumes;
