within TRANSFORMTest.Fluid.Boundaries;
model Boundaries_VaporQuality "Boundaries with a vapor quality, for water and R134a"
  extends TRANSFORM.Icons.Example;
  package Water = Modelica.Media.Water.StandardWater;
  package R134a = Modelica.Media.R134a.R134a_ph;
  Real x=-0.2 + 1.4*time "Vapor quality, from subcooled liquid to superheated vapor";
  TRANSFORM.Fluid.BoundaryConditions.Boundary_px water(redeclare package Medium = Water, p=Water.saturationPressure(400), use_x_in=true, x_in=x, nPorts=1);
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance R_water(redeclare package Medium = Water, R=1e4);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h water_out(redeclare package Medium = Water, m_flow=-1, h=1e6, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_x water_source(redeclare package Medium = Water, m_flow=1, x=0.3, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph water_end(redeclare package Medium = Water, use_p_in=true, p_in=3e5 + 4e6*time, h=1e6, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_px refrigerant(redeclare package Medium = R134a, p=7e5, use_x_in=true, x_in=x, nPorts=1);
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance R_refrigerant(redeclare package Medium = R134a, R=1e4);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h refrigerant_out(redeclare package Medium = R134a, m_flow=-1, h=3e5, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_x refrigerant_source(redeclare package Medium = R134a, m_flow=1, x=0.3, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph refrigerant_end(redeclare package Medium = R134a, use_p_in=true, p_in=3e5 + 2e6*time, h=3e5, nPorts=1);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={inStream(water_out.ports[1].h_outflow),inStream(water_end.ports[1].h_outflow),
        inStream(refrigerant_out.ports[1].h_outflow),inStream(refrigerant_end.ports[1].h_outflow)}/1e3)
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(water.ports[1], R_water.port_a);
  connect(R_water.port_b, water_out.ports[1]);
  connect(water_source.ports[1], water_end.ports[1]);
  connect(refrigerant.ports[1], R_refrigerant.port_a);
  connect(R_refrigerant.port_b, refrigerant_out.ports[1]);
  connect(refrigerant_source.ports[1], refrigerant_end.ports[1]);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Boundary_px</code> and <code>MassFlowSource_x</code>: specific enthalpy, in kJ/kg, of the fluid that leaves them.</p>
<p>x[1]: water at the saturation pressure of 400 K with a quality from -0.2 to 1.2. x[2]: water with a quality of 0.3 while the pressure rises from 3 to 43 bar. x[3]: R134a at 7 bar with the quality of x[1]. x[4]:
R134a with a quality of 0.3 from 3 to 23 bar.</p>
<p>Status: validated (reference: IAPWS-IF97 and the equation of state of R134a in CoolProp, calculated outside Modelica).</p>
</html>"));
end Boundaries_VaporQuality;
