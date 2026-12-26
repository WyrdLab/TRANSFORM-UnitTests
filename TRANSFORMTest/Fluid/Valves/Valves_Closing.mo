within TRANSFORMTest.Fluid.Valves;
model Valves_Closing
  "Valves that close and open again: compressible and vaporizing, and a valve sized from a partly open nominal point"
  extends TRANSFORM.Icons.Example;
  package Air = Modelica.Media.Air.DryAirNasa;
  package Water = Modelica.Media.Water.StandardWater;
  package Characteristics = TRANSFORM.Fluid.Valves.BaseClasses.ValveCharacteristics;
  Real opening=max(0, abs(1.5 - 2*time) - 0.5) "Closed from 0.5 to 1 s, open at 0 and 1.5 s";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT air_in(redeclare package Medium = Air, p=6e5, T=420, nPorts=1)
    annotation (Placement(transformation(extent={{-60,30},{-40,50}})));
  TRANSFORM.Fluid.Valves.ValveCompressible air(
    redeclare package Medium = Air,
    redeclare function xtCharacteristic = Characteristics.linear,
    CvData=Modelica.Fluid.Types.CvTypes.Av,
    Av=2e-4,
    Fxt_full=0.6,
    p_nominal=6e5,
    dp_nominal=5e4,
    m_flow_nominal=0.2,
    opening=opening) "Critical pressure ratio falls to zero with the opening" annotation (Placement(transformation(extent={{-10,30},{10,50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT air_out(redeclare package Medium = Air, p=5.7e5, T=300, nPorts=1)
    annotation (Placement(transformation(extent={{60,30},{40,50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT water_in[2](redeclare each package Medium = Water, p={8e5,5e5}, each T=330, each nPorts=1)
    annotation (Placement(transformation(extent={{-60,-30},{-40,-10}})));
  TRANSFORM.Fluid.Valves.ValveVaporizing vaporizing(
    redeclare package Medium = Water,
    Av=3e-5,
    use_Re=true,
    dp_nominal=4e5,
    m_flow_nominal=0.6,
    opening=opening) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.Valves.ValveIncompressible halfOpen(
    redeclare package Medium = Water,
    CvData=Modelica.Fluid.Types.CvTypes.Av,
    opening_nominal=0.4,
    rho_nominal=950,
    dp_nominal=2e5,
    m_flow_nominal=1.3,
    opening=opening) "Av is not given" annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT water_out[2](redeclare each package Medium = Water, p={4e5,3.5e5}, each T=300, each nPorts=1)
    annotation (Placement(transformation(extent={{60,-30},{40,-10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={air.m_flow,vaporizing.m_flow,halfOpen.m_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(air_in.ports[1], air.port_a);
  connect(air.port_b, air_out.ports[1]);
  connect(water_in[1].ports[1], vaporizing.port_a);
  connect(vaporizing.port_b, water_out[1].ports[1]);
  connect(water_in[2].ports[1], halfOpen.port_a);
  connect(halfOpen.port_b, water_out[2].ports[1]);
  annotation (experiment(StopTime=1.5, Interval=0.005, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of valves that close within 0.5 s, stay closed for 0.5 s and open again, between constant pressures.</p>
<p>x[1]: air of 6 bar and 420 K into 5.7 bar through a <code>ValveCompressible</code> whose critical pressure ratio falls to zero with the opening. x[2]: water of 8 bar and 330 K into 4 bar through a <code>ValveVaporizing</code>
with <code>use_Re = true</code>. x[3]: water of 5 bar into 3.5 bar through a <code>ValveIncompressible</code> with <code>CvData = Av</code> but no value for <code>Av</code>: it is sized for 1.3 kg/s at 2 bar, 950 kg/m3 and an opening of 0.4.</p>
<p>Status: validated (reference: equations of IEC 60534 and ISA S.75 by hand, with IAPWS-IF97 properties of water).</p>
</html>"));
end Valves_Closing;
