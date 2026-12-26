# Walls around pipes

`TRANSFORM.Fluid.Pipes.GenericPipe_withWall`, `GenericPipe_wWall_wTraceMass` and `GenericPipe_withWallx2` put
one or two round walls around a pipe. This page covers the contact resistance between two walls (`Rc_pps`), in series with them, and the size of the walls, which comes from the
geometries `Pipe_Wall` and `Pipe_Wallx2` in `Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D`.

## Equations

With the wetted perimeter $P_i$ (`perimeters`) of volume $i$ of length $L_i$, the inner radius of `GenericPipe` and `StraightPipe` is

$$r_i = \frac{\sum_i P_i L_i}{2 \pi \sum_i L_i}$$

one radius for the whole pipe, however the circumference is split over transfer surfaces. For another radius set
`r_inner`: around an annulus, for example, the wall lies on the outer circle only. The thickness is `ths_wall`, divided evenly over `nR` radial nodes, or the sum of the node
thicknesses `drs` (`dr` in `StraightPipe`) if they are given. The outer wall of `GenericPipe_withWallx2` starts where
the inner wall ends, at each axial position $k$

$$r_{o,k} = r_i + \sum_{j} \Delta r_{j,k}$$

Between the walls lies the contact resistance `Rc_pps[k]`; where it is zero the walls touch.

`GenericPipe_withWall` and `GenericPipe_wWall_wTraceMass` report an outer radius from the mean of `ths_wall`. In `StraightPipe` this
is the sum of `dr`. In `GenericPipe` with `drs` alone, `ths_wall` and so the reported radius do not follow `drs`; the
wall itself does.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Pipes.WallRadius_UnequalVolumes` | water at 300 K, 1 kg/s, in pipes of 20 mm with the outside at 350 K: a wall of 2 mm around volumes of 1 and 3 m with a second transfer surface inside the pipe; walls of 2 and 5 mm around 2 m, given by `dr` and `dr_2` alone; the radius for volumes of 4, 1 and 1 m and for a bore of 20 and then 40 mm, both with the circumference split over two transfer surfaces; the outer radius of the first wall, and the thicknesses that follow from `dr` and `dr_2` | the radii (10 mm, 15 mm for the changing bore, 12 mm outside), the thicknesses and the volumes of the walls match the rings by hand within 1e-6; the steady heat flows, 6372 and 705 W with the exact conduction through round walls, are met within 0.7 % by 4 and 6 radial nodes |
| `TRANSFORMTest.Fluid.Pipes.WallRadius_SplitSurfaces` | the shape of `StraightPipe` with one and with two walls, the wetted wall divided unequally over two transfer surfaces: a bore of 20 mm, a slot of 20 x 60 mm and an annulus with `r_inner` given, all growing by half during the run | the radii (10 to 15 mm for the bore, 25 to 38 mm for the slot, 20 to 30 mm as given) and the area of the second surface match the circumference by hand within 1e-6 |
| `TRANSFORMTest.Fluid.Pipes.TwoWalls_UnequalThickness` | two walls of 2 and 5 mm around the first 4 m of a pipe and of 6 and 3 mm around the next 6 m, with a contact resistance around the first part only, the outside at 400 and 390 K | heat flow rates of 5.54 and 16.9 kW and the temperature step of 36.8 K within 5e-3 of the resistances in a row, by hand; the volume of the second wall within 1e-6; the second wall starts at the temperatures given for it |
| `TRANSFORMTest.Fluid.Pipes.WallContact_OneNode` | `GenericPipe_withWallx2` with one radial node in each wall and a different contact resistance between the walls in each of two volumes: water at 310 K, the outside at 360 K, thin walls of aluminum | the water temperatures and the temperature differences across the contact match steady balances by hand within 0.05 K |

Not covered by a test: the heat through the wall of a pipe whose bore changes, for which the wall has the mean radius.
