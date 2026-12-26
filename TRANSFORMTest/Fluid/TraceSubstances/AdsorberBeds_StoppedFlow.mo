within TRANSFORMTest.Fluid.TraceSubstances;
model AdsorberBeds_StoppedFlow
  "Both adsorber beds while the flow stops and starts again, and a separator without port_sepFluid"
  extends TRANSFORM.Icons.Example;
  package He = Modelica.Media.IdealGases.SingleGases.He (extraPropertiesNames={"parent","daughter"});
  package HeSparse = Modelica.Media.IdealGases.SingleGases.He (extraPropertiesNames={"1","2","3","4","5","6","te135","i135","xe135","u235"});
  constant SI.DecayConstant lambdas[2]={2e-4,3e-5};
  SI.MassFlowRate m_flow=max(0, max(0.03 - 0.1*time, 0.05*time - 0.03)) "Zero from 0.3 to 0.6 s";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(redeclare package Medium = He, use_m_flow_in=true, m_flow_in=m_flow, T=350, C={2,1}, nPorts=1)
    annotation (Placement(transformation(extent={{-60,20},{-40,40}})));
  TRANSFORM.Fluid.TraceComponents.TraceDecayAdsorberBed bed(
    redeclare package Medium = He,
    nV=2,
    lambdas=lambdas,
    parents={{0,0},{0.8,0}},
    K={0.4,0.7},
    mAdsorber=300,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    T_a_start=350) annotation (Placement(transformation(extent={{-10,20},{10,40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(redeclare package Medium = He, p=2e5, T=350, nPorts=1)
    annotation (Placement(transformation(extent={{60,20},{40,40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T sourceSparse(redeclare package Medium = HeSparse, use_m_flow_in=true, m_flow_in=m_flow, T=350, C={0,0,0,0,0,0,0,3,1.5,0}, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-20},{-40,0}})));
  TRANSFORM.Fluid.TraceComponents.TraceDecayAdsorberBed_sparseMatrix bedSparse(
    redeclare package Medium = HeSparse,
    redeclare record Data_PG = TRANSFORM.Nuclear.ReactorKinetics.Data.PrecursorGroups.precursorGroups_6_TRACEdefault,
    redeclare record Data_ISO = TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix.Data.Isotopes.Isotopes_TeIXeU,
    nV=1,
    K=fill(0.5, 10),
    mAdsorber=500,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    T_a_start=350) annotation (Placement(transformation(extent={{-10,-20},{10,0}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sinkSparse(redeclare package Medium = HeSparse, p=2e5, T=350, nPorts=1)
    annotation (Placement(transformation(extent={{60,-20},{40,0}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T gas(redeclare package Medium = He, m_flow=0.4, T=350, C={2,1}, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-60},{-40,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T carrier(redeclare package Medium = He, m_flow=0.1, T=350, C={0.5,0}, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-90},{-40,-70}})));
  TRANSFORM.Fluid.TraceComponents.TraceSeparator separator(
    redeclare package Medium = He,
    redeclare package Medium_carrier = He,
    use_port_sepFluid=false,
    iSep={2,1},
    eta={0.25,0.6}) annotation (Placement(transformation(extent={{-10,-80},{10,-60}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT out[2](redeclare each package Medium = He, each p=2e5, each T=350, each nPorts=1)
    annotation (Placement(transformation(extent={{60,-80},{40,-60}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={m_flow*bed.port_b.C_outflow[1],m_flow*bed.port_b.C_outflow[2],m_flow*bedSparse.port_b.C_outflow[8],m_flow*bedSparse.port_b.C_outflow[9],
        separator.port_b.C_outflow[1],separator.port_b_carrier.C_outflow[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source.ports[1], bed.port_a);
  connect(bed.port_b, sink.ports[1]);
  connect(sourceSparse.ports[1], bedSparse.port_a);
  connect(bedSparse.port_b, sinkSparse.ports[1]);
  connect(gas.ports[1], separator.port_a);
  connect(separator.port_b, out[1].ports[1]);
  connect(carrier.ports[1], separator.port_a_carrier);
  connect(separator.port_b_carrier, out[2].ports[1]);
  annotation (experiment(StopTime=1, Interval=0.005, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of <code>TraceDecayAdsorberBed</code> and <code>TraceDecayAdsorberBed_sparseMatrix</code> while the flow of helium falls from 0.03 kg/s to zero, rests from 0.3 to 0.6 s and rises to 0.02 kg/s, and of a <code>TraceSeparator</code> with <code>use_port_sepFluid = false</code>.</p>
<p>x[1], x[2]: flow of a parent and its daughter behind the first bed. x[3], x[4]: flow of iodine-135 and xenon-135 behind the second bed. x[5]: concentration of the first substance behind the separator, which removes 60 % of it.
x[6]: the first substance of the carrier behind the separator, to which 25 % of the second one goes.</p>
<p>Status: validated (reference: decay during the residence time K*m/V, and a balance of the substances, by hand).</p>
</html>"));
end AdsorberBeds_StoppedFlow;
