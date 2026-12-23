within TRANSFORMTest.Fluid.TraceSubstances;
model AdsorberBeds_DecayChain
  "Both adsorber beds with the chain Te-135, I-135, Xe-135, each substance held for its own time"
  extends TRANSFORM.Icons.Example;
  // Along a bed (x = 0 to 1) the flows n[j] of the substances follow
  //   dn[j]/dx = -a[j]*n[j] + sum(P[j,k]*a[k]*n[k]),  a[j] = lambda[j]*taus[j]
  // with the residence times taus. The decays in the bed are what entered plus what formed minus what left.
  constant SI.DecayConstant lambdas[3]={log(2)/19,log(2)/23760,log(2)/32760} "Te-135, I-135, Xe-135";
  constant SI.Energy E[3]={1000,2000,3000} "Energy per decay";
  constant Real b[2]={0.9,0.7} "Daughters per decay of Te-135 and I-135";
  parameter SI.VolumeFlowRate V_flow=1/He.density_pT(2e5, 373.15) "Volume flow rate at 1 kg/s";
  package He = Modelica.Media.IdealGases.SingleGases.He (extraPropertiesNames={"te135","i135","xe135"});
  package HeSparse = Modelica.Media.IdealGases.SingleGases.He (extraPropertiesNames={"1","2","3","4","5","6","te135",
          "i135","xe135","u235"});

  // First bed: sized by the residence time of xenon, which grows from 5 h to 10 h; iodine stays twice as long
  TRANSFORM.Fluid.TraceComponents.TraceDecayAdsorberBed bed(
    redeclare package Medium = He,
    nV=100,
    lambdas=lambdas,
    parents={{0,0,0},{b[1],0,0},{0,b[2],0}},
    Qs_decay=E,
    K={500,2000,1000},
    iC=3,
    tau_res=18000*(1 + time/1000),
    R=1e5,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    T_a_start=373.15) annotation (Placement(transformation(extent={{-10,30},{10,50}})));
  // Sparse bed: given mass of adsorber; the flow doubles, so the residence times halve
  TRANSFORM.Fluid.TraceComponents.TraceDecayAdsorberBed_sparseMatrix bedSparse(
    redeclare package Medium = HeSparse,
    redeclare record Data_PG = TRANSFORM.Nuclear.ReactorKinetics.Data.PrecursorGroups.precursorGroups_6_TRACEdefault,
    redeclare record Data_ISO = TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix.Data.Isotopes.Isotopes_TeIXeU (
          l_lambdas=b .* lambdas[1:2]),
    nV=100,
    Qs_decay=cat(1, zeros(6), E, {0}),
    K=cat(1, fill(1e3, 6), {1000,2000,4000,1000}),
    use_tau=false,
    mAdsorber=36*V_flow,
    R=1e-3,
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    T_a_start=373.15) annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(
    redeclare package Medium = He,
    m_flow=1,
    T=373.15,
    C={2,1,0.5},
    nPorts=1) annotation (Placement(transformation(extent={{-60,30},{-40,50}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T sourceSparse(
    redeclare package Medium = HeSparse,
    use_m_flow_in=true,
    T=373.15,
    C={3,3,3,3,3,3,2,1,0.5,1},
    nPorts=1) annotation (Placement(transformation(extent={{-60,-50},{-40,-30}})));
  Modelica.Blocks.Sources.Ramp ramp(
    height=1,
    duration=1000,
    offset=1) annotation (Placement(transformation(extent={{-100,-42},{-80,-22}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(
    redeclare package Medium = He,
    p=1e5,
    T=373.15,
    nPorts=1) annotation (Placement(transformation(extent={{60,30},{40,50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sinkSparse(
    redeclare package Medium = HeSparse,
    p=2e5,
    T=373.15,
    nPorts=1) annotation (Placement(transformation(extent={{60,-50},{40,-30}})));

  Real a[3]=lambdas .* {0.5,2,1}*18000*(1 + time/1000) "Decay constant times residence time, first bed";
  Real n[3]=chain({2,1,0.5}, a, b) "Exact outflow of the first bed, 1/s";
  Real aSparse[3]=lambdas .* {1,2,4}*36000/ramp.y "Decay constant times residence time, sparse bed";
  Real nSparse[3]=ramp.y*chain({2,1,0.5}, aSparse, b) "Exact outflow of the sparse bed, 1/s";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=6,
    x={bed.port_b.C_outflow[2],bed.port_b.C_outflow[3],sum(bed.Qs),ramp.y*bedSparse.port_b.C_outflow[8],ramp.y*bedSparse.port_b.C_outflow[9],
        sum(bedSparse.Qs)},
    x_reference={n[2],n[3],heat({2,1,0.5}, n, b, E),nSparse[2],nSparse[3],heat(ramp.y*{2,1,0.5}, nSparse, b, E)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));

protected
  function chain "Outflow of a chain of three after a bed (Bateman)"
    extends Modelica.Icons.Function;
    input Real c[3] "Inflow";
    input Real a[3] "Decay constant times residence time";
    input Real b[2] "Daughters per decay of the first and second substance";
    output Real n[3] "Outflow";
  protected
    Real e[3]=exp(-a);
  algorithm
    n[1] := c[1]*e[1];
    n[2] := c[2]*e[2] + c[1]*b[1]*a[1]*(e[1] - e[2])/(a[2] - a[1]);
    n[3] := c[3]*e[3] + c[2]*b[2]*a[2]*(e[2] - e[3])/(a[3] - a[2]) + c[1]*b[1]*b[2]*a[1]*a[2]*(e[1]/((a[2] - a[1])*(a[3]
       - a[1])) + e[2]/((a[1] - a[2])*(a[3] - a[2])) + e[3]/((a[1] - a[3])*(a[2] - a[3])));
  end chain;

  function heat "Heat of all decays in a bed"
    extends Modelica.Icons.Function;
    input Real c[3] "Inflow";
    input Real n[3] "Outflow";
    input Real b[2] "Daughters per decay of the first and second substance";
    input Real E[3] "Energy per decay";
    output Real Q "Heat";
  protected
    Real d[3] "Decays";
  algorithm
    d[1] := c[1] - n[1];
    d[2] := c[2] + b[1]*d[1] - n[2];
    d[3] := c[3] + b[2]*d[2] - n[3];
    Q := E*d;
  end heat;
equation
  connect(source.ports[1], bed.port_a) annotation (Line(points={{-40,40},{-10,40}}, color={0,127,255}));
  connect(bed.port_b, sink.ports[1]) annotation (Line(points={{10,40},{40,40}}, color={0,127,255}));
  connect(sourceSparse.ports[1], bedSparse.port_a) annotation (Line(points={{-40,-40},{-10,-40}}, color={0,127,255}));
  connect(bedSparse.port_b, sinkSparse.ports[1]) annotation (Line(points={{10,-40},{40,-40}}, color={0,127,255}));
  connect(ramp.y, sourceSparse.m_flow_in) annotation (Line(points={{-79,-32},{-60,-32}}, color={0,0,127}));
  annotation (experiment(StopTime=1000, Interval=10, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test for the decay chains of <code>TRANSFORM.Fluid.TraceComponents.TraceDecayAdsorberBed</code> and
<code>TraceDecayAdsorberBed_sparseMatrix</code>: tellurium-135, iodine-135 and xenon-135 in helium, with a different
adsorption coefficient each. In the first bed the residence time grows; in the second, whose mass of adsorber is given,
the flow doubles. Neutron precursors that enter the second bed must not form iodine or xenon.</p>
<p>x[1], x[2], x[3]: iodine and xenon that leave the first bed, and its decay heat. x[4], x[5], x[6]: the same for the sparse bed.</p>
<p>Status: validated (reference: the Bateman solution along the bed, reached to within 2.5 % with 100 volumes).</p>
</html>"));
end AdsorberBeds_DecayChain;
