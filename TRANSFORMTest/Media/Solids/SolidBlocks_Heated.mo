within TRANSFORMTest.Media.Solids;
model SolidBlocks_Heated "Blocks of metal fuel, boron carbide, concrete and beryllium, heated with constant power"
  extends TRANSFORM.Icons.Example;
  TRANSFORM.HeatAndMassTransfer.Volumes.UnitVolume_withMedia uzr(
    redeclare package Material = TRANSFORM.Media.Solids.UZr,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    V=1e-3,
    Q_gen=3e4) "Goes through the changes of structure at 940 to 1000 K" annotation (Placement(transformation(extent={{-60,20},{-40,40}})));
  TRANSFORM.HeatAndMassTransfer.Volumes.UnitVolume_withMedia upuzr(
    redeclare package Material = TRANSFORM.Media.Solids.UPuZr,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    V=1e-3,
    Q_gen=3e4) "Goes through the changes of structure at 873 to 923 K" annotation (Placement(transformation(extent={{20,20},{40,40}})));
  TRANSFORM.HeatAndMassTransfer.Volumes.UnitVolume_withMedia b4c(
    redeclare package Material = TRANSFORM.Media.Solids.B4C,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    V=1e-3,
    Q_gen=6e4) annotation (Placement(transformation(extent={{-60,-40},{-40,-20}})));
  TRANSFORM.HeatAndMassTransfer.Volumes.UnitVolume_withMedia concrete(
    redeclare package Material = TRANSFORM.Media.Solids.Concrete,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    V=1e-3,
    Q_gen=2e4) annotation (Placement(transformation(extent={{20,-40},{40,-20}})));
  TRANSFORM.HeatAndMassTransfer.Volumes.UnitVolume_withMedia beryllium(
    redeclare package Material = TRANSFORM.Media.Solids.Beryllium,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    T_start=1400,
    V=1e-3,
    Q_gen=1.8e4) "Goes into the change of structure at 1494 to 1560 K" annotation (Placement(transformation(extent={{-20,-80},{0,-60}})));
  // Each region starts with an event. Without the events the solver can step over the heat of the change of structure
  Real regions=111 + sum({(if uzr.material.above[i] then 1 else 0) + (if upuzr.material.above[i] then 10 else 0) + (if beryllium.material.above[i] then 100 else 0) for i in 1:3}) "Regions of the three materials that change their structure";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={uzr.material.T,upuzr.material.T,b4c.material.T,concrete.material.T,beryllium.material.T,regions})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=100, Interval=0.5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test: five blocks of 1 litre are heated evenly with 18 to 60 kW, from 25 &deg;C, beryllium from 1400 K.</p>
<p>x[1] to x[5]: temperature [K] of U-10Zr, U-15Pu-10Zr, boron carbide, concrete and beryllium. x[6]: number of the region of U-10Zr, of U-15Pu-10Zr times 10 and of beryllium times 100. The solver has to stop at every start of a region; otherwise it can pass over the heat of a change of structure.</p>
<p>Status: validated (reference: energy balance, mass at 25 &deg;C times enthalpy equals the heat supplied, solved for the temperature outside Modelica; the regions follow from these temperatures).</p>
</html>"));
end SolidBlocks_Heated;
