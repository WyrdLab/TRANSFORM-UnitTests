within TRANSFORMTest.Fluid.Machines;
model Compressor_OtherMachine "Two measured machines, each estimated from the map of the other"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  package Argon = Modelica.Media.IdealGases.SingleGases.Ar "Argon";
  package Air = Modelica.Media.Air.DryAirNasa "Air";
  constant Integer n=3 "Number of speeds";
  parameter Real speeds[n]={0.6,0.8,1} "Relative speeds";
  parameter Real p_ratio_three[n]={1.73,2.74,4.076} "Pressure ratios of the three stages, half-way down the measured lines";
  parameter SI.MassFlowRate m_flow_three[n]={17.45,25.37,32.46} "Mass flow rates measured there";
  parameter Real p_ratio_six[n]={1.43,1.826,2.391} "Pressure ratios of the six stages, half-way down the measured lines";
  parameter SI.MassFlowRate m_flow_six[n]={0.3831,0.5559,0.7345} "Mass flow rates measured there";
  // Default map, measured with six stages in argon
  TRANSFORM.Fluid.Machines.Compressor three[n](redeclare each package Medium = Air, each p_a_start=101325, each T_a_start=288.15,
    each p_outlet_nominal=4.274*101325, each m_flow_nominal=32.44, each N_nominal=16042, each eta_is_nominal=0.779,
    m_flow_start=m_flow_three);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet_three[n](redeclare each package Medium = Air, each p=101325, each T=288.15,
    each nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet_three[n](redeclare each package Medium = Air, p=101325*p_ratio_three, each T=300,
    each nPorts=1);
  Modelica.Mechanics.Rotational.Sources.ConstantSpeed speed_three[n](w_fixed=Modelica.Units.Conversions.from_rpm(16042*speeds));
  TRANSFORM.Fluid.Machines.Compressor six[n](redeclare each package Medium = Argon,
    redeclare each record Map = TRANSFORM.Fluid.Machines.BaseClasses.CompressorCharacteristics.AxialThreeStage,
    each p_a_start=101325, each T_a_start=288.15, each p_outlet_nominal=2.742*101325, each m_flow_nominal=0.699, each N_nominal=49213, each eta_is_nominal=0.758,
    m_flow_start=m_flow_six);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet_six[n](redeclare each package Medium = Argon, each p=101325, each T=288.15,
    each nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet_six[n](redeclare each package Medium = Argon, p=101325*p_ratio_six, each T=300,
    each nPorts=1);
  Modelica.Mechanics.Rotational.Sources.ConstantSpeed speed_six[n](w_fixed=Modelica.Units.Conversions.from_rpm(49213*speeds));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=12, x=cat(1, three.m_flow, six.m_flow, three.eta_is, six.eta_is))
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  for i in 1:n loop
    connect(inlet_three[i].ports[1], three[i].port_a);
    connect(three[i].port_b, outlet_three[i].ports[1]);
    connect(speed_three[i].flange, three[i].shaft_a);
    connect(inlet_six[i].ports[1], six[i].port_a);
    connect(six[i].port_b, outlet_six[i].ports[1]);
    connect(speed_six[i].flange, six[i].shaft_a);
  end for;
  annotation (experiment(StopTime=1, Interval=0.5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"), Documentation(info="<html>
<p>What the maps of the library give for a machine of which only the nominal point is known. Three stages in air use the default map, measured with six stages in argon, and the other way round. Each runs at 60, 80 and 100 % speed at a pressure half-way between the highest and the last measured one of that speed.</p>
<ul>
<li>x[1] to x[3]: mass flow rates of the three stages, measured: <code>m_flow_three</code>.</li>
<li>x[4] to x[6]: mass flow rates of the six stages, measured: <code>m_flow_six</code>.</li>
<li>x[7] to x[9], x[10] to x[12]: isentropic efficiencies of the three and of the six stages.</li>
</ul>
<p>Status: x[1] to x[6] validated (reference: NASA TP-2597, figure 18; NASA TM X-2194, figure 9); x[7] to x[12] regression-locked only.</p>
</html>"));
end Compressor_OtherMachine;
