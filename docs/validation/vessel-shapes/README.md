# Vessel shapes with hemispherical caps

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

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Volumes.DrumCaps_EmptyAndFull` | the three shapes of both packages, filled from empty to full; caps and cylinders have different radii, one cap only 4 cm | level, liquid surface and wetted wall agree with the volume of a spherical cap, solved for the level by bisection, within 1e-5 m and m2 |
| `TRANSFORMTest.Fluid.Volumes.IntegralDrum_UnequalHeights` | `Integral` with a lower cylinder whose height differs from its radius | areas and volume in the cap agree with the geometry of a sphere |
| `TRANSFORM.Fluid.Volumes.Examples.Pressurizer_Test`, `Pressurizer_withWall_Test` | the shapes inside a pressurizer | compared with their baselines |

Not covered by a test: a pressurizer whose level passes through the end of a cap while it runs.
