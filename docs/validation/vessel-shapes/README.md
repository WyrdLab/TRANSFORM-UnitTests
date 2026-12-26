# Vessel shapes: cylinders and hemispherical caps

`Traditional` (cylinder between two caps), `Traditional_topcap` (cylinder with an upper cap) and
`Integral` (two cylinders with an upper cap) turn the liquid volume of a vessel into its level and
its surface areas. They are in `TRANSFORM.Fluid.Volumes.ClosureModels.Geometry.DrumTypes` and in
`TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.DrumTypes`, which `Pressurizer` uses.

## Equations

In a cylinder the level rises by $V/(\pi r^2)$. In an upper cap of radius $r$ and volume
$V_c = \tfrac{2}{3}\pi r^3$, liquid up to the height $z$ above the base of the cap fills

$$V = \pi \left(r^2 z - \frac{z^3}{3}\right)$$

The root of this cubic between an empty and a full cap is

$$z = 2 r \sin\left(\frac{1}{3} \arcsin\frac{V}{V_c}\right)$$

A lower cap is the same shape upside down: the height that is still free follows from the free volume,
and the level is $r - z(V_c - V)$. The liquid surface in a cap is $\pi (r^2 - z^2)$ and the wetted wall
of an upper cap $2 \pi r z$. A liquid volume larger than the vessel, or below 0 in `Traditional`, stops
the run with a message.

`crossArea_liquid` and `crossArea_vapor` of the shapes in `ClosureModels` are averages: the volume of the region over its height.

In a horizontal cylinder of the length $L$ (`Cylinder` of `Volume_withLevel` and `TwoVolume_withLevel`, `Cylinder_wInternalPipe`) the liquid up to the level $z$ is a segment of the circle:

$$V = L \left(r^2 \arccos\frac{r - z}{r} - (r - z) \sqrt{z (2 r - z)}\right)$$

The liquid surface is $2 L \sqrt{z (2 r - z)}$ and the wetted wall $2 r L \arccos\frac{r - z}{r}$ plus two segments at the ends.

The shell and the flat ends of these cylinders have the thickness $s$, so with $r_o = r + s$ the outer surface is $2 \pi r_o (L + 2 s) + 2 \pi r_o^2$ and the volume of the wall
$\pi r_o^2 (L + 2 s) - \pi r^2 L$.

`level_meas` is $z$ less `level_0`. With the limits $z_{min}$ and $z_{max}$ of `level_meas`, by default the bottom and the top of the vessel, `level_meas_percentage` is
$100\,(z_{meas} - z_{min})/(z_{max} - z_{min})$. The limits change only this value; the run stops when the vessel is empty.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Volumes.DrumCaps_EmptyAndFull` | the three shapes of both packages, filled from empty to full; caps and cylinders have different radii, one cap only 4 cm | level, liquid surface and wetted wall agree with the volume of a spherical cap, solved for the level by bisection, within 1e-5 m and m2 |
| `TRANSFORMTest.Fluid.Volumes.IntegralDrum_UnequalHeights` | `Integral` with a lower cylinder whose height differs from its radius | areas and volume in the cap agree with the geometry of a sphere |
| `TRANSFORM.Fluid.Volumes.Examples.Pressurizer_Test`, `Pressurizer_withWall_Test` | the shapes inside a pressurizer | compared with their baselines |
| `TRANSFORMTest.Fluid.Volumes.Geometry_Cylinders` | `SimpleCylinder` of both packages, and `Cylinder_wInternalPipe`, a horizontal vessel of 1.6 x 2 m with 50 tubes, while the liquid grows from 1 to 3 m³ | level, wetted wall, dry wall, liquid surface, vapor volume and area of the tubes by the equations above, solved for the level by bisection, within 1e-6 |
| `TRANSFORMTest.Fluid.Volumes.Vessels_AreasAndLevels` | average areas of `Traditional`, `Integral` and `Traditional_topcap`; `level_meas_percentage` of a standing cylinder with `level_0` at a quarter of its height and of a lying one whose lower limit is above the bottom, filled from 5 to 95 % | volume over height, and the filled fraction, solved outside Modelica, within 1e-6 (lying cylinder 1e-5) |
| `TRANSFORMTest.Fluid.Volumes.Geometry_CylinderVessels` | `Volume_withLevel.Cylinder`, upright 1.2 x 3 m and lying 1.4 x 2 m, and `TwoVolume_withLevel.Cylinder` through `Cylinder_wInternalPipe`, 1.8 x 1.5 m, with walls of 50 and 120 mm, while the liquid grows from 0.5 to 2.5 m³ | level, wetted wall, liquid surface, outer surface and volume of the wall, and inner area of the tubes by the equations above within 1e-6 |

Not covered by a test: a pressurizer whose level passes through the end of a cap while it runs.
