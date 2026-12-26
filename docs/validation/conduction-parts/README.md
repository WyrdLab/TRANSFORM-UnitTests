# Heat of a current, changing areas at a wall, and the finite difference cylinder

This page covers parts of `TRANSFORM.HeatAndMassTransfer.DiscritizedModels`: the heat of an electric current
(`BaseClasses.Dimensions_1/2/3.OhmicHeatGeneration`), and from the package `ClassicalMethod` the connection of zones of
changing area to a wall (`Interfaces.VariableArea`), convection at an end face
(`BoundaryConditions.Convection_constantArea_2DCyl`) and the cylinder `Cylinder_FD`.

## Heat of a current

The current $I_i$ through volume $i$ runs along dimension 1, so only the faces of that dimension count:

$$\dot Q_i = R_i I_i^2, \qquad R_i = \frac{\rho_e\, \Delta_i}{(A_{1,i} + A_{1,i+1})/2}$$

Volumes that lie side by side each carry their own part of the current.

## Zones of changing area at a wall

`VariableArea` lays zones $i$, such as liquid and vapor, along wall areas $j$ of fixed size, both with the same total
area. With $w_{ij}$ the part of zone $i$ that lies on wall area $j$, so that $\sum_j w_{ij} = 1$,

$$T_i = \sum_j w_{ij} T_j, \qquad \dot Q_j = -\sum_i w_{ij} \dot Q_i$$

A zone sees the mean temperature of the wall it covers, and its heat goes into the wall areas by the same parts. The sum
of all heat flows is zero only if the parts of every zone add up to 1. The parts come from `TRANSFORM.Math.meanFactor`.
The model checks that they do, and that the parts of all zones on a wall area add up to the size of that area,
$\sum_i w_{ij} A_i = B_j$, both within $10^{-6}$; if not, the run stops with a message. A zone without area has $w_{ij} = 1$ on the wall
area at its border: it has the temperature of the wall there and gives its heat to it.

## End faces of the cylinder

The nodes of `Cylinder_FD` lie on the axis or the inner surface, on the outer surface and between them. At an end face
node $i$ stands for the ring between $r_{i-1/2}$ and $r_{i+1/2}$, halfway to its neighbors, or up to the edge of the face:
$A_i = \pi (r_{i+1/2}^2 - r_{i-1/2}^2)$. `Convection_constantArea_2DCyl` uses these areas for evenly spaced nodes.
`T_topAvg` and `T_bottomAvg` are plain averages over the nodes of the face.

## Conductivity that depends on temperature

In a long rod with uniform heat $\dot q$ per volume and surface temperature $T_s$

$$\int_{T_s}^{T(r)} \lambda\, dT = \frac{\dot q\, (r_o^2 - r^2)}{4}$$

For a conductivity that is linear in temperature the integral is $\lambda((T + T_s)/2)\,(T - T_s)$.

## Conduction in one direction

The methods `NodeCentered_1DRadial`, `AxVolCentered_1DRadial`, `NodeCentered_1DAxial` and `AxVolCentered_1DAxial` of `Cylinder_FD` leave out one of the two directions. With a uniform source the
temperature between the nodes is a parabola, which they give exactly on even spacing. A rod cooled at its surface with the coefficient $\alpha$, and a rod between the end temperatures $T_0$ and $T_1$:

$$T(r) = T_f + \frac{\dot q r_o}{2 \alpha} + \frac{\dot q (r_o^2 - r^2)}{4 \lambda}, \qquad T(z) = T_0 + (T_1 - T_0) \frac{z}{L} + \frac{\dot q}{2 \lambda} z (L - z)$$

In the `AxVolCentered` methods the first and the last node lie at the centers of the end volumes, and $z$ and $L$ count from there. `Convection_FD` is $\dot Q_i = \alpha_i A_i (T_i - T_{f,i})$ at each node.

## Between a cylinder and a pipe

- `AxialPowToNodeVolHeat_2DCyl` gives a node the mean of the volumetric heat of the two sections beside it, and an end node that of its only section. An end node stands for half a section, so the
  heat of all nodes is the power of all sections.
- `NodeToVolumeHeatPort` puts pipe volume $i$ at the mean temperature of the nodes $i$ and $i+1$ and gives it half of the heat of each, but all the heat of an end node. The missing equation is that the first
  node gives half of the heat of the first volume, which holds for an even heat flux; nothing similar is set at the last node.
- `ScalePower` multiplies the heat of one element by the number of elements at the same temperatures, and can reverse the order of the nodes.

## Tests

All in `TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels`.

| Test | What it checks | Result |
| --- | --- | --- |
| `OhmicHeat_2D3D` | a bar divided 4, 4 x 2 and 4 x 2 x 3, a disk with the current along its radius, and the same disk divided 2 x 3 x 2 | $\rho_e L/A$ within 1e-6; $\rho_e \ln(r_2/r_1)/(2 \pi b)$ within 5e-4 with ten volumes; with two volumes the sum of the two resistances within 1e-6 |
| `VariableArea_Balance` | two zones with a moving border over four wall areas, and four zones over two | heat flows as solved by overlap outside Modelica, within 1e-6 |
| `VariableArea_EmptyZone` | two zones, the first empty at the start and the second at the end, over three wall areas; three zones whose middle one becomes empty; all get heat throughout | heat flows and temperatures as solved by overlap outside Modelica, within 1e-6; the wall gets all the heat |
| `ClassicalCylinder_LargeTube` | an insulated tube of 0.7 to 3.1 m radius and 3.66 m length with evenly spaced nodes, whose positions are rounded, heated by the same source everywhere, and a rod whose 24 volume centers are rounded to 1 mm, with its average temperature and heat capacity | $\dot q\,t/(\rho c_p)$ and $\dot q V$ by hand within 1e-6 |
| `ClassicalCylinder_EndFaces` | node areas, heat through an end face of a rod and a ring, average temperatures | values by hand within 1e-6 |
| `ClassicalCylinder_VariableConductivity` | `Cylinder_FD` with stainless steel, 80 kW/m³, and the exact solution in the library example `Cylinder_NodeCentered_2O_vs_Analytic_1Dradial` | exact solution within 1e-6; `Cylinder_FD` with 20 nodes agrees with it within 1e-3 |
| `ClassicalCylinder_SteadyMethods` | the four 1-D methods with 3 to 9 nodes in the direction of the heat, 0 to 8 MW/m³, and `Convection_FD` with a coefficient and a fluid temperature that differ with the height | the parabolas above within 1e-6 |
| `ClassicalCylinder_TransientMethods` | the four 1-D methods while tubes cool from the surface, with 5 and 20 nodes, and while a cosine along the axis fades, with 4 and 16 nodes | the balances of the nodes solved outside Modelica within 1e-5; the inner surface of the tubes is within 0.4 K of the exact solution with 5 nodes and within 0.02 K with 20, of a fall of up to 142 K |
| `Classical_Interfaces` | `AxialPowToNodeVolHeat_2DCyl`, `NodeToVolumeHeatPort` between resistances, and `ScalePower` in both orders | mean values and heat balances by hand within 1e-6 |
