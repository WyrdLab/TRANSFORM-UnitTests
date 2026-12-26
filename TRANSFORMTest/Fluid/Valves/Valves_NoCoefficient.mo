within TRANSFORMTest.Fluid.Valves;
model Valves_NoCoefficient
  "Valves with the turbulent range by the Reynolds number: without a value for Kv or Cv they pass nothing, with one the flow of the standard"
  extends TRANSFORM.Icons.Example;
  package Air = Modelica.Media.Air.DryAirNasa;
  package Water = Modelica.Media.Water.ConstantPropertyLiquidWater;
  parameter Real Kv[2]={0,1.8} "Metric flow coefficients of the water valves, m3/h; 0 is the default";
  parameter Real Cv[2]={0,5.5} "US flow coefficients of the air valves, USG/min; 0 is the default";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT water_in(redeclare package Medium = Water, p=6e5, T=310, nPorts=2);
  TRANSFORM.Fluid.Valves.ValveIncompressible water[2](
    redeclare each package Medium = Water,
    each CvData=Modelica.Fluid.Types.CvTypes.Kv,
    Kv=Kv,
    each use_Re=true,
    each dp_nominal=1e5,
    each m_flow_nominal=0.8,
    each opening=0.7);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT water_out(redeclare package Medium = Water, p=3.5e5, T=300, nPorts=2);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT air_in(redeclare package Medium = Air, p=5e5, T=350, nPorts=2);
  TRANSFORM.Fluid.Valves.ValveCompressible air[2](
    redeclare each package Medium = Air,
    each CvData=Modelica.Fluid.Types.CvTypes.Cv,
    Cv=Cv,
    each use_Re=true,
    each Fxt_full=0.6,
    each p_nominal=5e5,
    each dp_nominal=1e5,
    each m_flow_nominal=0.1,
    each opening=0.8);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT air_out(redeclare package Medium = Air, p=4.2e5, T=300, nPorts=2);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={water[1].m_flow,water[2].m_flow,air[1].m_flow,air[2].m_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  for i in 1:2 loop
    connect(water_in.ports[i], water[i].port_a);
    connect(water[i].port_b, water_out.ports[i]);
    connect(air_in.ports[i], air[i].port_a);
    connect(air[i].port_b, air_out.ports[i]);
  end for;
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of <code>ValveIncompressible</code> and <code>ValveCompressible</code> with <code>use_Re = true</code> between constant pressures. A valve whose <code>CvData</code> asks for a coefficient that is not given passes nothing, with a warning.</p>
<ul>
<li>x[1], x[2]: water from 6 to 3.5 bar at an opening of 0.7, without a <code>Kv</code> and with 1.8 m3/h.</li>
<li>x[3], x[4]: air of 350 K from 5 to 4.2 bar at an opening of 0.8, without a <code>Cv</code> and with 5.5 USG/min.</li>
</ul>
<p>Status: validated (reference: equations of IEC 60534 and ISA S.75 by hand).</p>
</html>"));
end Valves_NoCoefficient;
