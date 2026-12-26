within TRANSFORMTest.Fluid.ClosureRelations;
model Friction_FlowFromPressure "Rising pipe with cold water below and warm water above, flow from the pressure drop"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  package FM = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D;
  constant Integer n=5 "Number of flow models";
  parameter SI.Length D=0.02 "Diameter";
  parameter SI.Length L=6 "Length";
  parameter SI.Height dz=4 "Height of the upper end above the lower end";
  parameter SI.Height e=5e-5 "Roughness";
  parameter SI.Temperature T_lower=293.15 "Water temperature at the lower end";
  parameter SI.Temperature T_upper=363.15 "Water temperature at the upper end";
  parameter SI.Pressure p_lower=3e5 "Pressure at the lower end";
  SI.PressureDifference dp=45e3 - 12e3*time "Pressure drop from the lower to the upper end, first flow up, then down";
  Medium.ThermodynamicState states[2]={Medium.setState_pT(p_lower, T_lower),Medium.setState_pT(p_lower - dp, T_upper)};
  FM.SinglePhase_Developed_2Region_NumStable developed(redeclare package Medium = Medium, nFM=1, states=states, from_dp=true, continuousFlowReversal=true,
    momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyState, dps_start={45e3}, m_flows_start={0.3}, vs={0,0}, Ts_wall={300,300}, dimensions={D,D},
    crossAreas=fill(Modelica.Constants.pi*D^2/4, 2), perimeters=fill(Modelica.Constants.pi*D, 2), dlengths={L}, roughnesses={e,e}, dheights={dz})
    annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
  FM.SinglePhase_Turbulent_MSL quadratic(redeclare package Medium = Medium, nFM=1, states=states, from_dp=true, continuousFlowReversal=true,
    momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyState, dps_start={45e3}, m_flows_start={0.3}, vs={0,0}, Ts_wall={300,300}, dimensions={D,D},
    crossAreas=fill(Modelica.Constants.pi*D^2/4, 2), perimeters=fill(Modelica.Constants.pi*D, 2), dlengths={L}, roughnesses={e,e}, dheights={dz})
    annotation (Placement(transformation(extent={{-10,40},{10,60}})));
  FM.SinglePhase_ReynoldsRelation_NumStable relation(redeclare package Medium = Medium, nFM=1, states=states, from_dp=true, continuousFlowReversal=true,
    A=3, B=50, C=0.4,
    momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyState, dps_start={45e3}, m_flows_start={0.3}, vs={0,0}, Ts_wall={300,300}, dimensions={D,D},
    crossAreas=fill(Modelica.Constants.pi*D^2/4, 2), perimeters=fill(Modelica.Constants.pi*D, 2), dlengths={L}, roughnesses={e,e}, dheights={dz})
    annotation (Placement(transformation(extent={{40,40},{60,60}})));
  FM.TwoPhase_Developed_2Region_NumStable twoPhase(redeclare package Medium = Medium, nFM=1, states=states, from_dp=true, continuousFlowReversal=true,
    momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyState, dps_start={45e3}, m_flows_start={0.3}, vs={0,0}, Ts_wall={300,300}, dimensions={D,D},
    crossAreas=fill(Modelica.Constants.pi*D^2/4, 2), perimeters=fill(Modelica.Constants.pi*D, 2), dlengths={L}, roughnesses={e,e}, dheights={dz})
    annotation (Placement(transformation(extent={{-60,-20},{-40,0}})));
  FM.TwoPhase_Developed_2Region_NumStable_alternate twoPhase_alternate(redeclare package Medium = Medium, nFM=1, states=states, from_dp=true, continuousFlowReversal=true,
    momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyState, dps_start={45e3}, m_flows_start={0.3}, vs={0,0}, Ts_wall={300,300}, dimensions={D,D},
    crossAreas=fill(Modelica.Constants.pi*D^2/4, 2), perimeters=fill(Modelica.Constants.pi*D, 2), dlengths={L}, roughnesses={e,e}, dheights={dz})
    annotation (Placement(transformation(extent={{-10,-20},{10,0}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=n, x={developed.m_flows[1],quadratic.m_flows[1],relation.m_flows[1],twoPhase.m_flows[1],twoPhase_alternate.m_flows[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the flow between two volumes of different temperature with <code>from_dp = true</code> and <code>continuousFlowReversal = true</code>. The pressure drop
falls from 45 to 33 kPa, so that the water flows up and then down. The density and viscosity that count are those of the water that flows.</p>
<p>x[1] to x[5]: mass flow rate in <code>SinglePhase_Developed_2Region_NumStable</code>, <code>SinglePhase_Turbulent_MSL</code>, <code>SinglePhase_ReynoldsRelation_NumStable</code>,
<code>TwoPhase_Developed_2Region_NumStable</code> and its variant <code>_alternate</code>.</p>
<p>Status: validated (reference: hand calculation outside Modelica with the friction factors of Colebrook and of fully
rough flow, <code>g*dz*rho</code> and properties of IAPWS-IF97; it holds outside the short curve that joins both directions).</p>
</html>"));
end Friction_FlowFromPressure;
