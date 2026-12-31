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
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_x refrigerant_source(redeclare package Medium = R134a, m_flow=1, use_x_in=true, x_in=0.3, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_ph refrigerant_end(redeclare package Medium = R134a, use_p_in=true, p_in=3e5 + 2e6*time, h=3e5, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_px refrigerant_feed(redeclare package Medium = R134a, p=8e5, x=0.2, nPorts=1);
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance R_feed(redeclare package Medium = R134a, R=1e6);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_x refrigerant_fill(redeclare package Medium = R134a, m_flow=0.05, x=0.8, nPorts=1);
  model Vessel = TRANSFORM.Fluid.Volumes.SimpleVolume (
      redeclare package Medium = R134a,
      redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.1),
      p_start=5e5,
      use_T_start=false,
      h_start=3e5) "With the free start of the default: a tool that does not keep pressure and enthalpy as states loses them";
  Vessel fed "Fills until its pressure is that of the boundary";
  Vessel filled "Takes in a given mass flow";
  inner TRANSFORM.Fluid.SystemTF systemTF;
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x=cat(1, {inStream(water_out.ports[1].h_outflow),inStream(water_end.ports[1].h_outflow),
        inStream(refrigerant_out.ports[1].h_outflow),inStream(refrigerant_end.ports[1].h_outflow)}/1e3, {fed.medium.p/1e5,filled.m}))
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(water.ports[1], R_water.port_a);
  connect(R_water.port_b, water_out.ports[1]);
  connect(water_source.ports[1], water_end.ports[1]);
  connect(refrigerant.ports[1], R_refrigerant.port_a);
  connect(R_refrigerant.port_b, refrigerant_out.ports[1]);
  connect(refrigerant_source.ports[1], refrigerant_end.ports[1]);
  connect(refrigerant_feed.ports[1], R_feed.port_a);
  connect(R_feed.port_b, fed.port_a);
  connect(refrigerant_fill.ports[1], filled.port_a);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Boundary_px</code> and <code>MassFlowSource_x</code>: specific enthalpy, in kJ/kg, of the fluid that leaves them.</p>
<p>x[1]: water at the saturation pressure of 400 K with a quality from -0.2 to 1.2. x[2]: water with a quality of 0.3 while the pressure rises from 3 to 43 bar. x[3]: R134a at 7 bar with the quality of x[1]. x[4]:
R134a with a quality of 0.3 from 3 to 23 bar.</p>
<p>x[5]: pressure in bar of a vessel that R134a at 8 bar with a quality of 0.2 fills through a resistance. x[6]: mass in a vessel that takes in 0.05 kg/s of R134a.</p>
<p>Status: validated (reference: IAPWS-IF97 and the equation of state of R134a in CoolProp, calculated outside Modelica).</p>
</html>"));
end Boundaries_VaporQuality;
