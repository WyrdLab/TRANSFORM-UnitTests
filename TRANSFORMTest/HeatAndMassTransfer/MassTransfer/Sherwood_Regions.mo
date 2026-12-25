within TRANSFORMTest.HeatAndMassTransfer.MassTransfer;
model Sherwood_Regions "Mass transfer coefficients in a pipe: laminar, transition and turbulent flow, and given Sherwood numbers"
  extends TRANSFORM.Icons.Example;
  package Water = Modelica.Media.Water.ConstantPropertyLiquidWater "Density 995.586 kg/m3, viscosity 1e-3 Pa.s";
  package MT = TRANSFORM.HeatAndMassTransfer.ClosureRelations.MassTransfer.Models;
  parameter SI.Length D=0.02 "Pipe diameter";
  parameter SI.Length dL[3]={0.5,0.3,0.2} "Segment lengths";
  parameter SI.DiffusionCoefficient Ds_ab[3,2]=fill({2e-9,5e-9}, 3) "Diffusion coefficients of two substances in the water";
  parameter SI.ReynoldsNumber Re0[3]={600,2600,-10000} "Reynolds number at the start, the last one against the flow direction";
  constant SI.Time tau=1 "Time in which the flow doubles";
  constant SI.DynamicViscosity mu=1e-3 "Viscosity of the water";
  SI.MassFlowRate m_flows[3]=Re0*(1 + time/tau)*Modelica.Constants.pi*D*mu/4 "Flow in each segment";
  TRANSFORM.HeatAndMassTransfer.Resistances.Mass.ConvectionMedia regions(n=3, nC=2, redeclare package Medium = Water,
    states=Water.setState_pTX(fill(1e5, 3), fill(300, 3)), Ts_wall=fill(300, 3), m_flows=m_flows, dimensions=fill(D, 3), dlengths=dL,
    redeclare model MassTransferCoeff = MT.Shs_SinglePhase_Overall(Ds_ab=Ds_ab))
    annotation (Placement(transformation(extent={{-10,40},{10,60}})));
  TRANSFORM.HeatAndMassTransfer.Resistances.Mass.ConvectionMedia given(n=3, nC=2, redeclare package Medium = Water,
    states=Water.setState_pTX(fill(1e5, 3), fill(300, 3)), Ts_wall=fill(300, 3), m_flows=m_flows, dimensions=fill(D, 3), dlengths=dL,
    redeclare model MassTransferCoeff = MT.Shs(Ds_ab=Ds_ab, Shs0={{4*i,5*i} for i in 1:3}, use_DefaultDimension=false, dimension0=0.004))
    annotation (Placement(transformation(extent={{-10,-20},{10,0}})));
  TRANSFORM.HeatAndMassTransfer.Resistances.Mass.ConvectionMedia square(n=2, nC=2, redeclare package Medium = Water,
    states=Water.setState_pTX(fill(1e5, 2), fill(300, 2)), Ts_wall=fill(300, 2), m_flows={m_flows[1],-m_flows[3]}, dimensions=fill(D, 2), dlengths={0.5,0.3},
    redeclare model MassTransferCoeff = MT.Shs_SinglePhase_Overall(Ds_ab=Ds_ab[1:2, :])) "As many segments as substances"
    annotation (Placement(transformation(extent={{-10,-80},{10,-60}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Mass.Concentration_multi wall(nPorts=3, nC=2, C=fill({3,1}, 3))
    annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Mass.Concentration_multi fluid(nPorts=3, nC=2, C=fill({1,2}, 3))
    annotation (Placement(transformation(extent={{60,40},{40,60}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={regions.massTransferCoeff.alphasM[1, 1],regions.massTransferCoeff.alphasM[1, 2],
        regions.massTransferCoeff.alphasM[2, 1],regions.massTransferCoeff.alphasM[3, 2],regions.port_a[2].n_flow[2],given.massTransferCoeff.alphasM[2, 2],
        given.port_a[3].n_flow[1],square.massTransferCoeff.alphasM[1, 2],square.massTransferCoeff.alphasM[2, 1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Mass.Concentration_multi wall2(nPorts=2, nC=2, C=fill({3,1}, 2))
    annotation (Placement(transformation(extent={{-60,-80},{-40,-60}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Mass.Concentration_multi fluid2(nPorts=2, nC=2, C=fill({1,2}, 2))
    annotation (Placement(transformation(extent={{60,-80},{40,-60}})));
equation
  connect(wall.port, regions.port_a);
  connect(regions.port_b, fluid.port);
  connect(wall.port, given.port_a);
  connect(given.port_b, fluid.port);
  connect(wall2.port, square.port_a);
  connect(square.port_b, fluid2.port);
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the mass transfer models <code>Shs_SinglePhase_Overall</code> and <code>Shs</code> in <code>ConvectionMedia</code>. Water with
two dissolved substances flows through a pipe of 20 mm with segments of 0.5, 0.3 and 0.2 m. The Reynolds number goes from 600 to 1200 in the first
segment, from 2600 to 5200 in the second and from 10000 to 20000, backwards, in the third. A shorter pipe has only a laminar segment of 0.5 m and a
turbulent one of 0.3 m, as many as substances.</p>
<p>x[1], x[2]: laminar mass transfer coefficient of both substances. x[3]: second segment, from the transition into turbulent flow. x[4]:
turbulent coefficient of the second substance. x[5]: molar flow rate of the second substance from the wall in the second segment, toward the wall. x[6]:
coefficient from a given Sherwood number and a given length of 4 mm. x[7]: molar flow rate with it in the third segment. x[8], x[9]: shorter pipe,
laminar coefficient of the second substance and turbulent coefficient of the first.</p>
<p>Status: validated for laminar and turbulent flow (reference: the Sieder-Tate and Dittus-Boelter equations by hand) and for the given Sherwood numbers;
regression-locked only for the value between them at the start of x[3] and x[5].</p>
</html>"));
end Sherwood_Regions;
