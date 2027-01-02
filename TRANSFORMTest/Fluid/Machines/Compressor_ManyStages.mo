within TRANSFORMTest.Fluid.Machines;
model Compressor_ManyStages "Two measured machines with many stages: 80 % speed from the map of the other speeds"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  package Argon = Modelica.Media.IdealGases.SingleGases.Ar "Argon";
  package Air = Modelica.Media.Air.DryAirNasa "Air";
  record SixWithout80 "Map AxialSixStage without the line of 80 % speed"
    extends TRANSFORM.Fluid.Machines.BaseClasses.CompressorCharacteristics.PartialMap(
      N={0.5,0.6,0.7,0.9,1},
      m_flow=[0.2308, 0.2628, 0.2951, 0.3168, 0.3304; 0.3084, 0.3505, 0.3663, 0.4001, 0.4179; 0.3853, 0.4044, 0.4398, 0.4683, 0.4921; 0.5121, 0.5652, 0.6305, 0.6609, 0.6738; 0.5874, 0.6659, 0.6990, 0.7328, 0.7516],
      p_ratio=[1.387, 1.371, 1.327, 1.266, 1.216; 1.573, 1.526, 1.486, 1.373, 1.286; 1.822, 1.807, 1.722, 1.597, 1.459; 2.498, 2.463, 2.222, 1.925, 1.694; 2.891, 2.842, 2.742, 2.441, 1.891],
      eta_is=[0.685, 0.733, 0.730, 0.690, 0.637; 0.729, 0.754, 0.742, 0.682, 0.596; 0.744, 0.761, 0.758, 0.724, 0.651; 0.706, 0.749, 0.755, 0.690, 0.605; 0.689, 0.743, 0.758, 0.730, 0.588],
      i_nominal=5,
      j_nominal=3,
      gamma=1.667);
  end SixWithout80;
  record ThreeWithout80 "Map AxialThreeStage without the line of 80 % speed"
    extends TRANSFORM.Fluid.Machines.BaseClasses.CompressorCharacteristics.PartialMap(
      N={0.6,0.7,0.85,0.9,0.95,1},
      m_flow=[15.070, 15.910, 16.691, 17.236, 17.496, 17.633, 17.690; 17.550, 18.390, 19.247, 20.301, 20.710, 21.052, 21.400; 23.730, 25.188, 26.750, 27.556, 28.046, 28.432, 28.600; 26.250, 27.706, 29.390, 30.301, 30.747, 30.782, 31.040; 29.120, 30.621, 31.638, 31.805, 31.826, 31.839, 31.860; 32.000, 32.402, 32.439, 32.458, 32.465, 32.470, 32.480],
      p_ratio=[1.808, 1.838, 1.815, 1.771, 1.721, 1.671, 1.620; 2.143, 2.201, 2.240, 2.196, 2.126, 2.053, 1.980; 3.223, 3.273, 3.264, 3.154, 3.031, 2.905, 2.776; 3.661, 3.769, 3.777, 3.614, 3.439, 3.255, 3.073; 4.146, 4.233, 4.082, 3.861, 3.638, 3.416, 3.193; 4.672, 4.484, 4.283, 4.082, 3.881, 3.680, 3.479],
      eta_is=[0.784, 0.824, 0.842, 0.832, 0.825, 0.801, 0.764; 0.751, 0.790, 0.828, 0.851, 0.843, 0.814, 0.782; 0.776, 0.814, 0.850, 0.860, 0.854, 0.843, 0.824; 0.765, 0.811, 0.840, 0.849, 0.844, 0.828, 0.808; 0.759, 0.801, 0.824, 0.821, 0.808, 0.794, 0.764; 0.765, 0.778, 0.779, 0.773, 0.764, 0.755, 0.745],
      i_nominal=6,
      j_nominal=3,
      gamma=1.4);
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
