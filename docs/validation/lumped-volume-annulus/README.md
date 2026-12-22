# Annulus as the shape of a lumped volume

`TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.Annulus` gives the size of a fluid volume between two
walls, for `SimpleVolume`, `MixingVolume` and the other volumes that take a `LumpedVolume` geometry.

## Equations

With the areas enclosed by the inner and the outer wall, $A_i$ and $A_o$, and the length $L$ at an angle $\theta$ from the
horizontal:

$$V = (A_o - A_i) L, \qquad \Delta z = L \sin\theta$$

A well-mixed volume of an incompressible fluid with density $\rho$, flushed with the mass flow rate $\dot m$ at the
temperature $T_{in}$, follows

$$T = T_{in} - (T_{in} - T_0)\, e^{-\dot m t / (\rho V)}$$

so the volume sets how fast this temperature responds, not where it settles. Where the amount of fluid matters, as for a
decaying trace substance or the pressure in a closed volume, it also sets the steady state.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Volumes.Annulus_Volume` | radii 0.1 m and 0.2 m: the volume and the elevation change at 30° for lengths from 2 m to 4 m, and a 2 m long `SimpleVolume` of this shape with water at 300 K, flushed with 2 kg/s at 350 K | the volume and the elevation change match within 1e-6, the temperature at 50 and 100 s within 1e-5 |

![Temperature of the flushed volume against time, with the reference points](figure.svg)
