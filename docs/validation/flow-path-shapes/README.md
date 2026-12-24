# Shapes of flow paths and lumped volumes

The geometries in `TRANSFORM.Fluid.ClosureRelations.Geometry.Models` turn the sizes of a pipe, annulus, duct, shell or vessel into
the areas, volumes and heights that pipe and volume models use. This page covers `GenericAnnulus`, `GenericDuct`, `StraightDuct` and
`ShellSide_STHX` of `DistributedVolume_1D`, and `Cylinder_specifyDiameter` of `LumpedVolume`.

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

The factor $L_t/L$ gives the shell the right fluid volume when the tubes are longer than the shell.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.ClosureRelations.Geometry_FlowPaths` | an annulus and a duct in two unequal parts, a duct in four volumes that falls at 30°, a shell of 3 m with 40 tubes of 3 to 4.5 m, and a cylinder at 30°; one size of each shape grows by half during the run | volumes, hydraulic diameters, wall and tube areas, flow areas of the falling duct and the shell, perimeter of the shell, and heights match the equations by hand within 1e-6 |

Not covered by a test: a wall area given for each transfer surface.
