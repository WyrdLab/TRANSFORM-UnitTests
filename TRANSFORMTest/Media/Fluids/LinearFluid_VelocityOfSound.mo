within TRANSFORMTest.Media.Fluids;
model LinearFluid_VelocityOfSound "Expansion coefficient, compressibility and velocity of sound of a linear liquid"
  extends TRANSFORM.Icons.Example;
  package Medium = TRANSFORM.Media.Fluids.FLiNaK.LinearFLiNaK_pT;
  parameter SI.Time t_unit=1 "Unit of time";
  parameter SI.Pressure p=200e5 "Pressure";
  SI.Temperature T=700 + 400*time/t_unit "Temperature";
  Medium.ThermodynamicState state=Medium.setState_pT(p, T);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={Medium.isobaricExpansionCoefficient(state)/1e-4,Medium.isothermalCompressibility(state)/1e-10,
        Medium.velocityOfSound(state),Medium.specificHeatCapacityCv(state),Medium.isentropicExponent(state)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for functions of <code>TRANSFORM.Media.Interfaces.Fluids.PartialLinearFluid</code>, with FLiNaK at 200 bar from 700 to 1100 K.</p>
<p>x[1]: isobaric expansion coefficient [1e-4 1/K]. x[2]: isothermal compressibility [1e-10 1/Pa]. x[3]: velocity of sound [m/s]. x[4]: heat capacity at constant volume [J/(kg.K)].
x[5]: isentropic exponent.</p>
<p>Status: validated (reference: differences of the density equation, and the thermodynamic relations of the velocity of sound and of the heat capacities, outside Modelica).</p>
</html>"));
end LinearFluid_VelocityOfSound;
