within TRANSFORMTest.Fluid.Machines;
model PumpSet_Circuit "Part of a test: one published pump set in its two forms, taken once around all four quadrants"
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  replaceable model NonDimCurve = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.NondimensionalCurves.Radial
    constrainedby TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.NondimensionalCurves.PartialNonDimCurve "Set in the Suter form";
  replaceable model HomoSet = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.HomologousSets.Radial
    constrainedby TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.HomologousSets.PartialHomoSet "The same set as homologous curves";
  parameter SI.Time t_side=2 "Time for one side of the square";
  parameter SI.AngularVelocity omega_nominal=120 "Rated speed";
  parameter SI.MassFlowRate m_flow_nominal=25 "Rated mass flow rate";
  parameter SI.PressureDifference dp_nominal=3e5 "Rated pressure rise";
  parameter SI.Pressure p_out=40e5 "Outlet pressure, above the largest pressure rise";
  parameter SI.Temperature T=300 "Water temperature";
  parameter SI.Density d_nominal=0.8*Medium.d_const "Rated density: the water is 1.25 times as dense";
  Real side=time/t_side "Position on the square through (alpha, v) = (1,-1), (1,1), (-1,1), (-1,-1), (1,-1)";
  Real alpha=if side < 1 then 1 elseif side < 2 then 3 - 2*side elseif side < 3 then -1 else 2*side - 7 "Relative speed";
  Real v=if side < 1 then 2*side - 1 elseif side < 2 then 1 elseif side < 3 then 5 - 2*side else -1 "Relative flow";
  TRANSFORM.Fluid.Machines.TurboPump suter(
    redeclare package Medium = Medium,
    redeclare model NonDimCurve = NonDimCurve,
    omega_nominal=omega_nominal,
    m_flow_nominal=m_flow_nominal,
    dp_nominal=dp_nominal,
    d_nominal=d_nominal,
    eta_nominal=0.75,
    p_a_start=p_out - dp_nominal,
    p_b_start=p_out,
    T_a_start=T,
    m_flow_start=-m_flow_nominal) annotation (Placement(transformation(extent={{-10,30},{10,50}})));
  TRANSFORM.Fluid.Machines.TurboPump_homologouscurves homologous(
    redeclare package Medium = Medium,
    redeclare model HomoSet = HomoSet,
    omega_nominal=omega_nominal,
    m_flow_nominal=m_flow_nominal,
    dp_nominal=dp_nominal,
    d_nominal=d_nominal,
    eta_nominal=0.75,
    p_a_start=p_out - dp_nominal,
    p_b_start=p_out,
    T_a_start=T,
    m_flow_start=-m_flow_nominal) annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  Modelica.Blocks.Sources.RealExpression omega(y=omega_nominal*alpha) "Imposed speed"
    annotation (Placement(transformation(extent={{-100,70},{-80,90}})));
  Modelica.Blocks.Sources.RealExpression m_flow(y=suter.V_flow_nominal*Medium.d_const*v) "Imposed mass flow rate"
    annotation (Placement(transformation(extent={{-100,-10},{-80,10}})));
  Modelica.Mechanics.Rotational.Sources.Speed speed_suter(exact=true)
    annotation (Placement(transformation(extent={{-40,70},{-20,90}})));
  Modelica.Mechanics.Rotational.Sources.Speed speed_homologous(exact=true)
    annotation (Placement(transformation(extent={{-40,-20},{-20,0}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_suter(
    redeclare package Medium = Medium,
    use_m_flow_in=true,
    T=T,
    nPorts=1) annotation (Placement(transformation(extent={{-60,30},{-40,50}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source_homologous(
    redeclare package Medium = Medium,
    use_m_flow_in=true,
    T=T,
    nPorts=1) annotation (Placement(transformation(extent={{-60,-50},{-40,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(
    redeclare package Medium = Medium,
    p=p_out,
    T=T,
    nPorts=2) annotation (Placement(transformation(extent={{80,-10},{60,10}})));
equation
  connect(omega.y, speed_suter.w_ref) annotation (Line(points={{-79,80},{-42,80}}, color={0,0,127}));
  connect(omega.y, speed_homologous.w_ref) annotation (Line(points={{-79,80},{-70,80},{-70,-10},{-42,-10}}, color={0,0,127}));
  connect(speed_suter.flange, suter.shaft) annotation (Line(points={{-20,80},{0,80},{0,46}}, color={0,0,0}));
  connect(speed_homologous.flange, homologous.shaft) annotation (Line(points={{-20,-10},{0,-10},{0,-34}}, color={0,0,0}));
  connect(m_flow.y, source_suter.m_flow_in) annotation (Line(points={{-79,0},{-74,0},{-74,48},{-60,48}}, color={0,0,127}));
  connect(m_flow.y, source_homologous.m_flow_in) annotation (Line(points={{-79,0},{-74,0},{-74,-32},{-60,-32}}, color={0,0,127}));
  connect(source_suter.ports[1], suter.port_a) annotation (Line(points={{-40,40},{-10,40}}, color={0,127,255}));
  connect(source_homologous.ports[1], homologous.port_a) annotation (Line(points={{-40,-40},{-10,-40}}, color={0,127,255}));
  connect(suter.port_b, outlet.ports[1]) annotation (Line(points={{10,40},{40,40},{40,0},{60,0}}, color={0,127,255}));
  connect(homologous.port_b, outlet.ports[2]) annotation (Line(points={{10,-40},{40,-40},{40,0},{60,0}}, color={0,127,255}));
  annotation (Documentation(info="<html>
<p>Speed and flow go around the square on which the larger of the two relative values is always 1. There the relative head of <code>homologous</code>
is the value of its head table itself: from 0 to 2 s the tables HAD and HAN over v = -1 to 1, to 4 s HVN and HVR over alpha = 1 to -1, to 6 s
HAR and HAT over v/alpha = -1 to 1, to 8 s HVT and HVD over alpha/v = 1 to -1. The rated point is at 2 s.</p>
</html>"));
end PumpSet_Circuit;
