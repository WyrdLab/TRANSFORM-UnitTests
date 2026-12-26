# Flow between volumes and sources in the conduction models

`Conduction_1D/2D/3D` divide a solid into volumes, and `HMTransfer_1D/2D/3D` add trace substances. Two kinds of
replaceable models in `HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1/2/3` close their balances: the flow
between neighboring volumes and the source in each volume.

`ModelicaMethod.Conduction_12D` and `Conduction_123D` are older models of the same kind, built from lumped volumes and plane resistances.

## Flow between volumes

`ForwardDifference_1O` and `ForwardDifferenceMass_1O`, the defaults, take one step from node $i$ to node $i+1$ with the
area $A$ of the face between them and the distance $l$ between them:

$$\dot Q = \frac{\lambda_i + \lambda_{i+1}}{2}\, A\, \frac{T_i - T_{i+1}}{l}, \qquad
\dot n = \frac{D_i + D_{i+1}}{2}\, A\, \frac{C_i - C_{i+1}}{l}$$

`BackwardDifference_1O` and `BackwardDifferenceMass_1O` are the same step, written from node $i$ to node $i-1$. The `ModelicaMethod` models
take the conductivity at the mean temperature of the two nodes. In a closed ring the step across the seam, from the last volume to the first, is half of each, as between any two neighbors.

This is exact in a flat wall without a source, and an approximation in a cylinder or a sphere. `ParabolicFlux` and
`ParabolicFluxMass` let the flow vary inside the volumes and take the state of a volume as its average. They are exact in
steady state for

- a cylinder layer without a source, $\dot n = 2\pi D L\, (C_a - C_b)/\ln(r_o/r_i)$, or its part of an arc, and
- a path of constant area and length $S$ with a uniform source $g$ per volume,
  $C(s) = C_a + (C_b - C_a)\, s/S + \frac{g}{2D}\, s\,(S - s)$, averaged over each volume.

The parts of `ParabolicFlux` work on a line of volumes. With the volume $v$ below a position, the part $f$ of a volume below it and the heat flow
$\dot Q(v)$, a parabola through the flows $\dot Q_q$ at up to three faces, a step across a face takes the temperature difference

$$\lambda (T_{before} - T_{after}) = \int_{before} f\, \frac{\dot Q}{A}\, dx + \int_{after} (1 - f)\, \frac{\dot Q}{A}\, dx = \sum_q w_q \dot Q_q$$

`fluxMoments` gives the integrals of $f^k/A$, `parabolicFluxWeights` the weights $w_q$ of one step, and `parabolicFluxMatrix` the inverse of the matrix of all
weights. `ParabolicFluxLine` finds the matrix once and scales each step with its resistance when the geometry changes. That is an approximation: for a tube whose radii grow from 1, 1.5, 2.5 and 3 to 1, 2, 3.5 and 5
the conductance of the second step is 11.75, 2.9 % above the 11.43 of the integrals.

## A profile that fades

In a bar of the length $L$ without heat through its ends, half a period of a cosine keeps its shape while it fades. On $n$ equal volumes of the width $h = L/n$

$$T_i - \bar T = \hat T \cos\frac{\pi (i - 1/2)}{n}\; e^{-a \mu^2 t}, \qquad \mu = \frac{2}{h} \sin\frac{\pi h}{2 L}$$

with $a = \lambda/(\rho c_p)$, or $a = D$ for a substance. For many volumes $\mu$ becomes $\pi/L$, the exact solution. In two and three dimensions the cosines are multiplied and the
$\mu^2$ of the directions added.

## Diffusion coefficients

`Dimensions_1.ArrheniusMassDiffusionCoefficient` gives $D = A\, e^{-(E_a/(R T))^\beta}$ for each volume and substance, `GenericMassDiffusionCoefficient` given values. `HMTransfer_1D` takes the models of
`Media.ClosureModels.MassDiffusionCoefficient` instead ([henrys-law](../henrys-law/README.md)).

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
| `DiscritizedModels.BackwardDifference_HeatAndMass` | `BackwardDifference_1O` and `BackwardDifferenceMass_1O`: fading profiles of temperature and two substances along an arc of 4 and 16 volumes; steady diffusion through a sector of a cylinder in unequal rings; steady shells of stainless steel, whose conductivity rises with temperature | the solution on the grid and the steps in series within 1e-5; the heat through a sphere is 2.7 % low with 3 layers and 0.05 % low with 24 |
| `DiscritizedModels.BackwardDifference_VaryingDiffusion` | `BackwardDifferenceMass_1O` with coefficients that rise with the temperature: two substances through a plane wall between 600 K and 700 to 1000 K, in 5 unequal and in 40 equal layers | the steps in series within 1e-6; with 40 layers within 0.17 % of the exact $\dot n = A\,(C_a - C_b)/\int dx/D$ |
| `DiscritizedModels.StartValues_OneDirection` | `Conduction_2D`, `HMTransfer_2D` and `HMTransfer_3D`, insulated and heated evenly, with start values given for the first direction only: the others default to their mean | the mean of the given values and constant rates by hand, within 1e-6 |
| `TRANSFORMTest.Fluid.Pipes.StartValues_PipeWalls` | the walls of `GenericPipe_wWall_wTraceMass` and `GenericPipe_withWall`, heated evenly and insulated from the fluid, with start values given for the inner face only | the given values and constant rates by hand, within 1e-6 |
| `DiscritizedModels.ModelicaMethod_Ring` | `ModelicaMethod.Conduction_1D`, `Conduction_12D` and `Conduction_123D`: closed rings of five unequal sectors, heated in one and cooled in two, with the state at either side of the seam, and a spherical shell from pole to pole | the network of the sectors solved outside Modelica, within 1e-5 |
| `DiscritizedModels.ModelicaMethod_RingStates` | the same rings with the state at the other side of the seam, and the shell with `Conduction_123D` | the same reference within 1e-5: the side of the state does not matter |
| `DiscritizedModels.ModelicaMethod_Conduction` | `ModelicaMethod.Conduction_12D` and `Conduction_123D`: fading profiles in a plate of 4 x 3 and 8 x 6 volumes and a block of 3 x 2 x 4 and 4 x 4 x 6; three parallel steel walls with layers of unequal thickness and a state at one face; the same walls with a heat source in every layer, 2-D | the solution on the grid, the integral of the conductivity and the resistances of the layers, within 1e-5 |
| `DiscritizedModels.ParabolicFlux_Functions` | `fluxMoments`, `parabolicFluxWeights`, `parabolicFluxMatrix` and `ParabolicFluxLine` by themselves, for a ball and tubes with layers of unequal thickness | the integrals above, by numerical integration outside Modelica, within 1e-5. When the tube of `ParabolicFluxLine` grows, the reference repeats the scaling rule, so it confirms the rule is applied, not that it is exact |
| `DiscritizedModels.DiffusionCoefficients_Volumes` | `ArrheniusMassDiffusionCoefficient` with $\beta$ of 1 and 2 at 700 to 1200 K, and `GenericMassDiffusionCoefficient`, the same in every volume and another one in each | by hand within 1e-6 |
