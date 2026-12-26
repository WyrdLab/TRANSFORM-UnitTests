within TRANSFORMTest.Fluid.Machines;
model Pump_PowerAtRest
  "A pump at rest takes no shaft power: the head loss of water driven backwards through it heats the water; near rest the water takes the power of the shaft"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  parameter SI.MassFlowRate m_flow_nominal=10 "Nominal flow of each pump";
  parameter SI.PressureDifference dp_nominal=50e5 "Nominal pressure rise of each pump";
  parameter Modelica.Units.NonSI.AngularVelocity_rpm N_nominal=1500 "Nominal speed";
  parameter SI.Density d_nominal=1000 "Nominal density";
  parameter SI.Efficiency eta=0.75 "Pump efficiency";
  parameter SI.Pressure p=70e5 "Pressure at port_b, where the water enters";
  parameter SI.Temperature T=300 "Temperature of the water that enters";
  TRANSFORM.Fluid.Machines.Pump pumpA(
    redeclare package Medium = Medium,
    N_nominal=N_nominal,
    m_flow_nominal=m_flow_nominal,
    dp_nominal=dp_nominal,
    d_nominal=d_nominal,
    controlType="RPM",
    N_input=0,
    p_a_start=p - dp_nominal,
    p_b_start=p,
    T_start=T,
    m_flow_start=-m_flow_nominal,
    redeclare model FlowChar = TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Head.Quadratic,
    redeclare model EfficiencyChar = TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Efficiency.Constant (eta_constant=eta)) "At rest";
  TRANSFORM.Fluid.Machines.Pump_Controlled pumpB(
    redeclare package Medium = Medium,
    N_nominal=N_nominal,
    m_flow_nominal=m_flow_nominal,
    dp_nominal=dp_nominal,
    d_nominal=d_nominal,
    controlType="RPM",
    N_input=0,
    p_a_start=p - dp_nominal,
    p_b_start=p,
    T_a_start=T,
    m_flow_start=-m_flow_nominal,
    redeclare model FlowChar = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.Quadratic,
    redeclare model EfficiencyChar = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency.Constant (eta_constant=eta)) "At rest";
  TRANSFORM.Fluid.Machines.Pump_wShaft pumpC(
    redeclare package Medium = Medium,
    N_nominal=N_nominal,
    m_flow_nominal=m_flow_nominal,
    dp_nominal=dp_nominal,
    d_nominal=d_nominal,
    p_a_start=p - dp_nominal,
    p_b_start=p,
    T_start=T,
    m_flow_start=-m_flow_nominal,
    redeclare model FlowChar = TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Head.Quadratic,
    redeclare model EfficiencyChar = TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Efficiency.Constant (eta_constant=eta)) "From rest to 10 % of the nominal speed";
  TRANSFORM.Fluid.Machines.Pump_Mechanical pumpD(
    redeclare package Medium = Medium,
    N_nominal=N_nominal,
    m_flow_nominal=m_flow_nominal,
    dp_nominal=dp_nominal,
    d_nominal=d_nominal,
    p_a_start=p - dp_nominal,
    p_b_start=p,
    T_a_start=T,
    m_flow_start=-m_flow_nominal,
    redeclare model FlowChar = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.Quadratic,
    redeclare model EfficiencyChar = TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Efficiency.Constant (eta_constant=eta)) "From rest to 10 % of the nominal speed";
  TRANSFORM.Fluid.Machines.Pump_wShaft pumpE(
    redeclare package Medium = Medium,
    N_nominal=N_nominal,
    m_flow_nominal=m_flow_nominal,
    dp_nominal=dp_nominal,
    d_nominal=d_nominal,
    p_a_start=p - dp_nominal,
    p_b_start=p,
    T_start=T,
    m_flow_start=-m_flow_nominal,
    redeclare model FlowChar = TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Head.Quadratic,
    redeclare model EfficiencyChar = TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Efficiency.Constant (eta_constant=eta)) "From rest backwards to 10 % of the nominal speed";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T draw[5](
    redeclare each package Medium = Medium,
    each m_flow=-m_flow_nominal,
    each T=T,
    each nPorts=1) "Draws the water backwards through the pumps";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet[5](
    redeclare each package Medium = Medium,
    each p=p,
    each T=T,
    each nPorts=1);
  Modelica.Mechanics.Rotational.Sources.Speed shaft[3](each exact=true);
  Modelica.Blocks.Sources.Ramp speed[3](
    height={0.1,0.1,-0.1}*Modelica.Units.Conversions.from_rpm(N_nominal),
    each duration=10);
  SI.SpecificEnthalpy h_in=Medium.specificEnthalpy_pT(p, T) "Enthalpy of the water that enters";
  SI.Power Ps_fluid[3]=m_flow_nominal*({pumpC.port_a.h_outflow,pumpD.port_a.h_outflow,pumpE.port_a.h_outflow} .- h_in)
    "Power the water takes";
  SI.Power Ps_shaft[3]={-shaft[i].flange.tau*shaft[i].w for i in 1:3} "Power of the shaft, torque times speed";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=13, x={
        Medium.temperature_ph(pumpA.port_a.p, pumpA.port_a.h_outflow),
        Medium.temperature_ph(pumpB.port_a.p, pumpB.port_a.h_outflow),
        Ps_fluid[1],Ps_fluid[2],Ps_shaft[1],Ps_shaft[2],
        pumpA.W,pumpB.W,pumpC.W,pumpD.W,
        Ps_fluid[3],Ps_shaft[3],pumpE.W})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(draw[1].ports[1], pumpA.port_a);
  connect(draw[2].ports[1], pumpB.port_a);
  connect(draw[3].ports[1], pumpC.port_a);
  connect(draw[4].ports[1], pumpD.port_a);
  connect(draw[5].ports[1], pumpE.port_a);
  connect(pumpA.port_b, inlet[1].ports[1]);
  connect(pumpB.port_b, inlet[2].ports[1]);
  connect(pumpC.port_b, inlet[3].ports[1]);
  connect(pumpD.port_b, inlet[4].ports[1]);
  connect(pumpE.port_b, inlet[5].ports[1]);
  connect(speed.y, shaft.w_ref);
  connect(shaft[1].flange, pumpC.shaft);
  connect(shaft[2].flange, pumpD.shaft);
  connect(shaft[3].flange, pumpE.shaft);
  annotation (experiment(StopTime=10, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the shaft power of <code>Pump</code>, <code>Pump_Controlled</code>, <code>Pump_wShaft</code> and <code>Pump_Mechanical</code> at and near rest. The nominal
flow of water is driven backwards through pumps with a quadratic head curve and an efficiency of 0.75. The first two are at rest: they take no shaft power, and the water leaves
with the enthalpy it had, warmer by the head loss of 50 bar. The shaft of the next two turns from rest to 10 % of the nominal speed, that of the last,
a second <code>Pump_wShaft</code>, as fast backwards: the water takes the power of the shaft.
The pumps are outside their normal range, which gives a warning.</p>
<p>x[1], x[2]: temperature of the water that leaves <code>Pump</code> and <code>Pump_Controlled</code>. x[3], x[4]: power that the water takes in <code>Pump_wShaft</code> and
<code>Pump_Mechanical</code>. x[5], x[6]: torque times speed of their shafts. x[7] to x[10]: the shaft power <code>W</code> of the four pumps.
x[11], x[12], x[13]: power that the water takes, torque times speed and <code>W</code> of the pump that turns backwards.</p>
<p>Status: validated (reference: water throttled at constant enthalpy, IAPWS-95 from CoolProp, and the power from the head curve and the efficiency, below 5 % of the nominal speed
times the square of the speed over that speed).</p>
</html>"));
end Pump_PowerAtRest;
