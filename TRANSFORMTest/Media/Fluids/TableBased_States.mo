within TRANSFORMTest.Media.Fluids;
model TableBased_States "States and enthalpy of liquids that are defined by tables"
  extends TRANSFORM.Icons.Example;
  package Liquid = TRANSFORM.Media.Interfaces.Fluids.TableBased (
      mediumName="Test liquid",
      TinK=true,
      T0=300,
      T_min=280,
      T_max=600,
      tableDensity=[300,1000; 400,900; 500,800],
      tableHeatCapacity=[300,1600; 400,1800; 500,2000],
      tableViscosity=[300,2e-3; 400,1e-3; 500,7e-4],
      tableConductivity=[300,0.5; 400,0.4; 500,0.3],
      tableVaporPressure=[300,1e3; 400,5e4; 500,5e5]) "Liquid with cp = 1000 + 2*T and d = 1300 - T";
  package Oil = TRANSFORM.Media.Fluids.Therminol_66.TableBasedTherminol66;
  parameter SI.Time t_unit=1 "Unit of time";
  parameter SI.Pressure p=40e5 "Pressure";
  SI.Temperature T=320 + 200*time/t_unit "Temperature";
  SI.Temperature T_oil=373.15 + 200*time/t_unit "Temperature of the oil";
  SI.SpecificEnthalpy h=5e4 + 3e5*time/t_unit "Specific enthalpy";
  SI.SpecificEntropy s=150 + 750*time/t_unit "Specific entropy";
  SI.SpecificEnthalpy h_oil=Oil.h_T(T_oil) "Specific enthalpy of the oil";
  Real dh_oil(unit="W/kg")=der(h_oil) "Its time derivative, from h_T_der";
  Liquid.ThermodynamicState state_pT=Liquid.setState_pT(p, T);
  Liquid.ThermodynamicState state_ph=Liquid.setState_ph(p, h);
  Liquid.ThermodynamicState state_ps=Liquid.setState_ps(p, s);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=10, x={Liquid.density(state_pT),state_ph.T,state_ps.T,Liquid.h_T(T),Liquid.h_pT(p, T),Liquid.h_pT(p, T, true),
      Oil.density_T(T_oil),h_oil,dh_oil,(state_pT.p + 2*state_ph.p + 3*state_ps.p)/1e5})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Test of functions of <code>TRANSFORM.Media.Interfaces.Fluids.TableBased</code> with a liquid whose tables, in K, are straight lines, and with Therminol 66, whose
tables are in degrees Celsius.</p>
<p>x[1]: density from <code>setState_pT</code>. x[2]: temperature from <code>setState_ph</code>. x[3]: temperature from <code>setState_ps</code>. x[4]: <code>h_T</code>. x[5], x[6]:
<code>h_pT</code> without and with the change of density with temperature. x[7], x[8]: <code>density_T</code> and <code>h_T</code> of Therminol 66 from 100 to 300 degC. x[9]: time derivative of this enthalpy, with 200 K/s, from <code>h_T_der</code>.
x[10]: pressures from <code>setState_pT</code>, <code>setState_ph</code> and <code>setState_ps</code> in bar, added with the factors 1, 2 and 3.</p>
<p>Status: validated (reference: integrals of the straight lines by hand; for Therminol 66 the table of the supplier, 1998, and the integral of its equation for the heat
capacity).</p>
</html>"));
end TableBased_States;
