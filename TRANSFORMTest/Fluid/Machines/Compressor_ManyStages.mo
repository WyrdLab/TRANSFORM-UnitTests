within TRANSFORMTest.Fluid.Machines;
model Compressor_ManyStages "Two measured machines with many stages: 80 % speed from the map of the other speeds"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  package Argon = Modelica.Media.IdealGases.SingleGases.Ar "Argon";
  package Air = Modelica.Media.Air.DryAirNasa "Air";
  constant TRANSFORM.Fluid.Machines.BaseClasses.CompressorCharacteristics.AxialSixStage map_6 "Whole map, six stages";
  constant TRANSFORM.Fluid.Machines.BaseClasses.CompressorCharacteristics.AxialThreeStage map_3 "Whole map, three stages";
  constant Integer rows_map_6[5]={1,2,3,5,6} "Lines without that of 80 % speed";
  constant Integer rows_map_3[6]={1,2,4,5,6,7} "Lines without that of 80 % speed";
  record SixWithout80 "Map AxialSixStage without the line of 80 % speed"
    extends TRANSFORM.Fluid.Machines.BaseClasses.CompressorCharacteristics.PartialMap(
      N=map_6.N[rows_map_6],
      m_flow=map_6.m_flow[rows_map_6, :],
      p_ratio=map_6.p_ratio[rows_map_6, :],
      eta_is=map_6.eta_is[rows_map_6, :],
      i_nominal=5,
      j_nominal=map_6.j_nominal,
      gamma=map_6.gamma);
  end SixWithout80;
  record ThreeWithout80 "Map AxialThreeStage without the line of 80 % speed"
    extends TRANSFORM.Fluid.Machines.BaseClasses.CompressorCharacteristics.PartialMap(
      N=map_3.N[rows_map_3],
      m_flow=map_3.m_flow[rows_map_3, :],
      p_ratio=map_3.p_ratio[rows_map_3, :],
      eta_is=map_3.eta_is[rows_map_3, :],
      i_nominal=6,
      j_nominal=map_3.j_nominal,
      gamma=map_3.gamma);
  end ThreeWithout80;
  constant Integer n6=5 "Number of measured points, six stages";
  constant Integer n3=6 "Number of measured points, three stages";
  parameter SI.MassFlowRate m_flow_6[n6]={0.4309,0.4919,0.5434,0.5661,0.5881} "Measured mass flow rates at 80 % speed, six stages";
  parameter SI.MassFlowRate m_flow_3[n3]={21.93,23,23.43,24.25,25.16,26} "Measured mass flow rates at 80 % speed, three stages";
  final parameter Real p_ratio_6[n6]={2.118,2.08,1.903,1.763,1.534} "Measured pressure ratios";
  final parameter Real p_ratio_3[n3]={2.859,2.864,2.864,2.89,2.79,2.59} "Measured pressure ratios";
  final parameter Real eta_is_6[n6]={0.7072,0.7647,0.7485,0.7,0.597} "Measured isentropic efficiencies";
  final parameter Real eta_is_3[n3]={0.782,0.8083,0.8226,0.8535,0.8582,0.8415} "Measured isentropic efficiencies";
  TRANSFORM.Fluid.Machines.Compressor six[n6](redeclare each package Medium = Argon, redeclare each record Map = SixWithout80,
    each p_a_start=101325, each T_a_start=288.15, each m_flow_nominal=0.699, each N_nominal=49213, each m_flow_start=0.55);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet_six[n6](redeclare each package Medium = Argon, each p=101325,
    each T=288.15, each nPorts=1);
  TRANSFORM.Fluid.Machines.Compressor three[n3](redeclare each package Medium = Air, redeclare each record Map = ThreeWithout80,
    each p_a_start=101325, each T_a_start=288.15, each m_flow_nominal=32.44, each N_nominal=16042, each m_flow_start=25);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet_three[n3](redeclare each package Medium = Air, each p=101325,
    each T=288.15, each nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T outlet_six[n6](redeclare each package Medium = Argon,
    m_flow=-m_flow_6, each T=300, each nPorts=1);
  Modelica.Mechanics.Rotational.Sources.ConstantSpeed speed_six[n6](each w_fixed=Modelica.Units.Conversions.from_rpm(0.8*49213));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T outlet_three[n3](redeclare each package Medium = Air,
    m_flow=-m_flow_3, each T=300, each nPorts=1);
  Modelica.Mechanics.Rotational.Sources.ConstantSpeed speed_three[n3](each w_fixed=Modelica.Units.Conversions.from_rpm(0.8*16042));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=22, x=cat(1, six.p_ratio, six.eta_is, three.p_ratio, three.eta_is))
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  for i in 1:n6 loop
    connect(inlet_six[i].ports[1], six[i].port_a);
    connect(six[i].port_b, outlet_six[i].ports[1]);
    connect(speed_six[i].flange, six[i].shaft_a);
  end for;
  for i in 1:n3 loop
    connect(inlet_three[i].ports[1], three[i].port_a);
    connect(three[i].port_b, outlet_three[i].ports[1]);
    connect(speed_three[i].flange, three[i].shaft_a);
  end for;
  annotation (experiment(StopTime=1, Interval=0.5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"), Documentation(info="<html>
<p>Two axial compressors whose maps were measured: six stages in argon and three stages in air. The maps of this test leave out the line of 80 % speed. The compressors run at 80 % speed with the measured mass flow rates of that line, from near surge to choke.</p>
<ul>
<li>x[1] to x[5], x[6] to x[10]: pressure ratios and isentropic efficiencies of the six stages, measured: <code>p_ratio_6</code>, <code>eta_is_6</code>.</li>
<li>x[11] to x[16], x[17] to x[22]: the same of the three stages, measured: <code>p_ratio_3</code>, <code>eta_is_3</code>.</li>
</ul>
<p>Status: validated (reference: NASA TM X-2194, figure 9; NASA TP-2597, figure 18).</p>
</html>"));
end Compressor_ManyStages;
