within TRANSFORMTest.Fluid.FittingsAndResistances;
model SuddenChange_Turbulent
  "Sudden change of area from laminar to turbulent flow: the pressure loss rises with the flow"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  import TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.Orifices.K_suddenExpansion;
  import TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.Orifices.K_suddenContraction;
  import TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.Orifices.K_suddenExpansion_LaminarAndTransition;
  SI.ReynoldsNumber Re=2000 + 2000*time "Reynolds number of the expansions";
  Real K[3]={K_suddenExpansion({0.3,1}, Re),K_suddenExpansion({0.6,1}, Re),K_suddenContraction({1,0.1}, 3*Re)}
    "Expansion to 1/0.3 and to 1/0.6 of the area, contraction to 0.1 of it";
  // Pressure losses, as K*Re^2, for a row of Reynolds numbers; the area ratio changes during the run
  Real ratio=0.05 + 0.85*time "Area ratio";
  constant Integer n=60;
  Real y_e[n]={K_suddenExpansion({ratio,1}, 2000 + 40*(i - 1))*(2 + 0.04*(i - 1))^2 for i in 1:n} "From 2000 to 4360";
  Real y_c[n]={K_suddenContraction({1,ratio}, 8000 + 80*(i - 1))*(8 + 0.08*(i - 1))^2 for i in 1:n} "From 8000 to 12 720";
  Real y_l[n]={K_suddenExpansion_LaminarAndTransition({ratio,1}, 2000 + 40*(i - 1))*(2 + 0.04*(i - 1))^2 for i in 1:n} "From 2000 to 4360, the part of the expansion for laminar flow";
  Real y_f[n]={K_suddenExpansion({ratio,1}, 2800 + 40*(i - 1), {1,0.5})*(2.8 + 0.04*(i - 1))^2 for i in 1:n} "Expansion with half of the turbulent loss, from 2800 to 5160";
  Real y_g[n]={K_suddenContraction({1,ratio}, 8000 + 80*(i - 1), {1,0.6})*(8 + 0.08*(i - 1))^2 for i in 1:n} "Contraction with 60 % of the turbulent loss, from 8000 to 12 720";
  Real rise=min({min(y_e[2:n] ./ y_e[1:n - 1]),min(y_c[2:n] ./ y_c[1:n - 1]),min(y_l[2:n] ./ y_l[1:n - 1]),min(y_f[2:n] ./ y_f[1:n - 1]),min(y_g[2:n] ./ y_g[1:n - 1])}) "Smallest ratio of two neighbors";
  Real falls=max(0, 1 - rise) "Largest share by which a loss falls while the flow rises";
  parameter SI.Length D=0.02 "Diameter of the narrow side";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source(redeclare package Medium = Medium, use_m_flow_in=true, m_flow_in=0.6*cos(Modelica.Constants.pi*time), T=300, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.FittingsAndResistances.SharpEdgedAdaptor adaptor(redeclare package Medium = Medium, dimensions_ab={D,D/sqrt(0.4)}) "Expansion to 2.5 times the area"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink(redeclare package Medium = Medium, p=1e5, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={K[1],K[2],K[3],falls,adaptor.dp,K_suddenExpansion({0.3,1}, 1.5*Re, {1,0.5}),K_suddenContraction({1,0.1}, 5*Re - 5000, {0.8,0.6})})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(source.ports[1], adaptor.port_a);
  connect(adaptor.port_b, sink.ports[1]);
  annotation (experiment(StopTime=1, Interval=0.005, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of <code>K_suddenExpansion</code>, <code>K_suddenExpansion_LaminarAndTransition</code>, <code>K_suddenContraction</code> and <code>SharpEdgedAdaptor</code> where the flow becomes turbulent.</p>
<p>x[1], x[2]: coefficients of an expansion for area ratios of 0.3 and 0.6 while the Reynolds number rises from 2000 to 4000. x[3]: coefficient of a contraction for a ratio of 0.1 from 6000 to 12 000.
x[4]: largest share by which the pressure loss falls between two neighbors in a row of rising flows, over area ratios from 0.05 to 0.9; it must be zero, else one pressure drop belongs to several flows. <code>K_suddenExpansion_LaminarAndTransition</code> alone and correction factors <code>CFs</code> with a turbulent one below the laminar one are included.
x[6], x[7]: coefficients of the expansion to 1/0.3 with <code>CFs = {1, 0.5}</code> and of the contraction with <code>{0.8, 0.6}</code>, before and after the change to turbulent flow.
x[5]: pressure drop of water from 20 mm to 2.5 times the area, 0.6 kg/s forward (expansion) at the start and backward (contraction) at the end.</p>
<p>Status: validated (reference: the tables and the turbulent equations of Idelchik, calculated outside Modelica; a loss that rises with the flow).</p>
</html>"));
end SuddenChange_Turbulent;
