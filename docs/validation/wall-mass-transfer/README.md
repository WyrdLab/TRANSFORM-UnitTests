# Mass transfer from a flow to the wall

The models in `TRANSFORM.HeatAndMassTransfer.ClosureRelations.MassTransfer.Models` give the mass transfer coefficient
$\alpha_M$ of each segment $i$ and substance $j$ for `Resistances.Mass.ConvectionMedia`, from a Sherwood number:

$$\alpha_{M,ij} = \mathrm{Sh}_{ij}\, \frac{D_j}{d}, \qquad \dot n_{ij} = \alpha_{M,ij}\, A_i\, (C_{w,ij} - C_{ij}), \qquad
\mathrm{Sc}_j = \frac{\mu}{\rho D_j}$$

$D_j$ is the diffusion coefficient, $d$ the diameter and $A_i = \pi d\, l_i$ the wall of the segment.

`Shs_SinglePhase_Overall` has a laminar (Sieder-Tate) and a turbulent (Dittus-Boelter) value for a pipe of length $L$:

$$\mathrm{Sh}_{lam} = 1.86 \left(\mathrm{Re}\, \mathrm{Sc}\, \frac{d}{L}\right)^{1/3}, \qquad
\mathrm{Sh}_{turb} = 0.023\, \mathrm{Re}^{0.8}\, \mathrm{Sc}^{0.4}$$

Below Re = 2300 the first holds, above 4000 the second, with the size of the Reynolds number in both flow directions.
Between them the model joins the two smoothly. `Shs` takes the Sherwood number from the user.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.HeatAndMassTransfer.MassTransfer.Sherwood_Regions` | water with two substances in a pipe of three segments, laminar, in transition and turbulent with backward flow; a pipe with as many segments as substances; given Sherwood numbers with a length of their own | the equations above, calculated outside Modelica, within 1e-6; the value between the two regions is only kept from changing |
