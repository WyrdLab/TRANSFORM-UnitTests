# Face areas of the sphere and cylinder geometries

The geometry models in `TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models` divide a
sphere or a cylinder into volumes and give each volume its size and the areas of its faces. The
conduction models (`Conduction_1D/2D/3D`, `HMTransfer_1D/2D/3D`) use the areas between volumes
(`crossAreas_*`); the outer faces (`surfaceAreas_*`) are there for connections at the sides.

Every value is the exact area of the volume's own faces, computed from its edges. There is no
approximation in the geometry; the only approximation is the finite-volume method itself.

A shape that is not divided around the axis has no faces at constant $\theta$ if its angle is $2\pi$ within $10^{-6}$ rad.

Interactive figure: [`index.html`](index.html) (open from a local checkout).

## Sphere

Angles: $\theta$ goes around the axis, from 0 to `angle_theta`; $\varphi$ is measured from the
pole (+z), from 0 to `angle_phi`. A volume spans $[r_1, r_2] \times [\theta_1, \theta_2] \times
[\varphi_1, \varphi_2]$.

| Quantity | Shape | Exact value |
| --- | --- | --- |
| Volume | | $\frac{1}{3}(r_2^3 - r_1^3)\,(\theta_2 - \theta_1)\,(\cos\varphi_1 - \cos\varphi_2)$ |
| Face at constant $r$ | piece of a sphere | $r^2\,(\theta_2 - \theta_1)\,(\cos\varphi_1 - \cos\varphi_2)$ |
| Face at constant $\theta$ | flat sector of a half plane | $\frac{1}{2}(r_2^2 - r_1^2)\,(\varphi_2 - \varphi_1)$ |
| Face at constant $\varphi$ | piece of a cone | $\frac{1}{2}(r_2^2 - r_1^2)\,(\theta_2 - \theta_1)\,\sin\varphi$ |

The cone face uses the face's own angle $\varphi$, not the volume's centre. At a pole ($\varphi = 0$
or $\pi$) the cone face has no area. The geometry gives it $10^{-12}$ in place of $\sin\varphi$: practically no heat
passes, but a port there still gets a temperature.

## Rings

In every shape that is divided in $\theta$, a line of volumes around the axis is closed if its angles add up to $2\pi$
within $10^{-6}$ rad: the last sector is then the neighbor of the first, and `port_a*` has to be connected to `port_b*`
of that dimension. With sectors of lengths $l_1$ to $l_n$, the steps across the seam depend on the exposed states:

| State exposed at | Steps across the seam |
| --- | --- |
| `port_a` or `port_b` | one, from sector $n$ to sector 1, $(l_n + l_1)/2$ |
| none | two in series, $l_n/2$ to the port and $l_1/2$ from it |
| both | none: sectors $n$ and 1 have one temperature, that of the seam, and the steps to their neighbors start there, $l_1 + l_2/2$ and $l_n + l_{n-1}/2$ |

Heat put into one sector of a ring of $n$ equal sectors runs both ways around. With $a$ steps to the cooled
sector on one side and $n - a$ on the other, each of resistance $R$, the part $(n - a)/n$ takes the first way, and the
temperature difference is $\dot Q R\, a (n - a)/n$.

A line from pole to pole ($\varphi$ from 0 to $\pi$) counts as closed too, but it has no seam. No heat passes a pole, whatever
is connected there, and all steps go from center to center, also with states exposed at the poles.

## Cylinder

A volume spans $[r_1, r_2] \times [\theta_1, \theta_2] \times [z_1, z_2]$.

| Quantity | Shape | Exact value |
| --- | --- | --- |
| Volume | | $\frac{1}{2}(r_2^2 - r_1^2)\,(\theta_2 - \theta_1)\,(z_2 - z_1)$ |
| Face at constant $r$ | piece of a cylinder | $r\,(\theta_2 - \theta_1)\,(z_2 - z_1)$ |
| Face at constant $\theta$ | rectangle | $(r_2 - r_1)\,(z_2 - z_1)$ |
| Face at constant $z$ | sector of an annulus | $\frac{1}{2}(r_2^2 - r_1^2)\,(\theta_2 - \theta_1)$ |

## Distances between the faces

The conduction models divide by the distance between the two faces of a volume (`dlengths_*`), and between two volumes by the
mean of theirs. With the middle radius $r_m$ and the middle angle $\varphi_m$ of the volume:

| Direction | Cylinder | Sphere |
| --- | --- | --- |
| along $r$ | $r_2 - r_1$ | $r_2 - r_1$ |
| along $\theta$ | $r_m (\theta_2 - \theta_1)$ | $r_m \sin\varphi_m\, (\theta_2 - \theta_1)$ |
| along $\varphi$ | | $r_m (\varphi_2 - \varphi_1)$ |
| along $z$ | $z_2 - z_1$ | |

