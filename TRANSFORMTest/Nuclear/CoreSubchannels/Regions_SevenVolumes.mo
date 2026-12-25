within TRANSFORMTest.Nuclear.CoreSubchannels;
model Regions_SevenVolumes "Core channel with seven volumes: equal shares of the power and a sine shape"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater;
  constant Real pi=Modelica.Constants.pi;
  parameter Real sine[7]={sin(pi*(i - 0.5)/7)/sum(sin(pi*(k - 0.5)/7) for k in 1:7) for i in 1:7} "Shares of the power";
  model Core "100 channels, heated from 300 K"
    extends TRANSFORM.Nuclear.CoreSubchannels.Regions_1(
      redeclare package Medium = Modelica.Media.Water.ConstantPropertyLiquidWater,
      redeclare package Material_1 = TRANSFORM.Media.Solids.CustomSolids.Lambda_10_d_7990_cp_500,
      redeclare model Geometry = TRANSFORM.Nuclear.ClosureRelations.Geometry.Models.CoreSubchannels.Generic (
          nV=7,
          crossArea=5e-4,
          perimeter=0.12,
          length=2,
          nPins=4,
          rs_outer={0.0045}),
      nParallel=100,
      specifyPower=true,
      p_a_start=2e5,
      T_a_start=300,
      T_start_1=300,
      m_flow_a_start=50,
      Teffref_fuel=300,
      Teffref_coolant=300,
      energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
      energyDynamics_fuel=Modelica.Fluid.Types.Dynamics.FixedInitial);
  end Core;
  Core equal;
  Core shaped(SF_start_power=sine);
  Modelica.Fluid.Sources.MassFlowSource_T inlet[2](
    redeclare each package Medium = Medium,
    each nPorts=1,
    each m_flow=50,
    each T=300);
  Modelica.Fluid.Sources.Boundary_pT outlet[2](
    redeclare each package Medium = Medium,
    each nPorts=1,
    each p=1.9e5,
    each T=300);
  inner TRANSFORM.Fluid.SystemTF systemTF;
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={equal.coolantSubchannel.mediums[1].T - 300,equal.coolantSubchannel.mediums[7].T - 300,shaped.coolantSubchannel.mediums[1].T - 300,
        shaped.coolantSubchannel.mediums[4].T - 300,shaped.coolantSubchannel.mediums[7].T - 300})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(inlet[1].ports[1], equal.port_a);
  connect(inlet[2].ports[1], shaped.port_a);
  connect(equal.port_b, outlet[1].ports[1]);
  connect(shaped.port_b, outlet[2].ports[1]);
  annotation (experiment(StopTime=200, Interval=2, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the split of the power in <code>CoreSubchannels.Regions_1</code> with seven volumes, a number whose equal shares add up to one only within rounding. A fission
power of 1 MW heats fuel and water from 300 K to a steady state.</p>
<p>x[1], x[2]: rise of the water temperature above the inlet in the first and last volume, with equal shares. x[3], x[4], x[5]: in the volumes 1, 4 and 7 with a sine shape.</p>
<p>Status: validated (reference: energy balance of the water, by hand).</p>
</html>"));
end Regions_SevenVolumes;
