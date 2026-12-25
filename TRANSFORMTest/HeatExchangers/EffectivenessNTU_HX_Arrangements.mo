within TRANSFORMTest.HeatExchangers;
model EffectivenessNTU_HX_Arrangements "Every flow arrangement of the effectiveness-NTU exchanger while the larger heat capacity rate changes sides"
  extends TRANSFORM.Icons.Example;
  package Relations = TRANSFORM.HeatExchangers.ClosureRelations.Models.EffectivenessNTU_Relations;
  package Oil = Modelica.Media.Water.ConstantPropertyLiquidWater (mediumName="Oil, constant cp", cp_const=2100, cv_const=2100);
  package Water = Modelica.Media.Water.ConstantPropertyLiquidWater (mediumName="Water, constant cp", cp_const=4200, cv_const=4200);
  parameter SI.Time t_end=1 "Length of the run";
  model Exchanger "Exchanger between two inlets and two outlets"
    parameter SI.MassFlowRate m_flow_1=0.5 "Flow of the oil";
    parameter SI.Temperature T_1=370 "Inlet of the oil";
    parameter SI.Temperature T_2=300 "Inlet of the water";
    input Real s "Goes from 0 to 1";
    replaceable model EffectivenessNTU = Relations.ConcentricTube (counterflow=true) constrainedby Relations.PartialEffectivenessNTU;
    TRANSFORM.HeatExchangers.EffectivenessNTU_HX hx(
      redeclare package Medium_1 = Oil,
      redeclare package Medium_2 = Water,
      redeclare model EffectivenessNTU = EffectivenessNTU,
      UA=900 + 1500*s,
      m_flow_start_1=m_flow_1,
      m_flow_start_2=0.15);
    TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T in_1(redeclare package Medium = Oil, m_flow=m_flow_1, T=T_1, nPorts=1);
    TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T in_2(redeclare package Medium = Water, use_m_flow_in=true, T=T_2, nPorts=1);
    TRANSFORM.Fluid.BoundaryConditions.Boundary_pT out_1(redeclare package Medium = Oil, p=1e5, T=T_1, nPorts=1);
    TRANSFORM.Fluid.BoundaryConditions.Boundary_pT out_2(redeclare package Medium = Water, p=1e5, T=T_2, nPorts=1);
  equation
    in_2.m_flow_in = 0.15 + 0.25*s;
    connect(in_1.ports[1], hx.port_a1);
    connect(hx.port_b1, out_1.ports[1]);
    connect(in_2.ports[1], hx.port_a2);
    connect(hx.port_b2, out_2.ports[1]);
  end Exchanger;
  Exchanger counter(s=time/t_end) "Counter flow, oil is the hot side";
  Exchanger counter_hot2(s=time/t_end, T_1=290, T_2=365) "Counter flow, water is the hot side";
  Exchanger parallel(s=time/t_end, redeclare model EffectivenessNTU = Relations.ConcentricTube (counterflow=false)) "Parallel flow";
  Exchanger shell(s=time/t_end, redeclare model EffectivenessNTU = Relations.ShellAndTube) "One shell pass";
  Exchanger shells(s=time/t_end, redeclare model EffectivenessNTU = Relations.ShellAndTube (n=2)) "Two shell passes";
  Exchanger unmixed(s=time/t_end, redeclare model EffectivenessNTU = Relations.Crossflow) "Cross flow, both streams unmixed";
  Exchanger oilMixed(s=time/t_end, m_flow_1=1, redeclare model EffectivenessNTU = Relations.Crossflow (C_max_mixed=true)) "Cross flow, oil mixed, with the larger rate";
  Exchanger waterMixed(s=time/t_end, m_flow_1=1, redeclare model EffectivenessNTU = Relations.Crossflow (C_min_mixed=true)) "Cross flow, water mixed, with the smaller rate";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={counter.hx.Q_flow,counter_hot2.hx.T_out_1,parallel.hx.Q_flow,shell.hx.Q_flow,shells.hx.Q_flow,
        unmixed.hx.Q_flow,oilMixed.hx.Q_flow,waterMixed.hx.Q_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.02, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>EffectivenessNTU_HX</code> with every flow arrangement. The flow of the water and the conductance rise, so that the water has
the smaller heat capacity rate at the start and the larger one at the end; both are equal at 0.4 s.</p>
<p>x[1]: heat flow rate in counter flow. x[2]: outlet temperature of the oil in counter flow with the water as the hot side. x[3]: heat flow rate in parallel flow, x[4], x[5]:
with one and two shell passes, x[6]: in cross flow with both streams unmixed, x[7], x[8]: with the stream of the larger and of the smaller rate mixed; there
the oil flow is twice as large, so that the rates do not change places.</p>
<p>Status: validated (reference: x[1] to x[5], x[7] and x[8] the temperature equations of the streams along the exchanger, solved outside Modelica; x[6] the approximate formula of
textbooks for this case, which is within 1 % of the temperature field of the two streams, calculated outside Modelica).</p>
</html>"));
end EffectivenessNTU_HX_Arrangements;
