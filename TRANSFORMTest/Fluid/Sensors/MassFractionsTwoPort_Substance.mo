within TRANSFORMTest.Fluid.Sensors;
model MassFractionsTwoPort_Substance "Mass fraction sensor in moist air and in a flue gas, flow in both directions"
  extends TRANSFORM.Icons.Example;
  package Air = Modelica.Media.Air.MoistAir;
  package Twice "Moist air whose second substance, the rest to one, has the name of the first"
    extends Modelica.Media.Air.MoistAir(substanceNames={"water","water"});
  end Twice;
  package Gas = Modelica.Media.IdealGases.MixtureGases.FlueGasSixComponents "N2, H2, CO, O2, H2O and CO2";
  inner Modelica.Fluid.System system(m_flow_small=1e-4);
  SI.MassFlowRate m_flow=1 - 2*time;
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T air_a(redeclare package Medium = Air, use_m_flow_in=true, m_flow_in=m_flow, T=300, X={0.012,0.988}, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT air_b(redeclare package Medium = Air, p=1e5, T=300, X={0.004,0.996}, nPorts=1);
  TRANSFORM.Fluid.Sensors.MassFractionsTwoPort water(redeclare package Medium = Air, substanceName="water");
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T gas_a(redeclare package Medium = Gas, use_m_flow_in=true, m_flow_in=m_flow, T=500, X={0.7,0.01,0.01,0.05,0.08,0.15}, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT gas_b(redeclare package Medium = Gas, p=1e5, T=500, X={0.76,0.005,0.005,0.2,0.01,0.02}, nPorts=1);
  TRANSFORM.Fluid.Sensors.MassFractionsTwoPort oxygen(redeclare package Medium = Gas, substanceName=Gas.substanceNames[4]);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T twice_a(redeclare package Medium = Twice, use_m_flow_in=true, m_flow_in=m_flow, T=300, X={0.012,0.988}, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT twice_b(redeclare package Medium = Twice, p=1e5, T=300, X={0.004,0.996}, nPorts=1);
  TRANSFORM.Fluid.Sensors.MassFractionsTwoPort first(redeclare package Medium = Twice, substanceName="water");
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={water.Xi,oxygen.Xi,first.Xi})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(air_a.ports[1], water.port_a);
  connect(water.port_b, air_b.ports[1]);
  connect(twice_a.ports[1], first.port_a);
  connect(first.port_b, twice_b.ports[1]);
  connect(gas_a.ports[1], oxygen.port_a);
  connect(oxygen.port_b, gas_b.ports[1]);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>MassFractionsTwoPort</code> in media without trace substances: the flow falls from 1 to -1 kg/s in 1 s.</p>
<p>x[1]: water in moist air, 0.012 on one side and 0.004 on the other. x[2]: oxygen in a flue gas of six components, 0.05 and 0.2. x[3]: as x[1], in a medium whose last substance, which is not an
independent mass fraction, has the same name: the sensor must take the independent one.</p>
<p>Status: validated (reference: mass fractions of the boundary the fluid comes from).</p>
</html>"));
end MassFractionsTwoPort_Substance;
