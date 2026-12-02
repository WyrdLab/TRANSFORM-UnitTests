# Face areas of the sphere and cylinder geometries

The geometry models in `TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models` divide a
sphere or a cylinder into volumes and give each volume its size and the areas of its faces. The
conduction models (`Conduction_1D/2D/3D`, `HMTransfer_1D/2D/3D`) use the areas between volumes
(`crossAreas_*`); the outer faces (`surfaceAreas_*`) are there for connections at the sides.

Every value is the exact area of the volume's own faces, computed from its edges. There is no
approximation in the geometry; the only approximation is the finite-volume method itself.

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
or $\pi$) the cone face has no area, just as a face on a rod's axis has none; keep a state there
(`exposeState_a* = true`, the default); with a heat flow set there instead, the model cannot be solved.

## Cylinder

A volume spans $[r_1, r_2] \times [\theta_1, \theta_2] \times [z_1, z_2]$.

| Quantity | Shape | Exact value |
| --- | --- | --- |
| Volume | | $\frac{1}{2}(r_2^2 - r_1^2)\,(\theta_2 - \theta_1)\,(z_2 - z_1)$ |
| Face at constant $r$ | piece of a cylinder | $r\,(\theta_2 - \theta_1)\,(z_2 - z_1)$ |
| Face at constant $\theta$ | rectangle | $(r_2 - r_1)\,(z_2 - z_1)$ |
| Face at constant $z$ | sector of an annulus | $\frac{1}{2}(r_2^2 - r_1^2)\,(\theta_2 - \theta_1)$ |

## Tests

All in `TRANSFORMTest.HeatAndMassTransfer.Geometry`, run in Dymola and OpenModelica on Linux and
Windows.

| Test | What it checks | Result |
| --- | --- | --- |
| `FaceAreas_Sphere` | every volume and face of six sphere geometries (1-D, 2-D, 3-D) against the formulas above, on uneven edges and a partial sphere | exact (tracked value 1 = no error) |
| `FaceAreas_Cylinder` | the same for six cylinder geometries | exact |
| `Sphere_3D_UnequalCounts` | `Sphere_3D` with 4 x 3 x 2 volumes, and a thin shell of 1 x 8 x 6 | exact areas; shell decay 93 % of exact on that coarse mesh |
| `ShellConduction_2D` | heat moving along a thin insulated shell: a pattern $\cos\varphi$ (or $\sin\varphi\cos\theta$) fades as $e^{-2\lambda t/(\rho c_p r^2)}$ | `Sphere_2D_r_phi`, 30 volumes: 99.8 % of the exact rate; `Sphere_2D_theta_phi`, 8 x 8: 96 % (the error of the coarse mesh; an independent calculation of the same scheme gives 99.0 % at 16 x 16) |

Library examples that also check these classes: `ClosureRelations.Geometry.Models.Examples.Sphere_1D_r`,
and `ExamplesFrom_NellisAndKlein.Example_1_8_1_PipeInARoof.part_b_CalculateHeatLoss`, a fin of
annular sectors whose pipe loses 247.0 W against 247.2 W for the exact fin.
