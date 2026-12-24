within TRANSFORMTest.Media.Fluids;
model TableBased_Entropy "Entropy of liquids whose tables are in degrees Celsius"
  extends TRANSFORM.Icons.Example;
  package Oil = TRANSFORM.Media.Fluids.Therminol_66.TableBasedTherminol66;
  package Cubic = TRANSFORM.Media.Interfaces.Fluids.TableBased (
      mediumName="Test liquid",
      TinK=false,
      T0=293.15,
      T_min=273.15,
      T_max=673.15,
      npol=1,
      npolHeatCapacity=3,
      tableDensity=[0,1000; 200,800; 400,600],
      tableHeatCapacity=[0,1500; 100,1950; 200,2540; 300,3330; 400,4380],
      tableViscosity=[0,2e-3; 200,1e-3; 400,7e-4],
      tableConductivity=[0,0.5; 200,0.4; 400,0.3],
      tableVaporPressure=[0,1e3; 200,5e4; 400,5e5]) "Liquid with cp = 1500 + 4*t + 4e-3*t^2 + 1e-5*t^3, t in degC";
  parameter SI.Time t_unit=1 "Unit of time";
  parameter SI.Pressure p=2e5 "Pressure";
  SI.Temperature T=300 + 300*time/t_unit "Temperature";
  SI.SpecificEntropy s=200 + 1500*time/t_unit "Specific entropy";
  SI.SpecificEntropy s_cubic=Cubic.s_T(T) "Specific entropy of the second liquid";
  Real ds(unit="W/(kg.K)")=der(s_cubic) "Its time derivative, from s_T_der";
  Real inverse_K[2]=Oil.invertTemp({300,400 + 100*time/t_unit}, true) "From temperatures in K";
  Real inverse_C[2]=Oil.invertTemp({30,100*time/t_unit}, false) "From temperatures in degC";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={Oil.s_T(T) - Oil.s_T(300),s_cubic,Cubic.temperature(Cubic.setState_ps(p, s)),
      inverse_K[2]/1e-3,inverse_C[2]/1e-3,ds})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of <code>s_T</code>, <code>setState_ps</code> and <code>invertTemp</code> of <code>TRANSFORM.Media.Interfaces.Fluids.TableBased</code> with tables in degrees Celsius.</p>
<p>x[1]: rise of the entropy of Therminol 66 from 300 K to the temperature, which goes to 600 K. x[2], x[3]: entropy, and temperature from entropy, of a liquid whose heat capacity
is a polynomial of the third degree. x[4], x[5]: inverse of temperatures in K and in degrees Celsius, in 1e-3 1/K.
x[6]: time derivative of x[2], with 300 K/s.</p>
<p>Status: validated (reference: integral of cp/T, calculated numerically outside Modelica, for Therminol 66 with the equation of the supplier).</p>
</html>"));
end TableBased_Entropy;
