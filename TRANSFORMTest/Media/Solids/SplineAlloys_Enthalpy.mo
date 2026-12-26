within TRANSFORMTest.Media.Solids;
model SplineAlloys_Enthalpy "Enthalpy of solids from tables with a curve through every row"
  extends TRANSFORM.Icons.Example;
  package W = TRANSFORM.Media.Solids.Tungsten;
  package Mo = TRANSFORM.Media.Solids.Molybdenum;
  package Custom
    extends TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy_SplineBased(
      mediumName="Custom",
      T_min=250,
      T_max=1400,
      tableDensity=[300,5000; 1200,5000],
      tableHeatCapacity=[300,400; 500,450; 900,700; 1200,720],
      tableConductivity=[300,10; 1200,20]);
  end Custom;
  parameter SI.Time t_unit=1 "Unit of time";
  SI.Temperature T=260 + 1100*time/t_unit "Temperature";
  SI.SpecificEnthalpy h_mo=Mo.specificEnthalpy_T(T) "Enthalpy of molybdenum";
  Real dh_mo(unit="W/kg")=der(h_mo) "Its time derivative";
  TRANSFORM.HeatAndMassTransfer.Volumes.UnitVolume_withMedia block_w(
    redeclare package Material = W,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    T_start=W.T_reference,
    V=3e-3,
    Q_gen=2e7) "Tungsten that starts at its reference temperature" annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={W.specificEnthalpy_T(T),h_mo,dh_mo,Custom.specificEnthalpy_T(T),block_w.material.T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>PartialSimpleAlloy_SplineBased</code> and its materials tungsten and molybdenum.</p>
<p>x[1], x[2], x[4]: enthalpy of tungsten, molybdenum and a solid with a table of four rows, from 260 to 1360 K: zero at 298.15 K; the range of the table of four rows is left at both ends. x[3]: time derivative of
the enthalpy of molybdenum. x[5]: temperature of a block of tungsten that starts at <code>T_reference</code> and is heated with 20 MW.</p>
<p>Status: validated (reference: integrals of the curves and the energy balance, calculated outside Modelica).</p>
</html>"));
end SplineAlloys_Enthalpy;
