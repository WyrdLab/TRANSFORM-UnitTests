within TRANSFORMTest.Experiments;
model RodBundle_SteamCooling_WallProperties "Rod bundle cooled by steam: heat transfer with the steam properties at the rod, and radiation to the steam (NUREG/CR-2456)"
  extends RodBundle_SteamCooling;
  Rods rods_I(p=test_I.p, m_flow=test_I.m_flow, z=test_I.z, Ts_vapor=test_I.Ts_vapor, q_rods=test_I.q_rods, x=x) "Test 3.09.10I" annotation (Placement(transformation(extent={{-70,50},{-50,70}})));
  Rods rods_J(p=test_J.p, m_flow=test_J.m_flow, z=test_J.z, Ts_vapor=test_J.Ts_vapor, q_rods=test_J.q_rods, x=x) "Test 3.09.10J" annotation (Placement(transformation(extent={{-10,50},{10,70}})));
  Rods rods_K(p=test_K.p, m_flow=test_K.m_flow, z=test_K.z, Ts_vapor=test_K.Ts_vapor, q_rods=test_K.q_rods, x=x) "Test 3.09.10K" annotation (Placement(transformation(extent={{50,50},{70,70}})));
  Rods rods_L(p=test_L.p, m_flow=test_L.m_flow, z=test_L.z, Ts_vapor=test_L.Ts_vapor, q_rods=test_L.q_rods, x=x) "Test 3.09.10L" annotation (Placement(transformation(extent={{-70,-10},{-50,10}})));
  Rods rods_M(p=test_M.p, m_flow=test_M.m_flow, z=test_M.z, Ts_vapor=test_M.Ts_vapor, q_rods=test_M.q_rods, x=x) "Test 3.09.10M" annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  Rods rods_N(p=test_N.p, m_flow=test_N.m_flow, z=test_N.z, Ts_vapor=test_N.Ts_vapor, q_rods=test_N.q_rods, x=x) "Test 3.09.10N" annotation (Placement(transformation(extent={{50,-10},{70,10}})));
protected
  model Rods "Rods at the measured levels, with the steam temperature of the report"
    replaceable package Medium = Modelica.Media.Water.StandardWater constrainedby Modelica.Media.Interfaces.PartialTwoPhaseMedium;
    parameter SI.Pressure p "Pressure";
    parameter SI.MassFlowRate m_flow "Steam flow";
    parameter SI.Length z[:] "Levels";
    parameter SI.Temperature Ts_vapor[size(z, 1)] "Steam temperature";
    parameter SI.HeatFlux q_rods[size(z, 1)] "Heat flux of the rods";
    parameter SI.Emissivity epsilon=0.35 "Gives the radiation that the report calculates for these tests, to the steam and to the unheated rods";
    parameter SI.Area A=0.183960/29.7614 "Flow area";
    parameter SI.Length D_h=0.0123 "Hydraulic diameter";
    input Real x "Place along the dry part, 0 to 1";
    final parameter Integer n=size(z, 1) "Number of levels";
    Medium.ThermodynamicState states[n]={Medium.setState_pT(p, Ts_vapor[i]) for i in 1:n} "Steam between the rods";
    Medium.ThermodynamicState walls[n]={Medium.setState_pT(p, min(1073, skin[i].T)) for i in 1:n} "Steam at the rod; the properties end at 1073 K";
    SI.ReynoldsNumber Res_w[n]={m_flow/A*D_h/Medium.dynamicViscosity(walls[i])*Medium.density(walls[i])/Medium.density(states[i]) for i in 1:n} "Reynolds number with the properties at the rod";
    SI.NusseltNumber Nus_w[n,1]={{0.021*Res_w[i]^0.8*Medium.prandtlNumber(walls[i])^0.4} for i in 1:n} "Nusselt number with the properties at the rod";
    TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Nus_SinglePhase_2Region heatTransfer(
      redeclare package Medium = Medium, nHT=n, nSurfaces=1, states=states, vs={m_flow/A/Medium.density(states[i]) for i in 1:n}, dimensions=fill(D_h, n), crossAreas=fill(A, n), dlengths=fill(1, n), roughnesses=fill(1e-6, n), surfaceAreas=fill(1, n, 1), Ts_start=Ts_vapor,
      Nus_turb=Nus_w, Nus_lam=Nus_w, lambda={{Medium.thermalConductivity(walls[i])} for i in 1:n}, use_RadHT=true, epsilon=epsilon) "One square meter of rod at each level";
    Modelica.Thermal.HeatTransfer.Sources.FixedHeatFlow heat[n](Q_flow=q_rods) "Measured heat flux";
    Modelica.Thermal.HeatTransfer.Components.HeatCapacitor skin[n](each C=1000, T(start=Ts_vapor, each fixed=true)) "Rod surface: starts at the steam temperature and is steady long before 500 s";
    SI.Temperature T_rod=Modelica.Math.Vectors.interpolate(z, skin.T, z[1] + x*(z[end] - z[1])) "Surface temperature of a rod";
  equation
    connect(heat.port, skin.port);
    connect(skin.port, heatTransfer.heatPorts[:, 1]);
  end Rods;
  annotation (experiment(StopTime=1000, Interval=1, Tolerance=1e-6), Documentation(info="<html>
<p>The six steady states of <code>RodBundle_SteamCooling</code> with the formula of the report: the properties of the steam are taken at the temperature of the rod, and radiation to the steam is added.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>To use the formula in <code>Nus_SinglePhase_2Region</code>, set the Nusselt numbers <b>and</b> the conductivity <code>lambda</code> with the properties at the rod.</li>
<li>The report recommends the formula for Reynolds numbers <code>Res_w</code> from 2000 to 10000. Tests K and N are below.</li>
</ul>
</html>"));
end RodBundle_SteamCooling_WallProperties;
