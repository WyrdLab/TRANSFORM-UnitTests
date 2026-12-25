within TRANSFORMTest.Fluid.Pipes;
model WallRadius_SplitSurfaces "Pipe walls whose wetted wall is divided over two transfer surfaces"
  extends TRANSFORM.Icons.Example;
  import G = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D;
  Real s=1 + 0.5*time "Factor on the size of each section, 1 to 1.5";
  G.Pipe_Wall.StraightPipe round(
    nV=2,
    nR=2,
    nSurfaces=2,
    dimension=0.02*s,
    length=3,
    surfaceArea={0.018*Modelica.Constants.pi*s,0.042*Modelica.Constants.pi*s}) "Bore of 20 to 30 mm, 30 % of its wall on surface 1"
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  G.Pipe_Wallx2.StraightPipe slot(
    nV=4,
    nR=2,
    nR_2=3,
    nSurfaces=2,
    crossArea=0.0012*s^2,
    perimeter=0.16*s,
    length=2,
    surfaceArea={0.24*s,0.08*s}) "Slot of 20 x 60 mm, its long sides on surface 1"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  G.Pipe_Wall.StraightPipe annulus(
    nV=2,
    nR=2,
    nSurfaces=2,
    crossArea=0.0003*Modelica.Constants.pi*s^2,
    perimeter=0.06*Modelica.Constants.pi*s,
    length=2,
    r_inner=0.02*s,
    surfaceArea={0.08*Modelica.Constants.pi*s,0.04*Modelica.Constants.pi*s}) "Annulus from 10 to 20 mm radius with the radius of its outer wall given"
    annotation (Placement(transformation(extent={{40,-10},{60,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={round.r_inner,slot.r_inner,annulus.r_inner,round.surfaceAreas[2, 2]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the wall radius of <code>Pipe_Wall.StraightPipe</code> and <code>Pipe_Wallx2.StraightPipe</code>, shape only. All sections
grow by half during the run.</p>
<p>x[1]: inner radius of the wall around a round bore, 30 % of whose wall is transfer surface 1 and the rest surface 2. x[2]: the same around a slot, a
circle with the wetted perimeter of the slot. x[3]: a radius given by the user. x[4]: area of surface 2 in one volume of the round pipe.</p>
<p>Status: validated (reference: circumference of a circle, by hand).</p>
</html>"));
end WallRadius_SplitSurfaces;
