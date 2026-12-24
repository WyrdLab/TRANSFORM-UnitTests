within TRANSFORMTest.Nuclear.CoreSubchannels;
model Regions_NominalPower "Examples of the core channels: at nominal power until the control rod moves, and again after it is back"
  extends TRANSFORM.Icons.Example;
  TRANSFORM.Nuclear.CoreSubchannels.Examples.Regions_1_Test fuel "Bare fuel, 1 MW" annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  TRANSFORM.Nuclear.CoreSubchannels.Examples.Regions_2_Test clad "Fuel and cladding, 1 GW" annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Nuclear.CoreSubchannels.Examples.Regions_3_Test gap "Fuel, gap and cladding, 1 GW" annotation (Placement(transformation(extent={{40,-10},{60,10}})));
  parameter SI.Power Q_unit=1e6;
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={fuel.coreSubchannel.kinetics.Q_total/Q_unit,clad.coreSubchannel.kinetics.Q_total/Q_unit,gap.coreSubchannel.kinetics.Q_total/Q_unit,
        clad.coreSubchannel.coolantSubchannel.mediums[4].T,gap.coreSubchannel.coolantSubchannel.mediums[4].T,clad.coreSubchannel.kinetics.Q_total/clad.coreSubchannel.fuelModel.nParallel})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1000, Interval=1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the examples of <code>TRANSFORM.Nuclear.CoreSubchannels</code>. The cores start in a steady state at their nominal power. A control rod adds a reactivity of 0.001 at 100 s, which is taken back at 250 s.</p>
<p>x[1], x[2], x[3]: power in MW of the cores with bare fuel, with fuel and cladding, and with fuel, gap and cladding: nominal until 100 s, and for the last two again at 1000 s. At 101 and 102 s the first one
follows the kinetics without feedback, because its temperatures have hardly moved. x[4], x[5]: water temperature in the last volume of the last two. x[6]: power per fuel pin in W of the second.</p>
<p>Status: validated (reference: nominal power; point kinetics integrated separately; energy balance of the water with the steam tables).</p>
</html>"));
end Regions_NominalPower;
