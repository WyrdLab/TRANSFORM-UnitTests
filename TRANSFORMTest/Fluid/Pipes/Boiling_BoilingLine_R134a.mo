within TRANSFORMTest.Fluid.Pipes;
model Boiling_BoilingLine_R134a "Volumes of a heated vertical pipe with R134a pass the boiling line at a tolerance of 1e-4"
  extends Condensing_BoilingLine(
    redeclare package Medium = TRANSFORM.Media.Fluids.R134a.R134a_ph,
    p=8e5,
    T_in=290,
    L=4,
    q=-1.5e4);
  annotation (
    experiment(StopTime=300, Interval=0.5, Tolerance=1e-04, __Dymola_Algorithm="Dassl"),
    __OpenModelica_simulationFlags(noHomotopyOnFirstTry="()"),
    Documentation(info="<html>
<p>Validation test of a vertical pipe in which R134a boils, at the default tolerance of 1e-4. It is the pipe of <a href=\"modelica://TRANSFORMTest.Fluid.Pipes.Condensing_BoilingLine\">Condensing_BoilingLine</a>, 4 m long. Liquid at 8 bar and 290 K enters the bottom, and the wall is heated with up to 15 kW/m2, so that the volumes pass the boiling line one after the other.</p>
<p>The functions of the medium must start no event when the phase changes. When they do, the run stands still in Dymola.</p>
<p>x[1] to x[5] are those of Condensing_BoilingLine. The enthalpy given up, x[1], is negative here, and the wall, x[3] and x[4], is q/alpha = 7.5 K warmer than the boiling point.</p>
<p>Status: validated for x[1] to x[4] at 300 s (reference: heat and mass balance, saturation temperature of CoolProp), regression-locked otherwise.</p>
</html>"));
end Boiling_BoilingLine_R134a;
