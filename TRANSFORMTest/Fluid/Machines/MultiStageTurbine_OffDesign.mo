within TRANSFORMTest.Fluid.Machines;
model MultiStageTurbine_OffDesign "Turbine of two stages with an extraction, below its nominal inlet pressure"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  inner Modelica.Fluid.System system;
  inner TRANSFORM.Fluid.SystemTF systemTF;
  TRANSFORM.Fluid.Machines.MultiStageTurbine turbine(redeclare package Medium = Medium, nStages=2, eta_is=0.8, p_nominal={60e5,15e5,1e5}, m_flow_nominal={50,42}, T_in_nominal=700,
    T_nominal={700,545}, V_tap=0.5) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT steam(redeclare package Medium = Medium, p=45e5, T=680, nPorts=1) annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT exhaust(redeclare package Medium = Medium, p=1.5e5, T=400, nPorts=1) annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h extraction(redeclare package Medium = Medium, use_m_flow_in=true, m_flow_in=if time < 100 then -8 else -3, h=2.9e6, nPorts=1)
    annotation (Placement(transformation(extent={{-60,-60},{-40,-40}})));
  Modelica.Mechanics.Rotational.Sources.ConstantSpeed shaft(useSupport=false, w_fixed=300) "Holds the speed" annotation (Placement(transformation(extent={{60,40},{40,60}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={turbine.port_a.m_flow,turbine.port_b.m_flow,turbine.vols[1].medium.p,turbine.vols[1].medium.T,turbine.port_b.h_outflow,
        -turbine.shaft_b.tau*shaft.w_fixed})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(steam.ports[1], turbine.port_a);
  connect(turbine.port_b, exhaust.ports[1]);
  connect(extraction.ports[1], turbine.drain_extract[1]);
  connect(turbine.shaft_b, shaft.flange);
  annotation (experiment(StopTime=200, Interval=1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>MultiStageTurbine</code>: two stages sized for 60, 15 and 1 bar run with steam of 45 bar and 680 K against 1.5 bar. 8 kg/s leave at the tap between the stages, and 3 kg/s from 100 s
on.</p>
<p>x[1], x[2]: mass flow rate into the turbine and at its exhaust, x[3], x[4]: pressure and temperature of the tap, x[5]: specific enthalpy at the exhaust, x[6]: power from the shaft.</p>
<p>Status: validated (reference: Stodola's law for both stages with a constant isentropic efficiency, solved outside Modelica with steam properties of IAPWS-IF97).</p>
</html>"));
end MultiStageTurbine_OffDesign;
