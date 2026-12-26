within TRANSFORMTest.Fluid.TraceSubstances;
model AdsorberBeds_SteadyEnergy "Both adsorber beds with a steady energy balance: humid air in both flow directions, helium at rest"
  extends TRANSFORM.Icons.Example;
  import Modelica.Fluid.Types.Dynamics;
  package Air = Modelica.Media.Air.MoistAir (extraPropertiesNames={"parent","daughter"}) "Air with steam, one independent mass fraction";
  package AirSparse = Modelica.Media.Air.MoistAir (extraPropertiesNames={"1","2","3","4","5","6","te135","i135","xe135","u235"});
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(redeclare package Medium = Air, m_flow=0.03, T=370, X={0.3,0.7}, nPorts=1)
    annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
  TRANSFORM.Fluid.TraceComponents.TraceDecayAdsorberBed bed(
    redeclare package Medium = Air,
    nV=2,
    use_HeatPort=true,
    energyDynamics=Dynamics.SteadyState,
    T_a_start=365) annotation (Placement(transformation(extent={{-10,40},{10,60}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(redeclare package Medium = Air, T=390, nPorts=1)
    annotation (Placement(transformation(extent={{60,40},{40,60}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow_multi heat(nPorts=2, Q_flow={600,300})
    annotation (Placement(transformation(extent={{-40,70},{-20,90}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T sourceSparse(redeclare package Medium = AirSparse, m_flow=-0.025, T=370, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-20},{-40,0}})));
  TRANSFORM.Fluid.TraceComponents.TraceDecayAdsorberBed_sparseMatrix bedSparse(
    redeclare package Medium = AirSparse,
    redeclare record Data_PG = TRANSFORM.Nuclear.ReactorKinetics.Data.PrecursorGroups.precursorGroups_6_TRACEdefault,
    redeclare record Data_ISO = TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix.Data.Isotopes.Isotopes_TeIXeU,
    nV=2,
    use_HeatPort=true,
    energyDynamics=Dynamics.SteadyState,
    T_a_start=365) "Reversed flow" annotation (Placement(transformation(extent={{-10,-20},{10,0}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sinkSparse(redeclare package Medium = AirSparse, T=380, X={0.2,0.8}, nPorts=1)
    annotation (Placement(transformation(extent={{60,-20},{40,0}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow_multi heatSparse(nPorts=2, Q_flow={200,400})
    annotation (Placement(transformation(extent={{-40,10},{-20,30}})));
  package He = Modelica.Media.IdealGases.SingleGases.He (extraPropertiesNames={"parent","daughter"});
  package HeSparse = Modelica.Media.IdealGases.SingleGases.He (extraPropertiesNames={"1","2","3","4","5","6","te135","i135","xe135","u235"});
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T sourceStop(redeclare package Medium = He, use_m_flow_in=true,
    m_flow_in=max(0, 0.02 - 0.1*time) + max(0, 0.1*time - 0.06), T=360, nPorts=1) "At rest from 0.2 to 0.6 s"
    annotation (Placement(transformation(extent={{-60,-60},{-40,-40}})));
  TRANSFORM.Fluid.TraceComponents.TraceDecayAdsorberBed bedStop(
    redeclare package Medium = He,
    nV=2,
    energyDynamics=Dynamics.SteadyState,
    T_a_start=340,
    T_b_start=350) annotation (Placement(transformation(extent={{-10,-60},{10,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sinkStop(redeclare package Medium = He, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{60,-60},{40,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T sourceRest(redeclare package Medium = HeSparse, m_flow=0, T=360, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-100},{-40,-80}})));
  TRANSFORM.Fluid.TraceComponents.TraceDecayAdsorberBed_sparseMatrix bedRest(
    redeclare package Medium = HeSparse,
    redeclare record Data_PG = TRANSFORM.Nuclear.ReactorKinetics.Data.PrecursorGroups.precursorGroups_6_TRACEdefault,
    redeclare record Data_ISO = TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix.Data.Isotopes.Isotopes_TeIXeU,
    nV=2,
    energyDynamics=Dynamics.SteadyState,
    T_a_start=330,
    T_b_start=345) "No flow" annotation (Placement(transformation(extent={{-10,-100},{10,-80}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sinkRest(redeclare package Medium = HeSparse, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{60,-100},{40,-80}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={bed.Ts_adsorber[2],bedSparse.Ts_adsorber[1],bedStop.Ts_adsorber[1],bedRest.Ts_adsorber[2],
        bed.port_b.h_outflow - inStream(bed.port_a.h_outflow),bedSparse.port_a.h_outflow - inStream(bedSparse.port_b.h_outflow)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source.ports[1], bed.port_a) annotation (Line(points={{-40,50},{-7,50}}, color={0,127,255}));
  connect(bed.port_b, sink.ports[1]) annotation (Line(points={{7,50},{40,50}}, color={0,127,255}));
  connect(heat.port, bed.heatPorts) annotation (Line(points={{-20,80},{0,80},{0,57}}, color={191,0,0}));
  connect(sourceSparse.ports[1], bedSparse.port_a) annotation (Line(points={{-40,-10},{-7,-10}}, color={0,127,255}));
  connect(bedSparse.port_b, sinkSparse.ports[1]) annotation (Line(points={{7,-10},{40,-10}}, color={0,127,255}));
  connect(heatSparse.port, bedSparse.heatPorts) annotation (Line(points={{-20,20},{0,20},{0,-3}}, color={191,0,0}));
  connect(sourceStop.ports[1], bedStop.port_a) annotation (Line(points={{-40,-50},{-7,-50}}, color={0,127,255}));
  connect(bedStop.port_b, sinkStop.ports[1]) annotation (Line(points={{7,-50},{40,-50}}, color={0,127,255}));
  connect(sourceRest.ports[1], bedRest.port_a) annotation (Line(points={{-40,-90},{-7,-90}}, color={0,127,255}));
  connect(bedRest.port_b, sinkRest.ports[1]) annotation (Line(points={{7,-90},{40,-90}}, color={0,127,255}));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test of <code>TraceDecayAdsorberBed</code> and <code>TraceDecayAdsorberBed_sparseMatrix</code> with <code>energyDynamics=SteadyState</code>.</p>
<p>x[1]: temperature behind the first bed, through which 0.03 kg/s of humid air with 0.3 kg/kg of water at 370 K flow; the heat port gives 900 W.
x[2]: temperature behind the second bed, through which 0.025 kg/s with 0.2 kg/kg of water at 380 K flow backwards; the heat port gives 600 W.
x[3]: first volume of a bed with the start temperature 340 K, into which helium of 360 K flows, but not from 0.2 to 0.6 s.
x[4]: second volume of a sparse bed without flow, with the start temperature 345 K.
x[5], x[6]: enthalpy (J/kg) that leaves the beds of x[1] and x[2] above that of the inflow, the heat divided by the flow.</p>
<p>Status: validated (reference: heat balance with the enthalpies of dry air and of steam at low pressure, IAPWS-95 and the IAPWS formulation of humid air).</p>
</html>"));
end AdsorberBeds_SteadyEnergy;
