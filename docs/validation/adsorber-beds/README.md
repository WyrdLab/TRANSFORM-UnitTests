# Adsorber beds with decay

`TRANSFORM.Fluid.TraceComponents.TraceDecayAdsorberBed` and `TraceDecayAdsorberBed_sparseMatrix` model a bed, for example of
charcoal, that holds back trace substances in a carrier gas while they decay. They differ in how the decay data are given: as
vectors and the matrix `parents`, or as a record of precursor groups and a sparse record of isotopes.

## Equations

Substance $j$ stays in the bed for the residence time (`taus`)

$$\tau_j = \frac{K_j m_{ads}}{\dot V}$$

with the adsorption coefficient $K_j$, the mass of adsorber $m_{ads}$ and the volume flow rate $\dot V$ at the inlet. Unless `mAdsorber` is given, the mass
follows from the residence time `tau_res` of substance `iC`.

The bed is divided into `nV` volumes. In volume $i$ the flow $\dot n_{i,j}$ that enters decays for $\tau_j/n_V$, and the daughters
that form leave with the flow:

$$d_{i,j} = \dot n_{i,j}\left(1 - e^{-\lambda_j \tau_j / n_V}\right), \qquad \dot n_{i+1,j} = \dot n_{i,j} - d_{i,j} + \sum_k P_{jk}\, d_{i,k}$$

with $P_{jk}$ the daughters $j$ per decay of $k$. Each decay releases the energy $E_j$ (`Qs_decay`), all of it in the bed. In the sparse bed it is by default the sum of
near and far energy per decay in the data records; the other bed has no data record and needs it given. The heat balance of a volume is

$$\frac{m_{ads}}{n_V} c_p \frac{dT_i}{dt} = \dot H_i - \dot H_{i+1} + \sum_j E_j d_{i,j} + \dot Q_i$$

with the heat $\dot Q_i$ of the heat port; in steady state the left side is zero.

A substance without parents is exact with any number of volumes. A daughter decays only in the volumes after the one it formed in, so
its flow approaches the exact solution as `nV` grows. The exact flow along the bed ($x$ from 0 to 1) follows
$dn_j/dx = -\lambda_j \tau_j n_j + \sum_k P_{jk} \lambda_k \tau_k n_k$.

The bed stores no trace substances, so a change at the inlet reaches the outlet at once. The trace substances are calculated for flow from `port_a` to `port_b` only; a reversed flow gives a
warning. The flow may be zero: the equations are solved for concentrations, and $\dot V$ has a lower limit (`m_flow_small`). The steady heat balance is filled up to
this flow with gas of the start temperature, which a bed at rest without heat from its port therefore has.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.TraceSubstances.AdsorberBeds_DecayChain` | tellurium-135, iodine-135 and xenon-135 through both beds with 100 volumes and unequal $K_j$; the residence time grows in the first bed, the flow doubles in the second | outflows and decay heat within 2.5 % of the exact solution |
| `TRANSFORMTest.Fluid.TraceSubstances.AdsorberBeds_StoppedFlow` | both beds while the flow falls to zero, rests and starts again, a parent and its daughter and iodine-135 and xenon-135; a `TraceSeparator` without `port_sepFluid` | flows behind the beds by hand within 1e-4, none at rest; concentrations behind the separator within 1e-6 |
| `TRANSFORMTest.Fluid.TraceSubstances.AdsorberBeds_HeatBalance` | both beds in steady state with water, a pressure drop, decay heat and a heat port that heats, then cools | the enthalpy rise equals the heat given and each volume has the temperature that follows from it, relative 1e-4 |
| `TRANSFORMTest.Fluid.TraceSubstances.AdsorberBeds_SteadyEnergy` | both beds in steady state with humid air of 0.3 and 0.2 kg/kg of water and a heat port, the sparse bed with reversed flow; both without flow | temperature behind the bed within 0.05 K of the heat balance with the IAPWS enthalpies of humid air and steam, enthalpy rise by hand; the start temperature without flow |
| `TRANSFORMTest.Fluid.TraceSubstances.AdsorberBeds_DecayEnergies` | the default energies of the sparse bed, for a precursor group, tellurium-135, iodine-135 and xenon-135 that all decay in it; the other bed with the same energies given | heat of each volume and temperature rise by hand, relative 1e-4 |
| `TRANSFORM.Fluid.TraceComponents.Examples.TraceDecayAdsorberBed_Test` | first bed without daughters, inlet concentration halved | regression-locked |
| `TRANSFORM.Fluid.TraceComponents.Examples.TraceDecayAdsorberBed_sparseMatrix_Test` | sparse bed with precursor groups and isotopes, inlet concentration halved | regression-locked |

![Iodine-135, xenon-135 and decay heat of both beds against the exact solution](figure.svg)
