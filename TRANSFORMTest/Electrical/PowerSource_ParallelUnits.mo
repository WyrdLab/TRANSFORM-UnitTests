within TRANSFORMTest.Electrical;
model PowerSource_ParallelUnits "Four equal units and a load on a boundary that sets the frequency"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time t_end=1 "Length of the run";
  TRANSFORM.Electrical.Sources.PowerSource unit(use_port=true, W_input=2e6*(1 - 1.5*time/t_end)) "One of the units, first gives and then takes power";
  TRANSFORM.Electrical.parallelElecPower units(nParallel=4);
  TRANSFORM.Electrical.Sources.PowerSource load(W=-3e5);
  TRANSFORM.Electrical.Sources.FrequencySource boundary(use_port=true, f_input=50*(1 + 0.1*time/t_end)/t_end);
  TRANSFORM.Electrical.Sources.FrequencySource fixed(f=50) "Constant frequency";
  TRANSFORM.Electrical.Sources.PowerSource single(W=1e5) "On the boundary with constant frequency";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={boundary.port.W,units.singleFlow.W,unit.port.f,single.port.f*(1 + time/t_end),fixed.port.W*(1 + time/t_end)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(unit.port, units.parallelFlow);
  connect(units.singleFlow, boundary.port);
  connect(load.port, boundary.port);
  connect(single.port, fixed.port);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>PowerSource</code>, <code>FrequencySource</code> and <code>parallelElecPower</code> of <code>TRANSFORM.Electrical</code>.</p>
<p>x[1]: power into the boundary, that of four units less the load. x[2]: power into the port for all units, negative while they generate. x[3]: frequency at the
port of one unit, that of the boundary. x[4], x[5]: frequency of a second source with a constant boundary and power into that boundary, both multiplied by a
factor that rises from 1 to 2.</p>
<p>Status: validated (reference: power balance by hand).</p>
</html>"));
end PowerSource_ParallelUnits;
