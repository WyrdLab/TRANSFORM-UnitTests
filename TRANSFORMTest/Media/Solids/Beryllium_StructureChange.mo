within TRANSFORMTest.Media.Solids;
model Beryllium_StructureChange "Beryllium heated through its change of structure with a coarse tolerance"
  extends TRANSFORM.Icons.Example;
  TRANSFORM.HeatAndMassTransfer.Volumes.UnitVolume_withMedia beryllium(
    redeclare package Material = TRANSFORM.Media.Solids.Beryllium,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    T_start=1000,
    V=1e-3,
    Q_gen=4.5e4) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=1, x={beryllium.material.T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=100, Interval=1, Tolerance=1e-03, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test: a block of beryllium of 1 litre is heated evenly with 45 kW from 1000 K, through the change of structure at 1494 to 1560 K, which takes up 760 kJ/kg.</p>
<p>x[1]: temperature [K]. The coarse tolerance is on purpose. It lets the solver take steps long enough to pass over the change of structure and lose its heat, unless the material makes it stop there.</p>
<p>Status: validated (reference: energy balance, mass times enthalpy equals the heat supplied, solved for the temperature outside Modelica).</p>
</html>"));
end Beryllium_StructureChange;
