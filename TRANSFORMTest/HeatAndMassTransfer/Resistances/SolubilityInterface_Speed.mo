within TRANSFORMTest.HeatAndMassTransfer.Resistances;
model SolubilityInterface_Speed "Gas passes through a metal layer and fills or leaves a thin one, with a limited speed at the surface"
  extends TRANSFORM.Icons.Example;
  parameter SI.Temperature T=700 "Temperature of gas and metal";
  parameter Real Kg(unit="mol/(m3.Pa)")=1/(Modelica.Constants.R*T) "Concentration in the gas at 1 Pa";
  parameter Real Ka[2]={Kg,0.002} "Concentration before and behind the layer at 1 Pa: in a gas, in a liquid";
  parameter SI.Area A=0.2 "Area of the layer";
  parameter SI.Length L=5e-4 "Thickness of the layer";
  parameter SI.DiffusionCoefficient D[2]={3e-9,7e-9} "Diffusion coefficients";
  parameter Real Ks[2]={0.06,0.004} "Amount in the metal at 1 Pa: Sieverts' law, law in proportion to the pressure";
  parameter Real ks_in[2]={4e-9,2e-8} "Speed at the surface before the layer, mol/(m2.s.Pa)";
  parameter Real ks_out[2]={1e-9,5e-9} "Speed at the surface behind the layer, mol/(m2.s.Pa)";
  parameter Real nb[2]={2,1} "Exponents";
  SI.Pressure p_in=10^(1 + time) "Partial pressure of each gas before the layer";
  parameter SI.Pressure p_out=3 "Partial pressure of each gas behind the layer";
  // steady flow through a layer
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Mass.Concentration before(nC=2, use_port=true);
  TRANSFORM.HeatAndMassTransfer.Resistances.Mass.SolubilityInterface_finiteRate entry(
    nC=2, nb=nb, surfaceArea=A, ks=ks_in, Ka=Ka, Kb=Ks);
  TRANSFORM.HeatAndMassTransfer.Resistances.Mass.Plane layer(nC=2, L=L, crossArea=A, D_ab=D);
  TRANSFORM.HeatAndMassTransfer.Resistances.Mass.SolubilityInterface_finiteRate exit(
    nC=2, nb=nb, surfaceArea=A, ks=ks_out, Ka=Ka, Kb=Ks);
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Mass.Concentration behind(nC=2, C=p_out*Ka);
  // a thin layer that fills from gas at 400 Pa, and one that empties into a vacuum
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Mass.Concentration gas[2](each nC=1, C={{400*Kg},{0}});
  TRANSFORM.HeatAndMassTransfer.Resistances.Mass.SolubilityInterface_finiteRate surface[2](
    each nC=1, each nb={2}, each surfaceArea=A, each ks={3e-7}, each Ka={Kg}, each Kb={Ks[1]});
  TRANSFORM.HeatAndMassTransfer.Volumes.UnitVolume_wTraceMass thin[2](
    each V=A*1e-4, each d=8000, each cp=500, each nC=1, C_start={{0},{1.5}},
    each energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    each traceDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={log10(entry.port_a.n_flow[1]),log10(entry.port_a.n_flow[2]),thin[1].C[1],thin[2].C[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  before.C_ext = p_in*Ka;
  connect(before.port, entry.port_a);
  connect(entry.port_b, layer.port_a);
  connect(layer.port_b, exit.port_b);
  connect(exit.port_a, behind.port);
  connect(gas.port, surface.port_a);
  connect(surface.port_b, thin.portM);
  annotation (experiment(StopTime=6, Interval=0.05, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Resistances.Mass.SolubilityInterface_finiteRate</code>.</p>
<p>x[1], x[2]: logarithm of the steady flow of two gases through a layer with a different speed at each face, while the pressure before it rises from
10 Pa to 1e7 Pa. The first gas follows Sieverts' law: at first the surfaces set its flow, at the end mostly the layer. The second is dissolved in a liquid, and
its amount in the metal is in proportion to its pressure. x[3], x[4]: concentration in a thin layer that fills from a gas and in one that empties into a vacuum.</p>
<p>Status: validated (reference: the three flows in a row solved for the pressure outside Modelica, resistances in a row, and the hyperbolic tangent and
the fraction that solve the balance of the thin layer).</p>
</html>"));
end SolubilityInterface_Speed;
