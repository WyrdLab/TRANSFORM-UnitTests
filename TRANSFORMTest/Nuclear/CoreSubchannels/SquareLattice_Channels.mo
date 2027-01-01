within TRANSFORMTest.Nuclear.CoreSubchannels;
model SquareLattice_Channels "Center, edge and corner channel of a square lattice whose pitch grows"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time t_end=1 "Length of the run";
  SI.Length pitch=0.012*(1 + 0.25*time/t_end) "Distance between pins";
  SI.Length gap=0.007*(1 + 0.5*time/t_end) "Distance from the outer pins to the wall";
  TRANSFORM.Nuclear.ClosureRelations.Geometry.Models.CoreSubchannels.SquareSubChannel channels[3](
    channelType={"Center","Edge","Corner"},
    each nRegions=2,
    each rs_outer={0.004,0.005},
    each length=2,
    each pitch=pitch,
    each gap_PW=gap);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={channels[1].crossArea,channels[2].crossArea,channels[3].crossArea,channels[1].dimension,channels[2].dimension,
        channels[3].dimension,channels[2].surfaceArea[1]*(1 + time/t_end),channels[3].surfaceArea[1]*(1 + time/t_end),{16,16,4}*channels.perimeter_duct})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>SquareSubChannel</code>: the three channels of a square lattice with pins of 10 mm, whose pitch grows from 12 to 15 mm and whose
distance to the wall from 7 to 10.5 mm.</p>
<p>x[1], x[2], x[3]: flow area at the center, edge and corner. x[4], x[5], x[6]: hydraulic diameter of the same, in which the wall counts as wetted. x[7], x[8]:
heated surface at the edge and in the corner over 2 m, multiplied by a factor that rises from 1 to 2. x[9]: part of the wall in all 36 channels of a box with 5 x 5 pins.</p>
<p>Status: validated (reference: areas and perimeters by hand; the channels of a whole box add up to the box without its pins).</p>
</html>"));
end SquareLattice_Channels;
