within TRANSFORMTest.Fluid.Gravity;
model Gravity_Tanks_OwnValue
  "Pressure at the bottom of closed tanks that set their own gravity"
  // As Gravity_Tanks, but systemTF has the gravity of the earth and every tank sets its gravity itself. This
  // shows that the thermocline hands its g_n and g_n_start on to the two tanks inside it.
  extends Gravity_Tanks(
    systemTF(g_n_start=Modelica.Constants.g_n, g_n=Modelica.Constants.g_n),
    tank(g_n=g, g_n_start=g_start),
    tank_1Port(g_n=g, g_n_start=g_start),
    dumpTank(g_n=g),
    thermocline(g_n=g, g_n_start=g_start),
    pressurizer(g_n=g));
  annotation (experiment(StopTime=10, Interval=0.1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: a <code>g_n</code> and <code>g_n_start</code> set on a tank replace those of <code>TRANSFORM.Fluid.SystemTF</code>, also in the two zones of the thermocline.</p>
</html>"));
end Gravity_Tanks_OwnValue;
