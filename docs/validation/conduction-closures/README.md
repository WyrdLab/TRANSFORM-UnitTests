# Flow between volumes and sources in the conduction models

`Conduction_1D/2D/3D` divide a solid into volumes, and `HMTransfer_1D/2D/3D` add trace substances. Two kinds of
replaceable models in `HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1/2/3` close their balances: the flow
between neighboring volumes and the source in each volume.

## Flow between volumes

`ForwardDifference_1O` and `ForwardDifferenceMass_1O`, the defaults, take one step from node $i$ to node $i+1$ with the
area $A$ of the face between them and the distance $l$ between them:

$$\dot Q = \frac{\lambda_i + \lambda_{i+1}}{2}\, A\, \frac{T_i - T_{i+1}}{l}, \qquad
\dot n = \frac{D_i + D_{i+1}}{2}\, A\, \frac{C_i - C_{i+1}}{l}$$

This is exact in a flat wall without a source, and an approximation in a cylinder or a sphere. `ParabolicFlux` and
`ParabolicFluxMass` let the flow vary inside the volumes and take the state of a volume as its average. They are exact in
steady state for

- a cylinder layer without a source, $\dot n = 2\pi D L\, (C_a - C_b)/\ln(r_o/r_i)$, or its part of an arc, and
- a path of constant area and length $S$ with a uniform source $g$ per volume,
  $C(s) = C_a + (C_b - C_a)\, s/S + \frac{g}{2D}\, s\,(S - s)$, averaged over each volume.

## Sources

| Model | Given | Heat of volume $i$ |
| --- | --- | --- |
| `GenericHeatGeneration` | heat of each volume | $\dot Q_i$ |
| `TotalHeatGeneration` | total $\dot Q$ of $n$ volumes | $\dot Q/n$, whatever the size of the volume |
| `VolumetricHeatGeneration` | heat per volume $q'''$ | $q''' V_i$ |
| `OhmicHeatGeneration` | current along dimension 1 | see [conduction-parts](../conduction-parts/README.md) |

`GenericMassGeneration` and `VolumetricMassGeneration` do the same for trace substances. All values are those of all
parallel components together ([parallel-components](../parallel-components/README.md)).

In a tube divided into rings the steps between the rings are resistances in series. With the heat $\dot Q_{<k}$ made inside
face $k$, the step across that face is $\Delta T = \dot Q_{<k}\, \Delta r/(\lambda\, 2\pi r_k L)$. For equal heat in $n$
rings $\dot Q_{<k} = \dot Q\, k/n$; for uniform heat it is
$\dot Q\, (r_k^2 - r_i^2)/(r_o^2 - r_i^2)$.

## Tests

All in `TRANSFORMTest.HeatAndMassTransfer`.

| Test | What it checks | Result |
| --- | --- | --- |
| `DiscritizedModels.TotalHeat_UnequalVolumes` | `TotalHeatGeneration` in 1-D, 2-D and 3-D and `VolumetricHeatGeneration` in 1-D, with `ForwardDifference_1O`, in three parallel tubes with rings, slices and sectors of unequal size | temperatures as the resistances in series, within 1e-6 |
| `DiscritizedModels.ParabolicFluxMass_2D3D` | `ParabolicFluxMass` along the radius and the axis in 2-D, along the radius, the axis and around it in 3-D, with two substances | the exact solutions within 1e-6 |
| `DiscritizedModels.ParabolicFluxMass_Shell` | `ParabolicFluxMass` in 1-D, three choices of the exposed states | the exact flow through the layer |
| `DiscritizedModels.ParabolicFlux_*` | `ParabolicFlux`: layers, heated bodies, a power step, a moving wall, the axis of a rod | exact solutions; the power step against 60 volumes with `ForwardDifference_1O` |
| `nParallel_Generation` | the volumetric sources of heat and trace substances with `nParallel` above 1 | see [parallel-components](../parallel-components/README.md) |