Without sizes given for each volume, a shape divides its radius, angles and length into equal parts.

## Plane

The sides across which a plane wall is not divided are side 2 (at constant $y$, area $dx\,dz$) and side 3 (at constant
$z$, area $dx\,dy$), in one, two and three dimensions alike.

## Tests

All in `TRANSFORMTest.HeatAndMassTransfer.Geometry`, run in Dymola and OpenModelica on Linux and
Windows.

| Test | What it checks | Result |
| --- | --- | --- |
| `FaceAreas_Sphere` | every volume and face of six sphere geometries (1-D, 2-D, 3-D) against the formulas above, on uneven edges and a partial sphere; the faces at the cut of `Sphere_1D_r` and `Sphere_2D_r_phi` for an angle typed as 6.2831853 and for one 1e-5 rad short of a circle | exact (tracked value 1 = no error) |
| `FaceAreas_Cylinder` | the same for six cylinder geometries, the cut with `Cylinder_1D_r`, `Cylinder_1D_z` and `Cylinder_2D_r_z`; `Cylinder_2D_r_z` with an inner radius that differs along the axis | exact |
| `Sphere_3D_UnequalCounts` | `Sphere_3D` with 4 x 3 x 2 volumes, and a thin shell of 1 x 8 x 6 | exact areas; shell decay 96 % of exact on that coarse mesh |
| `ShellConduction_2D` | heat moving along a thin insulated shell: a pattern $\cos\varphi$ (or $\sin\varphi\cos\theta$) fades as $e^{-2\lambda t/(\rho c_p r^2)}$ | `Sphere_2D_r_phi`, 30 volumes: 99.8 % of the exact rate; `Sphere_2D_theta_phi`, 8 x 8: 96 % (the error of the coarse mesh; an independent calculation of the same scheme gives the same, and 99.0 % at 16 x 16) |
| `ClosedRings` | rings of 6, 12, 13 and 24 sectors, heated in one and cooled in the opposite sector; which lines are closed in all cylinder and sphere shapes, also with angles typed as 6.2831853 and 3.1415927 and with angles 1e-5 rad short | temperatures and the split of the heat as the resistances in parallel, within 1e-6; all whole and typed lines closed, all short ones open |
| `ClosedRings_States` | rings of five unequal sectors in `Conduction_2D` (around the axis in either dimension) and `Conduction_3D` (in each dimension), with each choice of the exposed states | temperatures as the resistances in parallel, within 1e-6 |
| `Shell_Poles` | a shell of six volumes from pole to pole: states at one pole, both or none, poles connected with each other, one pole held at 300 K; the states at both poles and at none also in `Sphere_2D_theta_phi` and `Sphere_3D`; `ParabolicFlux` with the poles connected, with states at both, with a first volume of 0.001 rad, and with the pattern $(3\cos^2\varphi - 1)/2$ on four volumes | the same amplitude in all cases, within 1e-4 of an independent calculation of the scheme (95 % of the exact rate); `ParabolicFlux` within 2e-3 of the exact decay, with the last pattern within 1e-2 of an independent calculation (95 % of the exact rate) |
| `Plane_SideAreas` | side areas of `Plane_1D` and `Plane_2D` | exact |
| `Distances_Cylinder` | the distances of `Cylinder_1D_theta`, `Cylinder_2D_r_theta` and `Cylinder_2D_theta_z` with 5, 4 x 3 and 6 x 2 equal volumes, while a sector grows from 1 to 2.5 rad and its outer radius from 0.5 to 0.8 m | by hand within 1e-6 |
| `Cylinder_3D_Sizes` | volumes, faces and distances of `Cylinder_3D` with 3 x 2 x 4 unequal volumes whose height doubles | by hand within 1e-6 |
| `Distances_Sphere` | the distances of `Sphere_1D_theta`, `Sphere_2D_r_theta`, `Sphere_2D_r_phi`, `Sphere_2D_theta_phi` and `Sphere_3D` with 5, 4 x 3, 2 x 5, 6 x 2 and 3 x 2 x 4 equal volumes, while a part of a shell grows around the axis and from the pole | by hand within 1e-6 |

Library examples that also check these classes: `ClosureRelations.Geometry.Models.Examples.Sphere_1D_r`,
and `ExamplesFrom_NellisAndKlein.Example_1_8_1_PipeInARoof.part_b_CalculateHeatLoss`, a fin of
annular sectors whose pipe loses 247.0 W against 247.2 W for the exact fin.
