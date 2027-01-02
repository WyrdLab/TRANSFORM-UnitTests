within TRANSFORMTest.Fluid.Machines;
model Compressor_MapPoints "Compressors at points of their map, with other pressures and temperatures at the inlet"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  package Medium = Modelica.Media.Air.DryAirNasa "Air";
  constant Integer n=5 "Number of points";
  TRANSFORM.Fluid.Machines.BaseClasses.CompressorCharacteristics.AxialFiveStage map "Map of the compressors";
  // Row and column of the map
  constant Integer row[n]={6,4,2,9,1};
  constant Integer column[n]={4,5,7,3,6};
  parameter SI.Temperature T_in[n]={310,260,288.15,300,275} "Inlet temperatures";
  parameter SI.Pressure p_in[n]={2e5,0.8e5,1.01325e5,1.5e5,3e5} "Inlet pressures";
  TRANSFORM.Fluid.Machines.Compressor compressor[n](redeclare each package Medium = Medium,
    redeclare each record Map = TRANSFORM.Fluid.Machines.BaseClasses.CompressorCharacteristics.AxialFiveStage,
    each p_a_start=101325, each T_a_start=288.15, each m_flow_nominal=30, each N_nominal=9000, each m_flow_start=20);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT inlet[n](redeclare each package Medium = Medium, p=p_in, T=T_in,
    each nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet[n](redeclare each package Medium = Medium, p={p_in[i]*
        map.p_ratio[row[i], column[i]] for i in 1:n}, each T=400, each nPorts=1);
  Modelica.Mechanics.Rotational.Sources.ConstantSpeed speed[n](w_fixed={Modelica.Units.Conversions.from_rpm(9000)*
        map.N[row[i]]*sqrt(T_in[i]/288.15) for i in 1:n}) "Corrected speeds of the map";
  Real m_flow_corrected[n]={compressor[i].m_flow*sqrt(T_in[i]/288.15)/(p_in[i]/101325) for i in 1:n}
    "Corrected mass flow rates";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=10, x=cat(1, m_flow_corrected, compressor.eta_is))
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  for i in 1:n loop
    connect(inlet[i].ports[1], compressor[i].port_a);
    connect(compressor[i].port_b, outlet[i].ports[1]);
    connect(speed[i].flange, compressor[i].shaft_a);
  end for;
  annotation (experiment(StopTime=1, Interval=0.5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"), Documentation(info="<html>
<p>Five compressors at the corrected speed and the pressure ratio of five points of the map <code>AxialFiveStage</code>. The corrected mass flow rate (x[1] to x[5]) and the isentropic efficiency (x[6] to x[10]) are those of the map.</p>
<p>Status: validated (reference: the values of the map).</p>
</html>"));
end Compressor_MapPoints;
