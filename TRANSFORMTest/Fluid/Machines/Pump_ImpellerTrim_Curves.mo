within TRANSFORMTest.Fluid.Machines;
model Pump_ImpellerTrim_Curves "Trimming laws with a quadratic head curve, an efficiency curve and a check valve"
  extends TRANSFORM.Icons.Example;
  package CR = TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models;
  package MC = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics;
  package Medium = Modelica.Media.Water.StandardWater;
  parameter SI.Temperature T=303.15 "Water temperature";
  parameter Real r_D=0.9 "Trimmed impeller diameter over nominal";
  parameter SI.MassFlowRate m_flow=6 "Flow of the pumps with the nominal impeller";
  parameter SI.Pressure p_out=8e5 "Outlet pressure of all pumps";
  TRANSFORM.Fluid.Machines.Pump headQuadraticN(
    redeclare package Medium = Medium,
    redeclare model FlowChar = CR.Head.Quadratic,
    p_a_start=5e5,
    p_b_start=p_out,
    T_start=T,
    m_flow_nominal=10,
    dp_nominal=2e5,
    m_flow_start=m_flow) annotation (Placement(transformation(extent={{-40,60},{-20,80}})));
  TRANSFORM.Fluid.Machines.Pump headQuadraticT(
    redeclare package Medium = Medium,
    redeclare model FlowChar = CR.Head.Quadratic,
    impellerScaling=TRANSFORM.Fluid.Types.ImpellerScaling.Trimmed,
    diameter=r_D*headQuadraticT.diameter_nominal,
    d_nominal=headQuadraticN.d_nominal,
    p_a_start=5e5,
    p_b_start=p_out,
    T_start=T,
    m_flow_nominal=10,
    dp_nominal=2e5,
    m_flow_start=r_D*m_flow) annotation (Placement(transformation(extent={{10,60},{30,80}})));
  TRANSFORM.Fluid.Machines.Pump_Controlled efficiencyN(
    redeclare package Medium = Medium,
    redeclare model EfficiencyChar = MC.Efficiency.QuadraticCurve,
    controlType="RPM",
    p_a_start=5e5,
    p_b_start=p_out,
    T_a_start=T,
    m_flow_nominal=10,
    dp_nominal=2e5,
    m_flow_start=m_flow) annotation (Placement(transformation(extent={{-40,15},{-20,35}})));
  TRANSFORM.Fluid.Machines.Pump_Controlled efficiencyT(
    redeclare package Medium = Medium,
    redeclare model EfficiencyChar = MC.Efficiency.QuadraticCurve,
    controlType="RPM",
    impellerScaling=TRANSFORM.Fluid.Types.ImpellerScaling.Trimmed,
    diameter=r_D*efficiencyT.diameter_nominal,
    d_nominal=efficiencyN.d_nominal,
    p_a_start=5e5,
    p_b_start=p_out,
    T_a_start=T,
    m_flow_nominal=10,
    dp_nominal=2e5,
    m_flow_start=r_D*m_flow) annotation (Placement(transformation(extent={{10,15},{30,35}})));
  TRANSFORM.Fluid.Machines.Pump_Controlled checkQuadraticN(
    redeclare package Medium = Medium,
    redeclare model FlowChar = MC.Flow.Quadratic (checkValve=true),
    controlType="RPM",
    p_a_start=5e5,
    p_b_start=p_out,
    T_a_start=T,
    m_flow_nominal=10,
    dp_nominal=2e5,
    m_flow_start=m_flow) annotation (Placement(transformation(extent={{-40,-30},{-20,-10}})));
  TRANSFORM.Fluid.Machines.Pump_Controlled checkQuadraticT(
    redeclare package Medium = Medium,
    redeclare model FlowChar = MC.Flow.Quadratic (checkValve=true),
    controlType="RPM",
    impellerScaling=TRANSFORM.Fluid.Types.ImpellerScaling.Trimmed,
    diameter=r_D*checkQuadraticT.diameter_nominal,
    d_nominal=checkQuadraticN.d_nominal,
    p_a_start=5e5,
    p_b_start=p_out,
    T_a_start=T,
    m_flow_nominal=10,
    dp_nominal=2e5,
    m_flow_start=r_D*m_flow) annotation (Placement(transformation(extent={{10,-30},{30,-10}})));
  TRANSFORM.Fluid.Machines.Pump checkCurveN(
    redeclare package Medium = Medium,
    checkValve=true,
    p_a_start=5e5,
    p_b_start=p_out,
    T_start=T,
    m_flow_nominal=10,
    dp_nominal=2e5,
    m_flow_start=m_flow) annotation (Placement(transformation(extent={{-40,-75},{-20,-55}})));
  TRANSFORM.Fluid.Machines.Pump checkCurveT(
    redeclare package Medium = Medium,
    checkValve=true,
    impellerScaling=TRANSFORM.Fluid.Types.ImpellerScaling.Trimmed,
    diameter=r_D*checkCurveT.diameter_nominal,
    d_nominal=checkCurveN.d_nominal,
    p_a_start=5e5,
    p_b_start=p_out,
    T_start=T,
    m_flow_nominal=10,
    dp_nominal=2e5,
    m_flow_start=r_D*m_flow) annotation (Placement(transformation(extent={{10,-75},{30,-55}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source[8](
    redeclare each package Medium = Medium,
    m_flow={m_flow,r_D*m_flow,m_flow,r_D*m_flow,m_flow,r_D*m_flow,m_flow,r_D*m_flow},
    each T=T,
    each nPorts=1) annotation (Placement(transformation(extent={{-90,-10},{-70,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(
    redeclare package Medium = Medium,
    p=p_out,
    T=T,
    nPorts=8) annotation (Placement(transformation(extent={{90,-10},{70,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={headQuadraticT.head/headQuadraticN.head,efficiencyT.eta_is/efficiencyN.eta_is,checkQuadraticT.head/checkQuadraticN.head,
        checkCurveT.head/checkCurveN.head,checkCurveT.W/checkCurveN.W})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source[1].ports[1], headQuadraticN.port_a);
  connect(headQuadraticN.port_b, outlet.ports[1]);
  connect(source[2].ports[1], headQuadraticT.port_a);
  connect(headQuadraticT.port_b, outlet.ports[2]);
  connect(source[3].ports[1], efficiencyN.port_a);
  connect(efficiencyN.port_b, outlet.ports[3]);
  connect(source[4].ports[1], efficiencyT.port_a);
  connect(efficiencyT.port_b, outlet.ports[4]);
  connect(source[5].ports[1], checkQuadraticN.port_a);
  connect(checkQuadraticN.port_b, outlet.ports[5]);
  connect(source[6].ports[1], checkQuadraticT.port_a);
  connect(checkQuadraticT.port_b, outlet.ports[6]);
  connect(source[7].ports[1], checkCurveN.port_a);
  connect(checkCurveN.port_b, outlet.ports[7]);
  connect(source[8].ports[1], checkCurveT.port_a);
  connect(checkCurveT.port_b, outlet.ports[8]);
  annotation (experiment(StopTime=1, Tolerance=1e-06),
    Documentation(info="<html>
<p>Four pairs of pumps at nominal speed: the first of each with the nominal impeller and 6 kg/s, the second with its impeller trimmed to 0.9 of the diameter and 0.9 of the flow. Then the head is
0.9<sup>2</sup> of that of the first pump, the power 0.9<sup>3</sup>, and the efficiency the same.</p>
<p>x[1]: head, <code>Pump</code> with <code>Head.Quadratic</code>. x[2]: efficiency, <code>Pump_Controlled</code> with <code>Efficiency.QuadraticCurve</code>. x[3]: head, <code>Pump_Controlled</code> with
<code>Flow.Quadratic</code> and a check valve. x[4], x[5]: head and power, <code>Pump</code> with a check valve.</p>
<p>Status: validated (reference: trimming laws, by hand).</p>
</html>"));
end Pump_ImpellerTrim_Curves;
