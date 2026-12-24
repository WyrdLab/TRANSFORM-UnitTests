# Walls around pipes

`TRANSFORM.Fluid.Pipes.GenericPipe_withWall`, `GenericPipe_wWall_wTraceMass` and `GenericPipe_withWallx2` put
one or two round walls around a pipe. This page covers the size of these walls, which comes from the
geometries `Pipe_Wall` and `Pipe_Wallx2` in `Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D`.

## Equations

The wall is joined to the first transfer surface of the fluid. With the area $S_{i,1}$ of this surface in
volume $i$ of length $L_i$, the inner radius of `GenericPipe` is

$$r_i = \frac{\sum_i S_{i,1}}{2 \pi \sum_i L_i}$$

one radius for the whole pipe. The thickness is `ths_wall`, divided evenly over `nR` radial nodes, or the sum of the node
thicknesses `drs` (`dr` in `StraightPipe`) if they are given. The outer wall of `GenericPipe_withWallx2` starts where
the inner wall ends, at

$$r_o = r_i + \frac{1}{n_Z} \sum_{j,k} \Delta r_{j,k}$$

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Pipes.WallRadius_UnequalVolumes` | water at 300 K, 1 kg/s, in pipes of 20 mm with the outside at 350 K: a wall of 2 mm around volumes of 1 and 3 m with a second transfer surface inside the pipe; walls of 2 and 5 mm around 2 m, given by `dr` and `dr_2` alone; the radius for volumes of 4, 1 and 1 m | the radii (10 mm) and the volumes of the walls match the rings by hand within 1e-6; the steady heat flows, 6372 and 705 W with the exact conduction through round walls, are met within 0.7 % by 4 and 6 radial nodes |

Not covered by a test: a bore that changes along the pipe, for which the wall has the mean radius.
