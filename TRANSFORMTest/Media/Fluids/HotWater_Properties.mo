within TRANSFORMTest.Media.Fluids;
model HotWater_Properties "Density and viscosity of hot water against IAPWS"
  extends TRANSFORM.Icons.Example;
  package Medium = TRANSFORM.Media.Fluids.Water.LinearWaterHot_pT;
  parameter SI.Time t_unit=1 "Unit of time";
  SI.Temperature T=300 + 100*time/t_unit "Temperature, 300 to 600 K";
  SI.Pressure p=10e6 + 4e6*time/t_unit "Pressure, 10 to 22 MPa";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={TRANSFORM.Media.Fluids.Water.Utilities_WaterHot.d_T(T),
        TRANSFORM.Media.Fluids.Water.Utilities_WaterHot.eta_T(T)/1e-6,
        Medium.dynamicViscosity(Medium.setState_pT(15.5e6, T))/1e-6,
        Medium.density(Medium.setState_pT(p, 550))})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=3, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the functions of hot liquid water at 15.5 MPa from 300 to 600 K, and for its compressibility.</p>
<p>x[1]: density from <code>Utilities_WaterHot.d_T</code> [kg/m3], x[2]: viscosity from <code>Utilities_WaterHot.eta_T</code>, x[3]: from <code>LinearWaterHot_pT</code>, both in 1e-6 Pa.s. x[4]: density of <code>LinearWaterHot_pT</code> at 550 K from 10 to 22 MPa [kg/m3].</p>
<p>Status: validated (reference: IAPWS-IF97 and IAPWS 2008 for the viscosity, calculated with the Python package iapws).</p>
</html>"));
end HotWater_Properties;
