within TRANSFORMTest.Nuclear.CoreSubchannels;
model TriangularLattice_Channels "Center, edge and corner channel of a triangular lattice, bare and with wires, in a hexagonal duct that they fill"
  extends TRANSFORM.Icons.Example;
  package CoreGeometry = TRANSFORM.Nuclear.ClosureRelations.Geometry.Models.CoreSubchannels;
  SI.Length pitch=0.012*(1 + 0.25*time) "Distance between pins";
  SI.Length gap=0.007*(1 + 0.5*time) "Distance from the outer pins to the wall";
  CoreGeometry.TriangularSubChannel bare[3](
    channelType={"Center","Edge","Corner"},
    each nRegions=2,
    each rs_outer={0.004,0.005},
    each length=2,
    each pitch=pitch,
    each gap_PW=gap);
  CoreGeometry.TriangularSubChannel wired[3](
    channelType={"Center","Edge","Corner"},
    each rs_outer={0.005},
    each pitch=pitch,
    each gap_PW=gap,
    each D_wireWrap=0.0018,
    each lead_wireWrap=0.2);
  CoreGeometry.TriangularSubChannel touching(
    channelType="Edge",
    rs_outer={0.005},
    pitch=0.01 + touching.D_wireWrap,
    D_wireWrap=0.001*(1 + time),
    lead_wireWrap=0.3) "The wires fill the gaps between the pins and, by default, that at the wall";
  CoreGeometry.Assembly duct(
    assemblyType="Hexagonal",
    width_FtoF_inner=2*(2*pitch*sqrt(3)/2 + gap),
    nPins=19,
    length=2,
    rs_outer={0.005}) "Duct with two rings of pins around the center pin";
  Real n[3]={24,12,6} "Number of channels of each kind in this duct";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=12, x={bare[1].crossArea,bare[2].crossArea,bare[3].crossArea,bare[1].dimension,bare[2].dimension,bare[3].dimension,
        n*bare.crossArea/duct.crossArea*(1 + time),n*bare.surfaceArea[1]/duct.surfaceArea[1]*(1 + time),n*wired.crossArea,n*wired.perimeter,n*bare.perimeter_duct,touching.crossArea})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>TriangularSubChannel</code>: the three channels of a triangular lattice with pins of 10 mm, whose pitch grows from 12 to 15 mm and whose distance to the wall from 7 to 10.5 mm.</p>
<p>x[1], x[2], x[3]: flow area at the center, edge and corner. x[4], x[5], x[6]: hydraulic diameter of the same, in which the wall counts as wetted. x[7], x[8]: flow area and heated surface of all 42 channels between 19
pins over those of the hexagonal duct from <code>Assembly</code>, multiplied by a factor that rises from 1 to 2. x[9]: flow area of the 42 channels when each pin carries a wire of 1.8 mm. x[10]: wetted perimeter of the same. x[11]: part of the wall in all 42 channels. x[12]: flow area of an edge channel between wired pins that touch each other and the wall, with wires of 1 to 2 mm.</p>
<p>Status: validated (reference: areas and perimeters by hand; the channels of a whole duct add up to the duct without its pins).</p>
</html>"));
end TriangularLattice_Channels;
