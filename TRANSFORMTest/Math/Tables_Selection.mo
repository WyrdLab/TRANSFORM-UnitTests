within TRANSFORMTest.Math;
model Tables_Selection "Interpolation in two directions, and functions that find, select, exchange and compare elements"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time t_ref=1 "Unit of time";
  parameter Real x_table[3]={0,2,5} "Rows of the table";
  parameter Real y_table[4]={-1,1,2,4} "Columns of the table";
  parameter Real data[3,4]=[1,3,-2,6; 8,0,5,7; -4,2,9,12] "Table";
  Real s=time/t_ref "Input, from 0 to 1";
  Real x=6*s - 0.5 "Row value, beyond both ends of the table";
  Real y=5 - 7*s "Column value, beyond both ends of the table";
  final parameter Integer places[4]={TRANSFORM.Math.findPlace(e, {1,3,7,9.5,11}) for e in {0.2,2,9.9,30}} "Number of elements below 0.2, 2, 9.9 and 30";
  final parameter Integer equal[4]={TRANSFORM.Math.findPlace(e, {1,3,7,9.5,11}) for e in {1,7,9.5,11}} "Places of values that are in the list";
  final parameter Integer inside[3]=TRANSFORM.Math.indexFilter({6,2,4,8,3}, {3,6,8}, true) "Elements that are in the second list";
  final parameter Integer outside[2]=TRANSFORM.Math.indexFilter({6,2,4,8,3}, {3,6,8}, false) "Elements that are not";
  final parameter Integer different[5]=TRANSFORM.Math.xor({1,0,1,0,0}, {0,0,1,1,1}) "1 where two lists differ";
  Real exchanged[5]=TRANSFORM.Math.replaceArrayValues({1.5,2,3,4,5}, {4,1}, {-1 - s,7*s}) "Fourth and first value exchanged";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={TRANSFORM.Math.interpolate2D(x_table, y_table, data, x, y),TRANSFORM.Math.interpolate2D(x_table, y_table, data, x, y, true),
      {1000,100,10,1}*places,{100,10,1}*inside,{10,1}*outside,{10000,1000,100,10,1}*different,exchanged[1],exchanged[3] + 10*exchanged[4],{1000,100,10,1}*equal})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Math.interpolate2D</code>, <code>findPlace</code>, <code>indexFilter</code>, <code>xor</code> and <code>replaceArrayValues</code>.</p>
<p>x[1], x[2]: value of a 3 x 4 table along a line that begins and ends outside it, with extrapolation and with the value at the edge held. x[3] to x[6]: lists of
whole numbers, written as the digits of one number. x[3]: how many elements of a rising list lie below 0.2, 2, 9.9 and 30: 0, 1, 4 and 5. x[4], x[5]: the elements 6, 8, 3 of a list that are
in a second one, and 2, 4, which are not. x[6]: 1, 0, 0, 1, 1 where two lists of zeros and ones differ. x[7]: a value that was exchanged. x[8]: one that was not, plus ten times another
that was. x[9]: places of the first, third, fourth and last element of the rising list of x[3], searched by their values: 1, 3, 4, 5.</p>
<p>Status: validated (reference: by hand).</p>
</html>"));
end Tables_Selection;
