within TRANSFORMTest.Fluid.ClosureRelations;
model ReynoldsRelation_RoundTrip
  "Round trip of the LaminarTurbulent_ReynoldsRelation functions: mass flow rate to pressure drop and back, for six A, B, C sets"
  // The mass flow rate sweeps 1e-5 to 100 kg/s (Re about 1 to 1e7) on a log scale, in both
  // directions, with different properties and diameters at the two ends.
  //   unitTests.x[1]: largest relative gap of dp_MFLOW(dp_DP(m)) to m
  //   unitTests.x[2]: largest relative gap of Internal.m_flow_of_dp_fric(Internal.dp_fric_of_m_flow(m)) to m
  //   unitTests.x[3]: largest gap of (dm_flow/ddp)*(ddp/dm_flow) to 1, the two derivative outputs
  //   unitTests.x[4]: largest |dp_MFLOW(0)| and |Internal.m_flow_of_dp_fric(0)| (zero flow)
  //   unitTests.x[5]: largest relative gap of dp_MFLOW_staticHead(dp_DP_staticHead(m)) to m, with
  //   a static head of either sign (with the negative one dp_DP_staticHead sets its band from
  //   Internal.m_flow_of_dp_fric); meaningful from 5 s on (|m| >= 1 kg/s), where neither function
  //   regularizes
  //   unitTests.x[6]: slope dm_flow/ddp of Internal.m_flow_of_dp_fric at zero pressure drop: its
  //   relative gap to the laminar 2*crossArea*D*rho/(mu*B) for the two C = 1 sets, and its value
  //   for C = 1.5, where it is 0
  extends TRANSFORM.Icons.Example;
  import RR =
    TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.LaminarTurbulent_ReynoldsRelation;
  parameter Integer nSets=6 "Number of A, B, C sets";
  parameter Real As[nSets]={0,0.5,0,1,0.2,1} "Constant part of fL/D+K";
  parameter Real Bs[nSets]={64,64,0.316,0.316,10,0} "Factor of Re^(-C) in fL/D+K";
  parameter Real Cs[nSets]={1,1,0.25,0.25,1.5,0.25} "Exponent of Re in fL/D+K";
  parameter SI.MassFlowRate m_ref=0.01 "Mass flow rate at 3 s";
  parameter Real g_times_height_ab[2]=Modelica.Constants.g_n*{0.01,-0.01}
    "Static heads per density: rho_a > rho_b, so dp_grav_a > dp_grav_b with the first and < with the second";
  parameter RR.dp_IN_con IN_con[nSets](
    each diameter_a=0.01,
    each diameter_b=0.012,
    A=As,
    B=Bs,
    C=Cs);
  parameter RR.dp_IN_var IN_var(
    rho_a=998,
    rho_b=990,
    mu_a=1e-3,
    mu_b=0.8e-3);
  SI.MassFlowRate m=m_ref*10^(time - 3) "Mass flow rate, positive";
  SI.MassFlowRate m_p[nSets] "dp_MFLOW(dp_DP(m))";
  SI.MassFlowRate m_n[nSets] "dp_MFLOW(dp_DP(-m))";
  SI.MassFlowRate mi_p[nSets] "Internal round trip of m";
  SI.MassFlowRate mi_n[nSets] "Internal round trip of -m";
  Real dmdp_p[nSets] "dm_flow_ddp_fric at dp_fric(m)";
  Real dmdp_n[nSets] "dm_flow_ddp_fric at dp_fric(-m)";
  Real ddpdm_p[nSets] "ddp_fric_dm_flow at m";
  Real ddpdm_n[nSets] "ddp_fric_dm_flow at -m";
  SI.Pressure dpf_p[nSets] "Friction pressure drop at m";
  SI.Pressure dpf_n[nSets] "Friction pressure drop at -m";
  SI.MassFlowRate ms_p[nSets, 2] "dp_MFLOW_staticHead(dp_DP_staticHead(m)), each static head";
  SI.MassFlowRate ms_n[nSets, 2] "dp_MFLOW_staticHead(dp_DP_staticHead(-m)), each static head";
  Real dmdp_zero[nSets] "dm_flow_ddp_fric at zero pressure drop";
  final parameter Real dmdp_laminar[nSets]={2*0.5*(IN_con[k].crossArea_a + IN_con[k].crossArea_b)*
    0.5*(IN_con[k].diameter_a + IN_con[k].diameter_b)*IN_var.rho_a/(IN_var.mu_a*max(Bs[k], 1e-12))
    for k in 1:nSets} "dm_flow_ddp_fric of the linear law A = 0, C = 1 with each set's B";
  SI.MassFlowRate m_zero[nSets] "|dp_MFLOW(0)| + |Internal.m_flow_of_dp_fric(0)|";
  Real err[6, nSets] "Gaps of each set, as listed for unitTests.x";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={max(err[i, :]) for i in 1:6})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  for k in 1:nSets loop
    m_p[k] = RR.dp_MFLOW(IN_con[k], IN_var, RR.dp_DP(IN_con[k], IN_var, m));
    m_n[k] = RR.dp_MFLOW(IN_con[k], IN_var, RR.dp_DP(IN_con[k], IN_var, -m));
    (dpf_p[k], ddpdm_p[k]) = RR.Internal.dp_fric_of_m_flow(IN_con[k], IN_var, m);
    (dpf_n[k], ddpdm_n[k]) = RR.Internal.dp_fric_of_m_flow(IN_con[k], IN_var, -m);
    (mi_p[k], dmdp_p[k]) = RR.Internal.m_flow_of_dp_fric(IN_con[k], IN_var, dpf_p[k]);
    (mi_n[k], dmdp_n[k]) = RR.Internal.m_flow_of_dp_fric(IN_con[k], IN_var, dpf_n[k]);
    for j in 1:2 loop
      ms_p[k, j] = RR.dp_MFLOW_staticHead(IN_con[k], IN_var,
        RR.dp_DP_staticHead(IN_con[k], IN_var, m, g_times_height_ab=g_times_height_ab[j]),
        g_times_height_ab=g_times_height_ab[j]);
      ms_n[k, j] = RR.dp_MFLOW_staticHead(IN_con[k], IN_var,
        RR.dp_DP_staticHead(IN_con[k], IN_var, -m, g_times_height_ab=g_times_height_ab[j]),
        g_times_height_ab=g_times_height_ab[j]);
    end for;
    (, dmdp_zero[k]) = RR.Internal.m_flow_of_dp_fric(IN_con[k], IN_var, 0);
    m_zero[k] = abs(RR.dp_MFLOW(IN_con[k], IN_var, 0)) + abs(RR.Internal.m_flow_of_dp_fric(IN_con[k], IN_var, 0));
    err[1, k] = max(abs(m_p[k]/m - 1), abs(m_n[k]/m + 1));
    err[2, k] = max(abs(mi_p[k]/m - 1), abs(mi_n[k]/m + 1));
    err[3, k] = max(abs(dmdp_p[k]*ddpdm_p[k] - 1), abs(dmdp_n[k]*ddpdm_n[k] - 1));
    err[4, k] = m_zero[k];
    err[5, k] = max(max(abs(ms_p[k, 1]/m - 1), abs(ms_n[k, 1]/m + 1)),
      max(abs(ms_p[k, 2]/m - 1), abs(ms_n[k, 2]/m + 1)));
    // zero-flow slope: finite for C = 1 (sets 1, 2), zero for 1 < C < 2 (set 5), infinite otherwise
    err[6, k] = if k <= 2 then abs(dmdp_zero[k]/dmdp_laminar[k] - 1) elseif k == 5 then abs(dmdp_zero[k]) else 0;
  end for;
  annotation (experiment(StopTime=7, __Dymola_NumberOfIntervals=700, Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: the functions of <code>TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.LaminarTurbulent_ReynoldsRelation</code>
that give the mass flow rate from the pressure drop must invert those that give the pressure drop from the mass flow
rate, for laminar (C = 1), laminar with a constant loss, turbulent (Blasius, C = 0.25), turbulent with a constant
loss, 1 &lt; C &lt; 2 and a constant loss alone (B = 0), in both flow directions, from Re about 1 to 1e7; at zero
pressure drop the flow must be zero and its slope that of the law. Validated by an exact identity: the reference is
the input flow itself. It checks the inverse functions, not the forward law.</p>
</html>"));
end ReynoldsRelation_RoundTrip;
