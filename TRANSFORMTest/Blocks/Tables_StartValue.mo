within TRANSFORMTest.Blocks;
model Tables_StartValue "Tables that hold values, and a table read once for a start value"
  extends TRANSFORM.Icons.Example;
  import Modelica.Blocks.Types.Smoothness;
  import Modelica.Blocks.Types.Extrapolation;
  parameter SI.Time t_end=1 "Length of the run";
  parameter Real data[:, :]=[0, 1, 10; 2, 5, 30; 4, 6, 90] "Two curves over the first column";
  TRANSFORM.Blocks.DataTable_Inputs inputs(table={{1 + time/t_end,2},{3,4*time/t_end},{5,6}});
  TRANSFORM.Blocks.IntegerTable integers(table={{1,20},{3,40},{5,60}});
  TRANSFORM.Blocks.StringTable strings(table={{"water","steam"},{"helium","air"}});
  TRANSFORM.Blocks.Tables.CombiTable1Ds_start linear(
    u_start=2.5,
    table=data,
    columns={3,2}) "Between two points, columns exchanged";
  TRANSFORM.Blocks.Tables.CombiTable1Ds_start step(
    u_start=3,
    table=data,
    smoothness=Smoothness.ConstantSegments) "Value of the point below";
  TRANSFORM.Blocks.Tables.CombiTable1Ds_start beyond(u_start=5, table=data) "Beyond the last point, on the line through the last two";
  TRANSFORM.Blocks.Tables.CombiTable1Ds_start held(
    u_start=5,
    table=data,
    extrapolation=Extrapolation.HoldLastPoint) "Beyond the last point, held";
  Real y(start=linear.y_start[1], fixed=true) "Starts at the value of the table";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=8, x={sum(inputs.table[:, 1]) - sum(inputs.table[:, 2]),integers.table[3, 1]*integers.table[2, 2]*(1 + time/t_end),
        (if strings.table[2, 1] == "helium" and strings.table[1, 2] == "steam" then 1 else 0)*(1 + time/t_end),y,linear.y_start[2]*(1 + time/t_end),step.y_start[2]*(1 + time/t_end),
        beyond.y_start[1]*(1 + time/t_end),held.y_start[2]*(1 + time/t_end)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  der(y) = 3/t_end;
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>DataTable_Inputs</code>, <code>IntegerTable</code>, <code>StringTable</code> and <code>Tables.CombiTable1Ds_start</code> of
<code>TRANSFORM.Blocks</code>. Values that do not change during a run are multiplied by a factor that rises from 1 to 2.</p>
<p>x[1]: first column less second column of a table that changes. x[2]: two entries of the integer table, multiplied. x[3]: 1 if two texts stand at their
places. x[4]: a state that starts at a value of a table and rises by 3. x[5]: the other column of this table. x[6]: a table with steps. x[7], x[8]: a point
beyond the table, extrapolated and held.</p>
<p>Status: validated (reference: interpolation by hand).</p>
</html>"));
end Tables_StartValue;
