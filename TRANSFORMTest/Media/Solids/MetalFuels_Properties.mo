within TRANSFORMTest.Media.Solids;
model MetalFuels_Properties "Uranium-zirconium and uranium-plutonium-zirconium against the equations of their sources and measurements"
  extends TRANSFORM.Icons.Example;
  package UZr = TRANSFORM.Media.Solids.UZr;
  package UPuZr = TRANSFORM.Media.Solids.UPuZr;
  package U6Zr = TRANSFORM.Media.Solids.UZr(mediumName="U6Zr", X_Zr=0.06);
  package D50 = TRANSFORM.Media.Solids.UPuZr(mediumName="U18Pu12Zr", X_Pu=0.184, X_Zr=0.115);
  package D54 = TRANSFORM.Media.Solids.UPuZr(mediumName="U15Pu10Zr", X_Pu=0.147, X_Zr=0.097);
  package R600 = TRANSFORM.Media.Solids.UPuZr(mediumName="UPuZr_600K", T_reference=600);
  parameter SI.Time t_unit=1 "Unit of time";
  SI.Temperature T=300 + 100*time/t_unit "Temperature, 300 to 1300 K";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=16, x={UZr.density(UZr.setState_T(T)),UZr.specificHeatCapacityCp(UZr.setState_T(T)),
        UZr.specificEnthalpy(UZr.setState_T(T))/1e3,UZr.thermalConductivity(UZr.setState_T(T)),UPuZr.density(UPuZr.setState_T(T)),
        UPuZr.specificHeatCapacityCp(UPuZr.setState_T(T)),UPuZr.specificEnthalpy(UPuZr.setState_T(T))/1e3,UPuZr.thermalConductivity(UPuZr.setState_T(T)),
        U6Zr.specificHeatCapacityCp(U6Zr.setState_T(T))*U6Zr.MM_const,D50.thermalConductivity(D50.setState_T(T)),D54.thermalConductivity(D54.setState_T(T)),
        U6Zr.density(U6Zr.setState_T(T)),D50.density(D50.setState_T(T)),D50.specificEnthalpy(D50.setState_T(T))/1e3,D50.thermalConductivity(D50.setState_T(T)),
        R600.specificEnthalpy(R600.setState_T(T))/1e3})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=10, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the metal fuels <code>UZr</code> and <code>UPuZr</code> from 300 to 1300 K, through their changes of structure.</p>
<p>x[1] to x[4]: density [kg/m3], heat capacity [J/(kg.K)], enthalpy above 298.15 K [kJ/kg] and conductivity [W/(m.K)] of U-10Zr. x[5] to x[8]: the same for U-15Pu-10Zr.
x[9]: molar heat capacity [J/(mol.K)] with 6 % zirconium by mass. x[10], x[11]: conductivity of U-18.4Pu-11.5Zr and U-14.7Pu-9.7Zr against measurements.</p>
<p>x[12]: density with 6 % zirconium. x[13] to x[15]: density, enthalpy and conductivity of U-18.4Pu-11.5Zr against the equations. x[16]: enthalpy of U-15Pu-10Zr above 600 K.</p>
<p>Status: validated (reference: equations of INL/EXT-15-36520 Rev. 3 and of the manual of SAS4A, calculated outside Modelica; measured values of
Takahashi 1989, Table 3, for x[9] and of INL/EXT-15-36520, Table 33, for x[10] and x[11]).</p>
</html>"));
end MetalFuels_Properties;
