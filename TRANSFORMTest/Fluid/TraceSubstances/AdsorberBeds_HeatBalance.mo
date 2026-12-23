within TRANSFORMTest.Fluid.TraceSubstances;
model AdsorberBeds_HeatBalance "Both adsorber beds in steady state with water, a heat port and a pressure drop"
  extends TRANSFORM.Icons.Example;
  // Steady state: m_flow*(h_out - h_in) = heat of the heat port + decay heat. The bed is a resistance, so no other work or heat enters.
  package Water = Modelica.Media.Water.StandardWater (extraPropertiesNames={"te135"});
  package WaterSparse = Modelica.Media.Water.StandardWater (extraPropertiesNames={"1","2","3","4","5","6","te135","i135",
          "xe135","u235"});
  parameter SI.MassFlowRate m_flow=2 "Mass flow rate";
  parameter SI.Energy E=5e3 "Energy per decay of te135; all of it decays in the beds";
  TRANSFORM.Fluid.TraceComponents.TraceDecayAdsorberBed bed(
    redeclare package Medium = Water,
    nV=2,
    lambdas={1},
    Qs_decay={E},
    tau_res=3600,
    R=1e6,
    use_HeatPort=true,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    T_a_start=550) annotation (Placement(transformation(extent={{-10,30},{10,50}})));
  TRANSFORM.Fluid.TraceComponents.TraceDecayAdsorberBed_sparseMatrix bedSparse(
    redeclare package Medium = WaterSparse,
    redeclare record Data_PG = TRANSFORM.Nuclear.ReactorKinetics.Data.PrecursorGroups.precursorGroups_6_TRACEdefault,
    redeclare record Data_ISO = TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix.Data.Isotopes.Isotopes_TeIXeU,
    nV=2,
    Qs_decay={0,0,0,0,0,0,E,0,0,0},
    tau_res=3600,
    R=1e6,
    use_HeatPort=true,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    T_a_start=550) annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(
    redeclare package Medium = Water,
    m_flow=m_flow,
    T=550,
    C={5},
    nPorts=1) annotation (Placement(transformation(extent={{-60,30},{-40,50}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T sourceSparse(
    redeclare package Medium = WaterSparse,
    m_flow=m_flow,
    T=550,
    C={0,0,0,0,0,0,5,0,0,0},
    nPorts=1) annotation (Placement(transformation(extent={{-60,-50},{-40,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(
    redeclare package Medium = Water,
    p=130e5,
    T=550,
    nPorts=1) annotation (Placement(transformation(extent={{60,30},{40,50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sinkSparse(
    redeclare package Medium = WaterSparse,
    p=130e5,
    T=550,
    nPorts=1) annotation (Placement(transformation(extent={{60,-50},{40,-30}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow_multi heat(nPorts=2, use_port=true)
    annotation (Placement(transformation(extent={{-40,60},{-20,80}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow_multi heatSparse(nPorts=2, use_port=true)
    annotation (Placement(transformation(extent={{-40,-20},{-20,0}})));
  Modelica.Blocks.Sources.Ramp ramp[2](
    height=-2e5*{1,2}/3,
    each duration=100,
    offset=1e5*{1,2}/3) "Heat of the heat port of each volume, from heating to cooling"
    annotation (Placement(transformation(extent={{-100,20},{-80,40}})));
  SI.HeatFlowRate Q=sum(ramp.y) "Heat of a bed's heat port";
  SI.SpecificEnthalpy dh_ref=(Q + 5*m_flow*E)/m_flow "Enthalpy rise of the bed";
  SI.SpecificEnthalpy h_in=Water.specificEnthalpy_pT(130e5 + 1e6*m_flow, 550);
  SI.Temperature T_ref[2]={Water.temperature_ph(130e5 + 0.75*1e6*m_flow, h_in + (ramp[1].y + 5*m_flow*E)/m_flow),
      Water.temperature_ph(130e5 + 0.25*1e6*m_flow, h_in + dh_ref)} "Temperatures of the volumes; the decay heat is in the first";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=6,
    x={bed.port_b.h_outflow - inStream(bed.port_a.h_outflow),bedSparse.port_b.h_outflow - inStream(bedSparse.port_a.h_outflow),
        bed.Ts_adsorber[2],bedSparse.Ts_adsorber[2],bed.Ts_adsorber[1],bedSparse.Ts_adsorber[1]},
    x_reference={dh_ref,dh_ref,T_ref[2],T_ref[2],T_ref[1],T_ref[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(ramp.y, heat.Q_flow_ext) annotation (Line(points={{-79,30},{-70,30},{-70,70},{-34,70}}, color={0,0,127}));
  connect(ramp.y, heatSparse.Q_flow_ext) annotation (Line(points={{-79,30},{-70,30},{-70,-10},{-34,-10}}, color={0,0,127}));
  connect(source.ports[1], bed.port_a) annotation (Line(points={{-40,40},{-10,40}}, color={0,127,255}));
  connect(bed.port_b, sink.ports[1]) annotation (Line(points={{10,40},{40,40}}, color={0,127,255}));
  connect(sourceSparse.ports[1], bedSparse.port_a) annotation (Line(points={{-40,-40},{-10,-40}}, color={0,127,255}));
  connect(bedSparse.port_b, sinkSparse.ports[1]) annotation (Line(points={{10,-40},{40,-40}}, color={0,127,255}));
  connect(heat.port, bed.heatPorts) annotation (Line(points={{-20,70},{0,70},{0,45}}, color={191,0,0}));
  connect(heatSparse.port, bedSparse.heatPorts) annotation (Line(points={{-20,-10},{0,-10},{0,-35}}, color={191,0,0}));
  annotation (experiment(StopTime=100, Interval=1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test for the heat balance of <code>TRANSFORM.Fluid.TraceComponents.TraceDecayAdsorberBed</code> and
<code>TraceDecayAdsorberBed_sparseMatrix</code> with <code>energyDynamics = SteadyState</code>: water with a pressure drop of 20 bar,
decay heat, and a heat port that goes from heating to cooling.</p>
<p>x[1], x[2]: rise of the specific enthalpy from inlet to outlet of the first and the sparse bed. x[3], x[4]: temperature of their
second volume. x[5], x[6]: of their first volume, where all of the decay heat is released.</p>
<p>Status: validated (reference: the heat balance of the whole bed).</p>
</html>"));
end AdsorberBeds_HeatBalance;
