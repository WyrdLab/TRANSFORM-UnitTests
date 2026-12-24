within TRANSFORMTest.Fluid.FittingsAndResistances;
model HeatedResistance_Reversal "Heated and cooled resistances whose flow stops and reverses"
  extends TRANSFORM.Icons.Example;
  package Water = Modelica.Media.Water.ConstantPropertyLiquidWater (T_max=700);
  parameter SI.Time t_ref=1 "Unit of time";
  Real s=1 - time/t_ref "Goes from 1 through 0 to -1";
  model HeatedResistance "Linear resistance built on the base class with heat input"
    extends TRANSFORM.Fluid.FittingsAndResistances.BaseClasses.PartialResistance_wHeat(redeclare package Medium = Water);
    parameter SI.Pressure dp_nominal=2000 "Pressure drop at m_flow_nominal";
    parameter SI.MassFlowRate m_flow_nominal=0.5 "Nominal flow";
  equation
    dp = dp_nominal*m_flow/m_flow_nominal;
  end HeatedResistance;
  HeatedResistance generation(Q_gen=20000, m_flow_small=0.05) "Heat generated inside";
  HeatedResistance ports(use_HeatPort=true, Q_gen=3000, m_flow_small=0.05) "Heat taken away through the heat port";
  HeatedResistance unheated "No heat";
  HeatedResistance trickle(Q_gen=0.3) "Small flow, default m_flow_small";
  HeatedResistance wall(use_HeatPort=true, m_flow_small=0.05) "Heat from a wall of given temperature";
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall_T(T=350);
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Specified_Resistance wall_R(R_val=0.01);
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow cooling(Q_flow=-15000);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T source[5](redeclare each package Medium = Water, each use_m_flow_in=true, T={330,330,330,330,300}, each nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT sink[5](redeclare each package Medium = Water, each p=1.5e5, T={350,350,350,350,370}, each nPorts=1);
  SI.Temperature T_out[5]={Water.temperature_phX(1.5e5, if s >= 0 then generation.port_b.h_outflow else generation.port_a.h_outflow, Water.X_default),
        Water.temperature_phX(1.5e5, if s >= 0 then ports.port_b.h_outflow else ports.port_a.h_outflow, Water.X_default),
        Water.temperature_phX(1.5e5, if s >= 0 then unheated.port_b.h_outflow else unheated.port_a.h_outflow, Water.X_default),
        Water.temperature_phX(1.5e5, if s >= 0 then trickle.port_b.h_outflow else trickle.port_a.h_outflow, Water.X_default),
        Water.temperature_phX(1.5e5, if s >= 0 then wall.port_b.h_outflow else wall.port_a.h_outflow, Water.X_default)} "Temperature of the fluid that leaves";
  SI.HeatFlowRate H_flow=source[1].ports[1].m_flow*actualStream(source[1].ports[1].h_outflow) + sink[1].ports[1].m_flow*actualStream(sink[1].ports[1].h_outflow)
    "Enthalpy flow rate into the two boundaries of the first resistance";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x={T_out[1],T_out[2],T_out[3],H_flow,source[1].ports[1].p,T_out[4],T_out[5]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  source.m_flow_in = {0.5*s,0.5*s,0.5*s,1e-5*s,0.2*s};
  connect(source[1].ports[1], generation.port_a);
  connect(source[2].ports[1], ports.port_a);
  connect(source[3].ports[1], unheated.port_a);
  connect(source[4].ports[1], trickle.port_a);
  connect(generation.port_b, sink[1].ports[1]);
  connect(ports.port_b, sink[2].ports[1]);
  connect(unheated.port_b, sink[3].ports[1]);
  connect(trickle.port_b, sink[4].ports[1]);
  connect(source[5].ports[1], wall.port_a);
  connect(wall.port_b, sink[5].ports[1]);
  connect(cooling.port, ports.heatPort);
  connect(wall_T.port, wall_R.port_a);
  connect(wall_R.port_b, wall.heatPort);
  annotation (experiment(StopTime=2, Interval=0.02, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>BaseClasses.PartialResistance_wHeat</code>, with a linear pressure loss added. The flow falls from 0.5 to -0.5 kg/s and passes zero at 1 s; the fluid
arrives with 330 K at port a and with 350 K at port b.</p>
<p>x[1]: temperature of the leaving water with 20 kW generated inside. x[2]: the same with 3 kW generated and 15 kW taken away through the heat port. x[3]: without heat.
x[4]: enthalpy flow rate that the two boundaries of the first resistance receive, 20 kW while the flow is above <code>m_flow_small</code> in either direction and none at rest.
x[5]: pressure at the source. x[6]: temperature of the leaving water with 0.3 W generated in a flow of 1e-5 kg/s, which reverses in the same way, with the default <code>m_flow_small</code>.
x[7]: temperature of the leaving water with a wall of 350 K connected to the heat port through 100 W/K. Here the flow goes from 0.2 to -0.2 kg/s, and the water arrives with 300 K at port a and
with 370 K at port b, so the wall first heats and then cools it.</p>
<p>Status: validated (reference: energy balance of the passing water, by hand).</p>
</html>"));
end HeatedResistance_Reversal;
