within TRANSFORMTest.Fluid.Gravity;
model Gravity_Pipes_OwnValue
  "Static head of closed vertical pipes that set their own gravity"
  // As Gravity_Pipes, but systemTF has the gravity of the earth and every pipe sets g_n itself. This shows
  // that the pipes with a wall hand their g_n on to the pipe inside them.
  extends Gravity_Pipes(
    systemTF(g_n_start=Modelica.Constants.g_n, g_n=Modelica.Constants.g_n),
    pipe1(g_n=g),
    pipe2(g_n=g),
    pipe3(g_n=g),
    pipe4(g_n=g),
    pipe5(g_n=g),
    pipe6(g_n=g));
  annotation (experiment(StopTime=10, Interval=0.1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Regression test: a <code>g_n</code> set on a <code>GenericPipe</code> model replaces that of <code>TRANSFORM.Fluid.SystemTF</code>, also in the pipes with a wall.</p>
</html>"));
end Gravity_Pipes_OwnValue;
