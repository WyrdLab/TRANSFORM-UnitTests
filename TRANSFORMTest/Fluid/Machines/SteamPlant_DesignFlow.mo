within TRANSFORMTest.Fluid.Machines;
model SteamPlant_DesignFlow
  "Steam cycle of the salt reactor at the design flow of its steam generators; validated (reference: Stodola's law and a constant isentropic efficiency, solved outside Modelica)"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  TRANSFORM.Examples.MoltenSaltReactor.Components.BOP3 plant "Sized for 248 bar before the turbines"
    annotation (Placement(transformation(extent={{0,-20},{40,20}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT feedwater(
    redeclare package Medium = Medium,
    p=plant.data_SHX.p_inlet_tube,
    T=plant.data_SHX.T_inlet_tube,
    nPorts=1) "Takes the water to the steam generators"
    annotation (Placement(transformation(extent={{-60,-18},{-40,2}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T steam(
    redeclare package Medium = Medium,
    m_flow=plant.data_SHX.nHX_total*plant.data_SHX.m_flow_tube,
    T=plant.data_SHX.T_outlet_tube,
    nPorts=1) "Steam of all steam generators"
    annotation (Placement(transformation(extent={{-60,-2},{-40,18}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={plant.steamMixer.medium.p,plant.HP_vol.medium.p,
        plant.powerSensor1.power})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(feedwater.ports[1], plant.port_a) annotation (Line(points={{-40,-8},{0,-8}}, color={0,127,255}));
  connect(steam.ports[1], plant.port_b) annotation (Line(points={{-40,8},{0,8}}, color={0,127,255}));
  annotation (experiment(StopTime=10, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>The steam cycle <a href=\"modelica://TRANSFORM.Examples.MoltenSaltReactor.Components.BOP3\">BOP3</a> with the steam
flow of all six steam generators at their design temperature. The turbines are sized for this flow, so the
pressure before them stays near the design pressure of 248 bar.</p>
<p><code>x[1]</code> is the pressure before the high pressure turbine, <code>x[2]</code> the pressure between the two
turbines and <code>x[3]</code> the power at the shaft of the generator.</p>
</html>"));
end SteamPlant_DesignFlow;
