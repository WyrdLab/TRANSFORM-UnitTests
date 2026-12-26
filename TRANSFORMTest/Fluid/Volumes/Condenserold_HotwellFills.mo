within TRANSFORMTest.Fluid.Volumes;
model Condenserold_HotwellFills "Lying condensers of the class Condenserold whose water rises from the hotwell into the shell"
  extends TRANSFORM.Icons.Example;
  package Water = Modelica.Media.Water.WaterIF97_ph;
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
  TRANSFORM.Fluid.Volumes.Condenserold condenser[2](
    redeclare each package Medium = Water,
    p_start={2e4,3e4},
    level_start={-0.1,0},
    each Twall_start=300,
    diameter={1.4,1.2},
    length={4,3},
    V_hotwell={0.9,0.5},
    A_hotwell={1.8,1.1},
    each alpha=1e-6) "The second one starts with a full hotwell" annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h steam[2](
    redeclare each package Medium = Water,
    m_flow={0.35,0.5},
    h={2.5e6,2.45e6},
    each nPorts=1) annotation (Placement(transformation(extent={{-60,30},{-40,50}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h water[2](
    redeclare each package Medium = Water,
    m_flow={4,3},
    h={9e4,1.2e5},
    each nPorts=1) annotation (Placement(transformation(extent={{-60,-50},{-40,-30}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T coolant[2](
    redeclare each package Medium = Modelica.Media.Water.StandardWater,
    each m_flow=50,
    each T=290,
    each nPorts=1) annotation (Placement(transformation(extent={{60,30},{40,50}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet[2](
    redeclare each package Medium = Modelica.Media.Water.StandardWater,
    each p=2e5,
    each T=290,
    each nPorts=1) annotation (Placement(transformation(extent={{60,-50},{40,-30}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={condenser[1].medium.p/1e4,condenser[1].level,condenser[2].medium.p/1e4,condenser[2].level})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(steam.ports[1], condenser.feed);
  connect(water.ports[1], condenser.drain);
  connect(coolant.ports[1], condenser.feed_cool);
  connect(condenser.drain_cool, outlet.ports[1]);
  annotation (experiment(StopTime=200, Interval=1, Tolerance=1e-07, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the level of <code>TRANSFORM.Fluid.Volumes.Condenserold</code> where the water passes from the hotwell into the lying shell. Steam
enters at the top and cold water through the drain; the tubes take no heat.</p>
<p>x[1], x[2]: pressure (0.1 bar) and level of a condenser that starts 0.1 m below the top of its hotwell. x[3], x[4]: the same for one that starts at the
top of the hotwell.</p>
<p>Status: validated for the end of the run (reference: mass and energy of saturated water and steam in the whole vessel, IAPWS-IF97, and the area of a
circle segment, outside Modelica: 0.24307 bar and 0.2414 m, 0.7517 bar and 0.3220 m, met within 1e-4 and 0.2 mm).</p>
</html>"));
end Condenserold_HotwellFills;
