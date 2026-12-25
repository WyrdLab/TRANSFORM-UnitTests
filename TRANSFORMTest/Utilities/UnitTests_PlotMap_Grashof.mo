within TRANSFORMTest.Utilities;
model UnitTests_PlotMap_Grashof "Verdict of the UnitTests block, logarithmic plot maps and the Grashof number"
  extends TRANSFORM.Icons.Example;
  import TRANSFORM.Utilities.ErrorAnalysis.UnitTests;
  import TRANSFORM.Utilities.Visualizers.PlotMap;
  UnitTests always(n=2, x={3,4.2}, x_reference={3,4}, errorCalcs=true, errorExpected=0.1) "Error from the first moment on";
  UnitTests transient(n=2, x={3,4 + 10*exp(-20*time)}, x_reference={3,4}, errorCalcs=true, errorExpected=0.1, t_check=0.5) "Error only before t_check";
  UnitTests late(n=2, x={3,if time > 0.7 and time < 0.8 then 5 else 4}, x_reference={3,4}, errorCalcs=true, errorExpected=0.1, t_check=0.5) "Error for a while after t_check";
  UnitTests waiting(n=2, x={3,4.2}, x_reference={3,4}, errorCalcs=true, errorExpected=0.1, t_check=0.5) "Error all the time, counts from t_check on";
  PlotMap.PlotMap_2D_2points map(x_scale={0.01,100}, y_scale={1,1e4}, x_scale_2={2,200}, y_scale_2={0.1,1000}, log_scale={true,true}, x=10^(4*time - 2), y=100, x_2=20, y_2=10^(4*time - 1));
  PlotMap.PlotMap_2D map_0(x_scale={0,99}, y_scale={1,100}, log_scale={true,true}, x=9, y=10) "x-axis from 0";
  Real Gr=TRANSFORM.Utilities.CharacteristicNumbers.GrashofNumber_buoyancy(beta=1/325, dT=50, L=0.5, rho=1.0877, mu=1.963e-5);
  Real Gr_cold=TRANSFORM.Utilities.CharacteristicNumbers.GrashofNumber_buoyancy(beta=1/325, dT=-50, L=0.5, rho=1.0877, mu=1.963e-5);
  Real Ja=TRANSFORM.Obsolete.Utilities.CharacteristicNumbers.GrashofNumber(x=1, Pr=1, T_wall=390, cp=4200, Ts=380, Tsat=370, h_fg=2.1e6);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=11, x={if always.allPassed then 1 else 0,if transient.allPassed then 1 else 0,if late.allPassed then 1 else 0,map.x_scaled,map.x_scaled_2,map.y_scaled_2,map_0.x_scaled,Gr,if waiting.allPassed then 1 else 0,Gr_cold,Ja})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>ErrorAnalysis.UnitTests</code>, the plot maps and <code>CharacteristicNumbers.GrashofNumber_buoyancy</code>.</p>
<p>x[1] to x[3]: 1 while <code>allPassed</code> is true, for an error that is there all the time, one that dies out before <code>t_check</code> and one that
comes for a while after it. x[4] to x[6]: position of two dots on logarithmic axes, as a fraction of the axis. x[7]: the same on an
x-axis from 0. x[8]: Grashof number of a wall of 0.5 m in air, 50 K warmer than the air. x[9]: as x[1], for an error that is there
all the time but counts from 0.5 s on. x[10]: as x[8], for a wall that is 50 K colder. x[11]: the obsolete <code>GrashofNumber</code>, which returns the
Jakob number.</p>
<p>Status: validated (reference: logarithms and Gr = g*beta*dT*L^3*rho^2/mu^2, by hand).</p>
</html>"));
end UnitTests_PlotMap_Grashof;
