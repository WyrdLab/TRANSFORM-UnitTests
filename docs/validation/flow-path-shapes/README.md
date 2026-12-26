# Shapes of flow paths and lumped volumes

The geometries in `TRANSFORM.Fluid.ClosureRelations.Geometry.Models` turn the sizes of a pipe, annulus, duct, shell or vessel into
the areas, volumes and heights that pipe and volume models use. This page covers `GenericAnnulus`, `GenericDuct`, `StraightDuct` and
`ShellSide_STHX` of `DistributedVolume_1D`, the areas between the two sides of `HeatExchanger.GenericHX`, and `Cylinder_specifyDiameter` of `LumpedVolume`.

## Equations

With the flow area $A$ and the wetted perimeter $P$ of a volume of length $L$ that rises at the angle $\theta$:

$$D = \frac{4A}{P}, \qquad V = A L, \qquad S = P L, \qquad \Delta z = L \sin\theta$$

$S$ is the area of all walls together, unless the area of the transfer surfaces is given. For the shell it is that of the tubes alone, $n \pi d L_t$.

| Shape | $A$ | $P$ |
| --- | --- | --- |
| Annulus | $\pi (r_o^2 - r_i^2)$ | $2 \pi (r_o + r_i)$ |
| Duct around a rectangular core | $w_o h_o - w_i h_i$ | $2 (w_o + h_o + w_i + h_i)$ |
| Shell with $n$ tubes of diameter $d$ and length $L_t$ | $\frac{\pi}{4}(D_o^2 - D_i^2) - n \frac{\pi}{4} d^2 \frac{L_t}{L}$ | $\pi (D_o + D_i) + n \pi d \frac{L_t}{L}$ |
| Cylinder | $\frac{\pi}{4} D^2$ | not used |

A ring-shaped shell given by its area and perimeter, both without tubes, has the outer diameter $D_o = \frac{1}{2}\left(\frac{P}{\pi} + \frac{4A}{P}\right)$.

The hydraulic diameter of the shell is that with its tubes. The factor $L_t/L$ gives the shell the right fluid volume when the tubes are longer than the shell.

`StandardPipe` and its wall take the outer diameter and the wall thickness from the tables of ASME B36.10M. The ring of `ConcentricTubeHX` is an annulus
whose tube area is $\pi D_{tube} L$. In `Volume.PlateHX`, $n$ gaps of the thickness $s$ between plates of $w \times L$ hold $n s w L$; without the
two outer faces their heated area is $2 (n - 1) w L$.

`HeatExchanger.GenericHX` gives each shell volume the outer area of the $n$ tubes in the tube volume that lies next to it, $n \pi (d_j + 2 s_j) L_j$. In parallel flow that is
$j = i$; in counter flow the first shell volume lies next to the last tube volume, $j = n_V + 1 - i$. In a steady state each pair of volumes exchanges

$$\dot Q = \frac{T_{t,j} - T_{s,i}}{\frac{1}{\alpha_t n \pi d_j L_j} + \frac{\ln((d_j + 2 s_j)/d_j)}{2 \pi \lambda n L_j} + \frac{1}{\alpha_s n \pi (d_j + 2 s_j) L_j}}$$

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.ClosureRelations.Geometry_FlowPaths` | an annulus and a duct in two unequal parts, a duct in four volumes that falls at 30°, a shell of 3 m with 40 tubes of 3 to 4.5 m, a cylinder at 30°, and ring-shaped shells given by area and perimeter; one size of each shape grows by half during the run | volumes, hydraulic diameters, wall and tube areas, flow areas of the falling duct and the shell, perimeter of the shell, outer diameter of the rings, and heights match the equations by hand within 1e-6 |
| `TRANSFORMTest.Fluid.ClosureRelations.Geometry_PipesAndRings` | `StandardPipe` of 4 in, schedule 40, that rises at 20°, `Pipe_Wall.StandardPipe` of 2 in, schedule 80, `StraightAnnulus`, and `HeatExchanger.ConcentricTubeHX`; one size of each grows by half | volumes, wall areas, hydraulic diameters and height of the outlet with the pipe sizes of ASME B36.10M, by hand within 1e-6 |
| `TRANSFORMTest.Fluid.Volumes.Geometry_Nodes` | the shapes of `Fluid.Volumes.ClosureModels.Geometry.Models`: `Flow.Generic`, `Flow.StraightPipe`, `Volume.Generic`, `Volume.StraightPipe`, `Volume.PlateHX` with six gaps of 4 mm between plates of 0.3 x 0.8 m, and `Volume.ShellSide_STHX`, a ring of 0.7 and 0.3 m given by area and perimeter, with 30 tubes | hydraulic diameters, areas, volumes, heights and the outer diameter of the ring by hand within 1e-9 |
| `TRANSFORMTest.HeatExchangers.UnequalVolumes_Areas` | `GenericDistributed_HX` with ten tubes in two volumes, 1 m of 20 mm and 3 m of 28 mm, in counter and in parallel flow | heat flow rates and temperatures of the steady balance of the volumes, solved outside Modelica, within 2e-4 and 0.02 K |

Not covered by a test: a wall area given for each transfer surface.
