within TRANSFORMTest.Utilities;
model PrintToFile_Lines "Lines that printToFile writes, read back from the file"
  extends TRANSFORM.Icons.Example;
  constant String fileName="PrintToFile_Lines.txt" "File in the folder of the run";
  parameter SI.Time t_ref=1 "Unit of time";
  impure function readBack "Counts the lines after time 0 and adds up their two numbers"
    extends Modelica.Icons.Function;
    input String fileName;
    output Real result[3] "Lines, sum of the times, sum of the values";
  protected
    String line;
    Integer comma;
    Real t;
    Real t_last=0;
  algorithm
    result := zeros(3);
    for i in 1:Modelica.Utilities.Streams.countLines(fileName) loop
      line := Modelica.Utilities.Streams.readLine(fileName, i);
      comma := Modelica.Utilities.Strings.find(line, ",");
      t := Modelica.Utilities.Strings.scanReal(Modelica.Utilities.Strings.substring(line, 1, comma - 1));
      // An event writes the same line twice
      if t > t_last then
        result := result + {1,t,Modelica.Utilities.Strings.scanReal(Modelica.Utilities.Strings.substring(line, comma + 1, Modelica.Utilities.Strings.length(line)))};
        t_last := t;
      end if;
    end for;
  end readBack;
  TRANSFORM.Utilities.printToFile print(x=3*(time/t_ref)^2 - 20, dtime=2, fileName=fileName)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  discrete Real result[3](each start=0, each fixed=true) "Lines, sum of the times, sum of the values";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x=result)
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  when time >= 9.5*t_ref then
    result = readBack(fileName);
  end when;
initial algorithm
  Modelica.Utilities.Files.removeFile(fileName);
  annotation (experiment(StopTime=10, Interval=0.25, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Utilities.printToFile</code> with a line every 2 s. At 9.5 s the file is read back.</p>
<p>x[1]: number of lines after time 0. x[2]: sum of their times. x[3]: sum of their values.</p>
<p>Status: validated (reference: by hand, the lines of 2, 4, 6 and 8 s).</p>
</html>"));
end PrintToFile_Lines;
