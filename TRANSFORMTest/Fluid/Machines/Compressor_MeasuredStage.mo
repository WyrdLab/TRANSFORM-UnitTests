within TRANSFORMTest.Fluid.Machines;
model Compressor_MeasuredStage "Measured fan stage: 90 % speed from the map of 80 and 100 % speed"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  package Medium = Modelica.Media.Air.DryAirNasa "Air";
  record Stage55 "Measured speed lines at 80 and 100 % speed, speed in rpm and flow in kg/s"
    extends TRANSFORM.Fluid.Machines.BaseClasses.CompressorCharacteristics.PartialMap(
      N={6411,8064},
      m_flow=[21.52, 24.21, 26.53, 29.77, 32.81; 27.76, 29.40, 30.85, 32.46, 33.81],
      p_ratio=[1.123, 1.128, 1.125, 1.118, 1.106; 1.196, 1.203, 1.205, 1.201, 1.188],
      eta_is=[0.826, 0.890, 0.909, 0.881, 0.748; 0.805, 0.842, 0.852, 0.851, 0.803],
      i_nominal=2,
      j_nominal=3);
  end Stage55;
  constant Integer n=5 "Number of measured points";
  parameter SI.MassFlowRate m_flow[n]={25.07,27.15,29.29,31.44,33.02} "Measured mass flow rates at 90 % speed";
  TRANSFORM.Fluid.Machines.Compressor compressor[n](redeclare each package Medium = Medium, redeclare each record Map = Stage55,
    each p_a_start=101325, each T_a_start=288.15, each m_flow_nominal=30.85, each N_nominal=8064, each m_flow_start=29);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet[n](redeclare each package Medium = Medium, each p=101325,
    each T=288.15, each nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T outlet[n](redeclare each package Medium = Medium, m_flow=-m_flow,
    each T=300, each nPorts=1);
  Modelica.Mechanics.Rotational.Sources.ConstantSpeed speed[n](each w_fixed=Modelica.Units.Conversions.from_rpm(7210.9));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=10, x=cat(1, compressor.p_ratio, compressor.eta_is))
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  for i in 1:n loop
    connect(inlet[i].ports[1], compressor[i].port_a);
    connect(compressor[i].port_b, outlet[i].ports[1]);
    connect(speed[i].flange, compressor[i].shaft_a);
  end for;
  annotation (experiment(StopTime=1, Interval=0.5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"), Documentation(info="<html>
<p>The map holds the measured lines of a fan stage at 80 % and 100 % speed. The compressors run at 90 % speed with the measured mass flow rates, from near stall to near choke. x[1] to x[5] are the pressure ratios and x[6] to x[10] the isentropic efficiencies, to compare with the measured line, which the map does not hold.</p>
<p>Near choke (the last point) the pressure changes steeply with the flow, and the pressure ratio is further off.</p>
<p>Status: validated (reference: NASA TM X-3342, table VI, stage 55B-55).</p>
</html>"));
end Compressor_MeasuredStage;
