within TRANSFORMTest.Fluid.Volumes;
model BoilerDrum_DryRiserSteam "Riser flow that is drier than the steam separated from it"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  parameter SI.Pressure p_start=70e5 "Start pressure";
  parameter SI.MassFlowRate m_flows[3]={5,3,4} "Riser flows";
  parameter Real x_risers[3]={0.8,0.3,0.4} "Quality of the riser flows at the start pressure, at the start";
  parameter Real x_rate(unit="1/s")=0.02 "Rise of the quality of the first";
  parameter Real eta_sep[3]={1,0,0.8};
  Real x_sep[3](each unit="1")={1 - (drum[i].medium_vapor.d/drum[i].medium_liquid.d)^eta_sep[i] for i in 1:3} "Quality that eta_sep gives";
  Real x[3](each unit="1")={(drum[i].h_riser - drum[i].mediaProps_vapor.h_lsat)/(drum[i].mediaProps_vapor.h_vsat - drum[i].mediaProps_vapor.h_lsat) for i in 1:3} "Quality of the riser flow";
  SI.MassFlowRate m_flow_vapor[3]={m_flows[i]*x[i]/noEvent(max(x[i], x_sep[i])) for i in 1:3} "By hand";
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.BoilerDrum drum[3](
    redeclare each package Medium = Medium,
    redeclare each model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.Cylinder (
        length=4, r_inner=1, th_wall=0.05),
    each energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    each p_vapor_start=p_start,
    each use_T_start=false,
    each h_liquid_start=h_l,
    each h_vapor_start=h_v,
    each Twall_start=Medium.saturationTemperature(p_start),
    each d_wall=8000,
    each cp_wall=500,
    each alpha_WL=0,
    each alpha_WV=0,
    eta_sep=eta_sep) annotation (Placement(transformation(extent={{-20,-20},{20,20}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h riser[3](
    redeclare each package Medium = Medium,
    m_flow=m_flows,
    each use_h_in=true,
    each nPorts=1) annotation (Placement(transformation(extent={{-60,-60},{-40,-40}})));
  Modelica.Blocks.Sources.RealExpression h_riser[3](y={h_l + (x_risers[i] + (if i == 1 then x_rate*time else 0))*(h_v - h_l) for i in 1:3})
    annotation (Placement(transformation(extent={{-100,-56},{-80,-36}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=6,
    x={drum[1].m_flow_riser_vapor,drum[2].m_flow_riser_vapor,drum[3].m_flow_riser_vapor,drum[1].h_riserSepVap/1e6,drum[1].medium_vapor.p/1e5,drum[3].medium_vapor.p/1e5},
    x_reference={m_flow_vapor[1],m_flow_vapor[2],m_flow_vapor[3],drum[1].h_riserSepVap/1e6,drum[1].medium_vapor.p/1e5,drum[3].medium_vapor.p/1e5})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
protected
  final parameter SI.SpecificEnthalpy h_l=Medium.bubbleEnthalpy(Medium.setSat_p(p_start));
  final parameter SI.SpecificEnthalpy h_v=Medium.dewEnthalpy(Medium.setSat_p(p_start));
equation
  connect(h_riser.y, riser.h_in) annotation (Line(points={{-79,-46},{-60,-46}}, color={0,0,127}));
  connect(riser.ports[1], drum.riserPort) annotation (Line(points={{-40,-50},{-14,-50},{-14,-16}}, color={0,127,255}));
  annotation (experiment(StopTime=15, Interval=0.1, Tolerance=1e-07, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the separation of the riser flow in <code>TRANSFORM.Fluid.Volumes.BoilerDrum</code>, with closed drums.</p>
<p>x[1]: riser flow that joins the vapor (kg/s) while its quality rises from 0.8 to 1.1, past the 0.95 of the separated steam: from there on it is the whole
5 kg/s and not more. x[2]: the same for <code>eta_sep=0</code>, the whole 3 kg/s. x[3]: a wet riser flow with <code>eta_sep=0.8</code>. x[4]: enthalpy of the
separated steam of the first drum (MJ/kg). x[5], x[6]: pressures of the first and the last drum (bar).</p>
<p>Status: validated for x[1] to x[3] at the start and once the riser flow is drier than the separated steam (reference: the vapor takes the steam of the riser flow over the quality of the separated steam, at most the whole
flow), regression-locked for the time between and for the others.</p>
</html>"));
end BoilerDrum_DryRiserSteam;
