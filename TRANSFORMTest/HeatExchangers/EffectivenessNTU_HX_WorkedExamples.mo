within TRANSFORMTest.HeatExchangers;
model EffectivenessNTU_HX_WorkedExamples "Three textbook exchangers with a known area, in counter, shell and tube, and cross flow"
  extends TRANSFORM.Icons.Example;
  package Relations = TRANSFORM.HeatExchangers.ClosureRelations.Models.EffectivenessNTU_Relations;
  package Liquid = Modelica.Media.Water.ConstantPropertyLiquidWater (T_max=600) "Fluid of constant heat capacity";
  model Exchanger "Exchanger between two inlets and two outlets"
    parameter SI.MassFlowRate m_flow_1 "Flow of side 1";
    parameter SI.MassFlowRate m_flow_2 "Flow of side 2";
    parameter SI.Temperature T_1 "Inlet of side 1";
    parameter SI.Temperature T_2 "Inlet of side 2";
    replaceable package Medium_1 = Liquid constrainedby Modelica.Media.Interfaces.PartialMedium;
    replaceable package Medium_2 = Liquid constrainedby Modelica.Media.Interfaces.PartialMedium;
    replaceable model EffectivenessNTU = Relations.ConcentricTube (counterflow=true) constrainedby Relations.PartialEffectivenessNTU;
    TRANSFORM.HeatExchangers.EffectivenessNTU_HX hx(
      redeclare package Medium_1 = Medium_1,
      redeclare package Medium_2 = Medium_2,
      redeclare model EffectivenessNTU = EffectivenessNTU);
    TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T in_1(redeclare package Medium = Medium_1, m_flow=m_flow_1, T=T_1, nPorts=1);
    TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T in_2(redeclare package Medium = Medium_2, m_flow=m_flow_2, T=T_2, nPorts=1);
    TRANSFORM.Fluid.BoundaryConditions.Boundary_pT out_1(redeclare package Medium = Medium_1, p=2e5, T=T_1, nPorts=1);
    TRANSFORM.Fluid.BoundaryConditions.Boundary_pT out_2(redeclare package Medium = Medium_2, p=1e5, T=T_2, nPorts=1);
  equation
    connect(in_1.ports[1], hx.port_a1);
    connect(hx.port_b1, out_1.ports[1]);
    connect(in_2.ports[1], hx.port_a2);
    connect(hx.port_b2, out_2.ports[1]);
  end Exchanger;
  Exchanger doublePipe(
    m_flow_1=2,
    m_flow_2=1.2,
    T_1=433.15,
    T_2=293.15,
    redeclare package Medium_1 = Liquid (cp_const=4310, cv_const=4310),
    redeclare package Medium_2 = Liquid (cp_const=4180, cv_const=4180),
    hx(U=640, surfaceArea=Modelica.Constants.pi*0.015*108)) "Geothermal water heats water in a double pipe, counter flow";
  Exchanger multipass(
    m_flow_1=0.2,
    m_flow_2=0.3,
    T_1=293.15,
    T_2=423.15,
    redeclare package Medium_1 = Liquid (cp_const=4180, cv_const=4180),
    redeclare package Medium_2 = Liquid (cp_const=2130, cv_const=2130),
    redeclare model EffectivenessNTU = Relations.ShellAndTube,
    hx(U=310, surfaceArea=Modelica.Constants.pi*0.014*5*8)) "Water cools oil in one shell pass, side 2 is the hot side";
  Exchanger finned(
    m_flow_1=1.5,
    m_flow_2=1,
    T_1=523.15,
    T_2=308.15,
    redeclare package Medium_1 = Liquid (cp_const=1000, cv_const=1000),
    redeclare package Medium_2 = Liquid (cp_const=4197, cv_const=4197),
    redeclare model EffectivenessNTU = Relations.Crossflow,
    hx(UA=4000)) "Exhaust gas heats water in finned tubes, cross flow with both streams unmixed";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={doublePipe.hx.Q_flow,doublePipe.hx.T_out_2,multipass.hx.T_out_1,multipass.hx.T_out_2,
        finned.hx.Q_flow,finned.hx.T_out_1})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>EffectivenessNTU_HX</code> with textbook exchangers of known area. The values do not change in time.</p>
<p>x[1], x[2]: heat flow rate and outlet temperature of the cold water of a double pipe exchanger in counter flow [Cengel, Example 11-8; the book gives the 108 m of tube
for an outlet at 80 &deg;C]. x[3], x[4]: outlet temperatures of the water and of the oil of an exchanger with one shell pass and eight tube passes [Cengel, Example 11-9; the book reads an
effectiveness of 0.47 from a chart and finds 66.7 and 88.9 &deg;C]. The relation is that of two tube passes, which is used for every even number; the temperature equations with
eight passes give a water outlet that is 0.02 K lower and an oil outlet that is 0.03 K higher. x[5], x[6]: heat flow rate and outlet temperature of the gas in a cross flow exchanger with the data of [Incropera, Example 11.4].</p>
<p>Status: validated (reference: x[1] to x[4] the temperature equations of the streams along the exchanger, solved outside Modelica, for x[3] and x[4] with two tube passes; x[5] and x[6] the formula of the book for both
streams unmixed, which is within 1.1 % of the temperature field of the two streams, calculated outside Modelica).</p>
<h4>References</h4>
<p>[Cengel] Cengel, Y. A. <i>Heat and Mass Transfer: A Practical Approach</i>, chapter 11.</p>
<p>[Incropera] Incropera, F. P. and DeWitt, D. P. <i>Fundamentals of Heat and Mass Transfer</i>, 6th edition, 2007, chapter 11.</p>
</html>"));
end EffectivenessNTU_HX_WorkedExamples;
