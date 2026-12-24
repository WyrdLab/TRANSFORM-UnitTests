within TRANSFORMTest.HeatExchangers;
model EffectivenessNTU_HX_RestAndReversal "Effectiveness-NTU exchanger with streams that stop and reverse, equal inlet temperatures, and a fluid that evaporates"
  extends TRANSFORM.Icons.Example;
  package Relations = TRANSFORM.HeatExchangers.ClosureRelations.Models.EffectivenessNTU_Relations;
  package Oil = Modelica.Media.Water.ConstantPropertyLiquidWater (mediumName="Oil, constant cp", cp_const=2100, cv_const=2100, T_max=600);
  package Water = Modelica.Media.Water.ConstantPropertyLiquidWater (mediumName="Water, constant cp", cp_const=4200, cv_const=4200, T_max=600);
  parameter SI.Time t_ref=1 "Unit of time";
  Real s=1 - time/t_ref "Goes from 1 through 0 to -1";
  model Exchanger "Exchanger without the source of side 2"
    input SI.MassFlowRate m_flow_1=0.2 "Flow of the oil";
    input SI.Temperature T_a1=380 "Oil that arrives at port_a1";
    parameter SI.Temperature T_b1=360 "Oil that arrives at port_b1";
    parameter SI.Temperature T_b2=310 "Water that arrives at port_b2";
    replaceable package Medium_2 = Water constrainedby Modelica.Media.Interfaces.PartialMedium;
    replaceable model EffectivenessNTU = Relations.ConcentricTube (counterflow=true) constrainedby Relations.PartialEffectivenessNTU;
    TRANSFORM.HeatExchangers.EffectivenessNTU_HX hx(
      redeclare package Medium_1 = Oil,
      redeclare package Medium_2 = Medium_2,
      redeclare model EffectivenessNTU = EffectivenessNTU,
      UA=400);
    TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T a_1(redeclare package Medium = Oil, use_m_flow_in=true, use_T_in=true, nPorts=1);
    TRANSFORM.Fluid.BoundaryConditions.Boundary_pT b_1(redeclare package Medium = Oil, p=1e5, T=T_b1, nPorts=1);
    TRANSFORM.Fluid.BoundaryConditions.Boundary_pT b_2(redeclare package Medium = Medium_2, p=1e5, T=T_b2, nPorts=1);
  equation
    a_1.m_flow_in = m_flow_1;
    a_1.T_in = T_a1;
    connect(a_1.ports[1], hx.port_a1);
    connect(hx.port_b1, b_1.ports[1]);
    connect(hx.port_b2, b_2.ports[1]);
  end Exchanger;
  model Exchanger_T "Exchanger whose water source has a given temperature"
    extends Exchanger;
    input SI.MassFlowRate m_flow_2=0.15 "Flow of the water";
    input SI.Temperature T_a2=300 "Water that arrives at port_a2";
    TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T a_2(redeclare package Medium = Medium_2, use_m_flow_in=true, use_T_in=true, nPorts=1);
  equation
    a_2.m_flow_in = m_flow_2;
    a_2.T_in = T_a2;
    connect(a_2.ports[1], hx.port_a2);
  end Exchanger_T;
  model Evaporator "Exchanger that takes in wet steam of 1 bar"
    extends Exchanger(redeclare package Medium_2 = Modelica.Media.Water.StandardWater, hx(cp_2=1e10));
    TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h a_2(redeclare package Medium = Medium_2, m_flow=0.02, h=6e5, nPorts=1) "Quality 0.08";
  equation
    connect(a_2.ports[1], hx.port_a2);
  end Evaporator;
  Exchanger_T counter(m_flow_1=0.2*s) "Counter flow, the oil stops and reverses";
  Exchanger_T hot2(m_flow_1=0.25, m_flow_2=0.12*s, T_a1=290, T_a2=375, T_b2=350, hx(UA=500)) "Counter flow, the water is the hot side, stops and reverses";
  Exchanger_T both(m_flow_1=-0.2, m_flow_2=-0.2 + 0.1*s, hx(UA=450)) "Counter flow, both streams reversed";
  Exchanger_T parallel(m_flow_1=0.2*s, redeclare model EffectivenessNTU = Relations.ConcentricTube (counterflow=false), hx(UA=300)) "Parallel flow, the oil stops and reverses";
  Exchanger_T shell(m_flow_1=0.2*(max(s, 0) + min(s + 0.1, 0)), redeclare model EffectivenessNTU = Relations.ShellAndTube) "One shell pass, the oil stops, rests for 0.1 s and reverses";
  Exchanger_T equalInlets(T_a1=350, T_a2=355 - 20*s, hx(UA=700)) "Counter flow, the water at the inlet becomes hotter than the oil";
  Evaporator evaporator(T_a1=420, T_b2=350, hx(UA=400 - 100*s)) "Counter flow, wet steam at 1 bar evaporates further";
  SI.Temperature T_oil=Oil.temperature_phX(1e5, if counter.hx.m_flow_1 >= 0 then counter.hx.port_b1.h_outflow else counter.hx.port_a1.h_outflow, Oil.X_default) "Oil that leaves counter, from the enthalpy at its port";
  SI.Temperature T_water=Water.temperature_phX(1e5, if hot2.hx.m_flow_2 >= 0 then hot2.hx.port_b2.h_outflow else hot2.hx.port_a2.h_outflow, Water.X_default) "Water that leaves hot2, from the enthalpy at its port";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={counter.hx.Q_flow,T_oil,hot2.hx.Q_flow,T_water,both.hx.Q_flow,parallel.hx.Q_flow,
        shell.hx.Q_flow,equalInlets.hx.Q_flow,evaporator.hx.Q_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=2, Interval=0.02, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>EffectivenessNTU_HX</code> at rest, in reversed flow, at equal inlet temperatures and with a fluid that evaporates. The flows that change pass zero at 1 s.
The fluid that arrives has another temperature at port b than at port a.</p>
<p>x[1], x[2]: heat flow rate and outlet temperature of the oil in counter flow, which becomes parallel flow when the oil reverses; the temperature is that of the enthalpy at the port where the oil leaves. x[3], x[4]: the same for the water as the hot side,
which stops and reverses. x[5]: heat flow rate with both streams reversed, still counter flow. x[6]: heat flow rate in parallel flow, which becomes counter flow. x[7]: with one shell pass,
for which the direction makes no difference; here the oil rests until 1.1 s. x[8]: heat flow rate with inlets of which first the oil and then the water is the hotter one. x[9]: heat flow rate into wet steam at 1 bar.</p>
<p>Status: validated (reference: x[1] to x[8] the temperature equations of the streams along the exchanger in the actual direction, solved outside Modelica; x[9] the exponential approach of the
oil to the saturation temperature of 372.756 K).</p>
</html>"));
end EffectivenessNTU_HX_RestAndReversal;
