within TRANSFORMTest.Nuclear;
model Assembly_PowerProfile "Flow area and surfaces of fuel assemblies in a square and in a hexagonal duct, and a power that is split into shares"
  extends TRANSFORM.Icons.Example;
  package G = TRANSFORM.Nuclear.ClosureRelations.Geometry.Models.CoreSubchannels;
  parameter SI.Time t_ref=1 "Unit of time";
  Real s=time/t_ref "Input, from 0 to 1";
  G.Assembly square(
    nRegions=2,
    nPins=60,
    nPins_nonFuel=4,
    rs_outer={0.0041,0.0048},
    length=3,
    width_FtoF_inner=0.11 + 0.02*s) "Without wire" annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  G.Assembly hexagonal(
    assemblyType="Hexagonal",
    nRegions=1,
    nPins=61,
    nPins_nonFuel=6.5,
    rs_outer={0.003 + 0.0005*s},
    D_wireWrap=0.0011,
    length=1.2,
    width_FtoF_inner=0.075) "With wire around the fuel pins" annotation (Placement(transformation(extent={{-20,-10},{0,10}})));
  TRANSFORM.Nuclear.PowerProfiles.GenericPowerProfile profile(nNodes=4, Q_shape={0.15,0.35,0.3,0.2}) annotation (Placement(transformation(extent={{40,-10},{60,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={square.crossArea,square.perimeter,square.dimension,square.surfaceArea[1],hexagonal.crossArea,hexagonal.perimeter,hexagonal.surfaceArea[1],
      profile.Q_totalshaped[2],profile.Q_totalshaped[4]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  profile.Q_total = 5e6*(1 - 1.2*s);
  annotation (experiment(StopTime=1, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Nuclear.ClosureRelations.Geometry.Models.CoreSubchannels.Assembly</code> and <code>Nuclear.PowerProfiles.GenericPowerProfile</code>.</p>
<p>x[1] to x[4]: flow area, wetted perimeter, hydraulic diameter and heated surface of 60 fuel pins and 4 others in a square duct that grows. x[5], x[6], x[7]: flow area, wetted perimeter and heated surface of 61 fuel pins with
wire wrap and 6.5 others without in a hexagonal duct, with pins that grow. x[8], x[9]: second and fourth share of a power that changes.</p>
<p>Status: validated (reference: area and perimeter of the polygons from the coordinates of their corners, less or plus the circles, by hand).</p>
</html>"));
end Assembly_PowerProfile;
