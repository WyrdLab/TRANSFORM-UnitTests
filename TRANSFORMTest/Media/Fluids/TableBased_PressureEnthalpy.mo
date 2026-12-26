within TRANSFORMTest.Media.Fluids;
model TableBased_PressureEnthalpy "A liquid defined by tables whose enthalpy depends on the pressure"
  extends TRANSFORM.Icons.Example;
  package Liquid = TRANSFORM.Media.Interfaces.Fluids.TableBased (
      mediumName="Test liquid",
      enthalpyOfT=false,
      TinK=true,
      T0=300,
      T_min=280,
      T_max=600,
      tableDensity=[300,1000; 400,900; 500,800],
      tableHeatCapacity=[300,1600; 400,1800; 500,2000],
      tableViscosity=[300,2e-3; 400,1e-3; 500,7e-4],
      tableConductivity=[300,0.5; 400,0.4; 500,0.3],
      tableVaporPressure=[300,1e3; 400,5e4; 500,5e5]) "Liquid with cp = 1000 + 2*T and d = 1300 - T";
  parameter SI.Time t_unit=1 "Unit of time";
  parameter SI.Pressure p=300e5 "Pressure";
  SI.Temperature T=320 + 200*time/t_unit "Temperature";
  Liquid.BaseProperties medium;
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={medium.h/1e3,Liquid.specificEnthalpy(medium.state)/1e3,Liquid.specificInternalEnergy(medium.state)/1e3,
        Liquid.temperature(Liquid.setState_phX(p, medium.h, Liquid.reference_X))})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  medium.p = p;
  medium.T = T;
  annotation (experiment(StopTime=1, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of <code>TRANSFORM.Media.Interfaces.Fluids.TableBased</code> with <code>enthalpyOfT = false</code>, for a liquid whose tables are straight lines, at 300 bar.</p>
<p>x[1], x[2]: specific enthalpy from the model of the medium and from the function [kJ/kg]. x[3]: specific internal energy from the function [kJ/kg]. x[4]: temperature from the pressure and the
enthalpy of the model.</p>
<p>Status: validated (reference: <code>dh = cp*dT + (1 + T/d*dd/dT)/d*dp</code> integrated by hand).</p>
</html>"));
end TableBased_PressureEnthalpy;
