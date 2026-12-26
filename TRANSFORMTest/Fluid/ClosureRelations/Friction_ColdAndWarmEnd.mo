within TRANSFORMTest.Fluid.ClosureRelations;
model Friction_ColdAndWarmEnd "Rising pipe with cold water below and warm water above, flow up and down"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  package FM = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D;
  constant Integer n=6 "Number of flow models";
  parameter SI.Length D=0.02 "Diameter";
  parameter SI.Length L=6 "Length";
  parameter SI.Height dz=4 "Height of the warm end above the cold end";
  parameter SI.Height e=5e-5 "Roughness";
  parameter SI.Temperature T_lower=293.15 "Water temperature at the lower end";
  parameter SI.Temperature T_upper=363.15 "Water temperature at the upper end";
  parameter SI.Pressure p_lower=3e5 "Pressure at the lower end";
  parameter SI.MassFlowRate m_flow_up=0.2 "Flow up at the start";
  parameter SI.MassFlowRate m_flow_down=0.16 "Flow down at the end";
  SI.MassFlowRate m_flow=m_flow_up - (m_flow_up + m_flow_down)*time "Up, at rest, and down";
  SI.Pressure ps_upper[n](each start=2.5e5) "Pressures at the upper end";
  Medium.ThermodynamicState states[n,2]={{Medium.setState_pT(p_lower, T_lower),Medium.setState_pT(ps_upper[i], T_upper)} for i in 1:n};
  FM.SinglePhase_Developed_2Region_NumStable developed(redeclare package Medium = Medium, nFM=1, states=states[1, :], from_dp=false, continuousFlowReversal=true,
    momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyState, dps_start={4e4}, m_flows_start={0.2}, vs={0,0}, Ts_wall={300,300}, dimensions={D,D},
    crossAreas=fill(Modelica.Constants.pi*D^2/4, 2), perimeters=fill(Modelica.Constants.pi*D, 2), dlengths={L}, roughnesses={e,e}, dheights={dz})
    annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
  FM.SinglePhase_Turbulent_MSL quadratic(redeclare package Medium = Medium, nFM=1, states=states[2, :], from_dp=false, continuousFlowReversal=true,
    momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyState, dps_start={4e4}, m_flows_start={0.2}, vs={0,0}, Ts_wall={300,300}, dimensions={D,D},
    crossAreas=fill(Modelica.Constants.pi*D^2/4, 2), perimeters=fill(Modelica.Constants.pi*D, 2), dlengths={L}, roughnesses={e,e}, dheights={dz})
    annotation (Placement(transformation(extent={{-10,40},{10,60}})));
  FM.SinglePhase_ReynoldsRelation_NumStable relation(redeclare package Medium = Medium, nFM=1, states=states[3, :], from_dp=false, continuousFlowReversal=true,
    A=3, B=50, C=0.4,
    momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyState, dps_start={4e4}, m_flows_start={0.2}, vs={0,0}, Ts_wall={300,300}, dimensions={D,D},
    crossAreas=fill(Modelica.Constants.pi*D^2/4, 2), perimeters=fill(Modelica.Constants.pi*D, 2), dlengths={L}, roughnesses={e,e}, dheights={dz})
    annotation (Placement(transformation(extent={{40,40},{60,60}})));
  FM.TwoPhase_Developed_2Region_NumStable twoPhase(redeclare package Medium = Medium, nFM=1, states=states[4, :], from_dp=false, continuousFlowReversal=true,
    momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyState, dps_start={4e4}, m_flows_start={0.2}, vs={0,0}, Ts_wall={300,300}, dimensions={D,D},
    crossAreas=fill(Modelica.Constants.pi*D^2/4, 2), perimeters=fill(Modelica.Constants.pi*D, 2), dlengths={L}, roughnesses={e,e}, dheights={dz})
    annotation (Placement(transformation(extent={{-60,-20},{-40,0}})));
  FM.TwoPhase_Developed_2Region_NumStable_alternate twoPhase_alternate(redeclare package Medium = Medium, nFM=1, states=states[5, :], from_dp=false, continuousFlowReversal=true,
    momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyState, dps_start={4e4}, m_flows_start={0.2}, vs={0,0}, Ts_wall={300,300}, dimensions={D,D},
    crossAreas=fill(Modelica.Constants.pi*D^2/4, 2), perimeters=fill(Modelica.Constants.pi*D, 2), dlengths={L}, roughnesses={e,e}, dheights={dz})
    annotation (Placement(transformation(extent={{-10,-20},{10,0}})));
  FM.SinglePhase_Developed_2Region_Simple simple(redeclare package Medium = Medium, nFM=1, states=states[6, :],
    momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyState, dps_start={4e4}, m_flows_start={0.2}, vs={0,0}, Ts_wall={300,300}, dimensions={D,D},
    crossAreas=fill(Modelica.Constants.pi*D^2/4, 2), perimeters=fill(Modelica.Constants.pi*D, 2), dlengths={L}, roughnesses={e,e}, dheights={0})
    annotation (Placement(transformation(extent={{40,-20},{60,0}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=n, x=p_lower .- ps_upper)
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  developed.m_flows[1] = m_flow;
  quadratic.m_flows[1] = m_flow;
  relation.m_flows[1] = m_flow;
  twoPhase.m_flows[1] = m_flow;
  twoPhase_alternate.m_flows[1] = m_flow;
  simple.m_flows[1] = m_flow;
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the pressure drop between two volumes of different temperature, cold water below and warm water above. The mass flow rate falls from 0.2 kg/s
upwards to 0.16 kg/s downwards. The density and viscosity that count are those of the water that flows: the cold water on the way up, the warm water on the way down.</p>
<p>x[1] to x[5]: pressure drop of friction and gravity with <code>continuousFlowReversal = true</code> in <code>SinglePhase_Developed_2Region_NumStable</code>,
<code>SinglePhase_Turbulent_MSL</code>, <code>SinglePhase_ReynoldsRelation_NumStable</code>, <code>TwoPhase_Developed_2Region_NumStable</code> and its variant
<code>_alternate</code>. x[6]: pressure drop of friction in <code>SinglePhase_Developed_2Region_Simple</code>, whose Reynolds number and friction factor have the mean
viscosity of both volumes.</p>
<p>Status: validated (reference: hand calculation outside Modelica with the friction factors of Swamee and Jain and of fully rough flow, <code>g*dz*rho</code> and properties
of IAPWS-IF97).</p>
</html>"));
end Friction_ColdAndWarmEnd;
