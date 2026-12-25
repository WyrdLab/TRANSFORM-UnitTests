within TRANSFORMTest.Fluid.TraceSubstances;
model AdsorberBeds_DecayEnergies "Decay heat of the sparse bed from the energies of its data records"
  extends TRANSFORM.Icons.Example;
  // The residence time is so long that all of a substance decays in one volume: Te-135 (2792 keV) in the first, I-135 (1917 keV) in the second and
  // Xe-135 (568 keV) in the third, together with what enters of it in the first. Precursor group 3 decays in the first too.
  constant SI.Energy keV=1.602176634e-16;
  constant SI.Energy w_PG[2,6]={{0,0,450,0,0,0},{0,0,250,0,0,0}}*keV "Near and far energy per decay of the precursor groups";
  package He = Modelica.Media.IdealGases.SingleGases.He (extraPropertiesNames={"te135","i135","xe135"});
  package HeSparse = Modelica.Media.IdealGases.SingleGases.He (extraPropertiesNames={"1","2","3","4","5","6","te135",
          "i135","xe135","u235"});
  parameter SI.MassFlowRate m_flow=0.7 "Mass flow rate of the gas";
  TRANSFORM.Fluid.TraceComponents.TraceDecayAdsorberBed_sparseMatrix bedSparse(
    redeclare package Medium = HeSparse,
    redeclare record Data_PG = TRANSFORM.Nuclear.ReactorKinetics.Data.PrecursorGroups.precursorGroups_6_TRACEdefault (
          w_near_decay=w_PG[1, :], w_far_decay=w_PG[2, :]),
    redeclare record Data_ISO = TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix.Data.Isotopes.Isotopes_TeIXeU,
    nV=4,
    tau_res=1e7,
    R=1e3,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    T_a_start=373.15) annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  // The same substances without the precursor group, all data given
  TRANSFORM.Fluid.TraceComponents.TraceDecayAdsorberBed bed(
    redeclare package Medium = He,
    nV=4,
    lambdas=bedSparse.data_ISO.lambdas[1:3],
    parents={{0,0,0},{1,0,0},{0,1,0}},
    Qs_decay=bedSparse.data_ISO.w_near_decay[1:3] + bedSparse.data_ISO.w_far_decay[1:3],
    tau_res=1e7,
    R=1e3,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    T_a_start=373.15) annotation (Placement(transformation(extent={{-10,30},{10,50}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T sourceSparse(
    redeclare package Medium = HeSparse,
    m_flow=m_flow,
    T=373.15,
    C={0,0,5e17,0,0,0,4e17,0,1.5e17,0},
    nPorts=1) annotation (Placement(transformation(extent={{-60,-50},{-40,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(
    redeclare package Medium = He,
    m_flow=m_flow,
    T=373.15,
    C={4e17,0,1.5e17},
    nPorts=1) annotation (Placement(transformation(extent={{-60,30},{-40,50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sinkSparse(
    redeclare package Medium = HeSparse,
    p=2e5,
    T=373.15,
    nPorts=1) annotation (Placement(transformation(extent={{60,-50},{40,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(
    redeclare package Medium = He,
    p=2e5,
    T=373.15,
    nPorts=1) annotation (Placement(transformation(extent={{60,30},{40,50}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={bedSparse.Qs[1],bedSparse.Qs[2],bedSparse.Qs[3],sum(bedSparse.Qs) - sum(bed.Qs),
        bedSparse.Ts_adsorber[4] - 373.15,bed.Ts_adsorber[4] - 373.15})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(sourceSparse.ports[1], bedSparse.port_a) annotation (Line(points={{-40,-40},{-10,-40}}, color={0,127,255}));
  connect(bedSparse.port_b, sinkSparse.ports[1]) annotation (Line(points={{10,-40},{40,-40}}, color={0,127,255}));
  connect(source.ports[1], bed.port_a) annotation (Line(points={{-40,40},{-10,40}}, color={0,127,255}));
  connect(bed.port_b, sink.ports[1]) annotation (Line(points={{10,40},{40,40}}, color={0,127,255}));
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the default of <code>Qs_decay</code> in <code>TRANSFORM.Fluid.TraceComponents.TraceDecayAdsorberBed_sparseMatrix</code>: near and far
energy per decay of the data records. Helium carries a precursor group, tellurium-135 and xenon-135 through a bed in steady state; everything decays, so the
heat of each volume follows from the atoms that enter. <code>TraceDecayAdsorberBed</code> gets the same data by hand, without the precursor group.</p>
<p>x[1], x[2], x[3]: decay heat of the first three volumes of the sparse bed. x[4]: decay heat of the sparse bed less that of the other bed, which is the
precursor group. x[5], x[6]: temperature rise of the helium in the sparse and in the other bed.</p>
<p>Status: validated (reference: atoms that enter times the energies per decay of ENDF/B-VIII.0, by hand).</p>
</html>"));
end AdsorberBeds_DecayEnergies;
