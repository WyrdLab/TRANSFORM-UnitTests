within TRANSFORMTest.Fluid.ClosureRelations;
model TwoPhaseFriction_StartOfBoiling
  "Friction of the two-phase flow model from liquid through the start of boiling to steam"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  package FM = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D;
  function mixture "Specific enthalpy at a pressure and a thermodynamic quality"
    input SI.Pressure p;
    input Real x;
    output SI.SpecificEnthalpy h;
  protected
    Medium.SaturationProperties sat=Medium.setSat_p(p);
  algorithm
    h := (1 - x)*Medium.bubbleEnthalpy(sat) + x*Medium.dewEnthalpy(sat);
  end mixture;
  Real x_low=-0.01 + 0.03*time "Quality at 1 bar";
  Real x_high=-0.1 + 1.2*time "Quality at 70 bar";
  // Pressure drop given, the flow is the result
  parameter SI.PressureDifference dp[2]={500,-2000} "Pressure drop from a to b";
  parameter SI.Length D[2]={0.012,0.009} "Diameter";
  parameter SI.Area A[2]={0.25*Modelica.Constants.pi*D[i]^2 for i in 1:2} "Flow area";
  parameter SI.Pressure p_low[2]={1e5 + dp[1],1e5};
  parameter SI.Pressure p_high[2]={70e5 + dp[2],70e5};
  SI.SpecificEnthalpy h_low[2]={mixture(p_low[1], x_low),mixture(p_low[2], x_low + 0.01)};
  SI.SpecificEnthalpy h_high[2]={mixture(p_high[1], x_high + 0.05),mixture(p_high[2], x_high)};
  Medium.ThermodynamicState states_low[2]={Medium.setState_ph(p_low[i], h_low[i]) for i in 1:2};
  Medium.ThermodynamicState states_high[2]={Medium.setState_ph(p_high[i], h_high[i]) for i in 1:2};
  FM.TwoPhase_Developed_2Region_NumStable low(
    redeclare package Medium = Medium,
    nFM=1,
    momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    dps_start={dp[1]},
    m_flows_start={0.05},
    states=states_low,
    vs={0,0},
    Ts_wall=Medium.temperature(states_low),
    dimensions=fill(D[1], 2),
    crossAreas=fill(A[1], 2),
    perimeters=fill(Modelica.Constants.pi*D[1], 2),
    dlengths={0.8},
    roughnesses=fill(1e-5, 2),
    dheights={0}) "1 bar, properties of the upstream volume";
  FM.TwoPhase_Developed_2Region_NumStable high(
    redeclare package Medium = Medium,
    nFM=1,
    momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    dps_start={dp[2]},
    m_flows_start={-0.05},
    states=states_high,
    vs={0,0},
    Ts_wall=Medium.temperature(states_high),
    dimensions=fill(D[2], 2),
    crossAreas=fill(A[2], 2),
    perimeters=fill(Modelica.Constants.pi*D[2], 2),
    dlengths={1.3},
    roughnesses=fill(2e-5, 2),
    dheights={0},
    useUpstreamScheme=false) "70 bar, reversed flow, mean properties of the two volumes";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={low.m_flows[1],low.Res[1],high.m_flows[1],high.Res[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the flow model <code>TwoPhase_Developed_2Region_NumStable</code>: one flow segment with water between two states with a given pressure drop.</p>
<p>x[1], x[2]: flow rate and Reynolds number at 1 bar, 500 Pa in 0.8 m of a 12 mm pipe, while the quality rises from -0.01 to 0.02 upstream and is 0.01 higher
downstream. x[3], x[4]: the same at 70 bar with reversed flow and mean properties, 2 kPa in 1.3 m of a 9 mm pipe, while the quality rises from -0.1 to 1.1 upstream and
is 0.05 higher downstream.</p>
<p>Status: validated (reference: the friction factor of Colebrook with the density and viscosity of the homogeneous mixture, written out outside Modelica with the water
properties of CoolProp).</p>
</html>"));
end TwoPhaseFriction_StartOfBoiling;
