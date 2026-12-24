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

A zone sees the mean temperature of the wall it covers, and its heat goes into the wall areas by the same parts, so the
sum of all heat flows is zero for any numbers of zones and wall areas.

Limits: the $w_{ij}$ come from `TRANSFORM.Math.meanFactor`. They are the overlap only

- with at most as many zones as wall areas, if no wall area contains more than one border between zones;
- with more zones than wall areas, if no zone contains more than one border between wall areas, and none lies across
  the border of two wall areas of different size.

Otherwise the heat is still conserved but spread differently, and the run can stop with an index outside its array.

## End faces of the cylinder

The nodes of `Cylinder_FD` lie on the axis or the inner surface, on the outer surface and between them. At an end face
node $i$ stands for the ring between $r_{i-1/2}$ and $r_{i+1/2}$, halfway to its neighbors, or up to the edge of the face:
$A_i = \pi (r_{i+1/2}^2 - r_{i-1/2}^2)$. `Convection_constantArea_2DCyl` uses these areas for evenly spaced nodes.
`T_topAvg` and `T_bottomAvg` are plain averages over the nodes of the face.

## Conductivity that depends on temperature

In a long rod with uniform heat $\dot q$ per volume and surface temperature $T_s$

$$\int_{T_s}^{T(r)} \lambda\, dT = \frac{\dot q\, (r_o^2 - r^2)}{4}$$

For a conductivity that is linear in temperature the integral is $\lambda((T + T_s)/2)\,(T - T_s)$.

## Tests

All in `TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels`.

| Test | What it checks | Result |
| --- | --- | --- |
| `OhmicHeat_2D3D` | a bar divided 4, 4 x 2 and 4 x 2 x 3, and a disk with the current along its radius | $\rho_e L/A$ within 1e-6; $\rho_e \ln(r_2/r_1)/(2 \pi b)$ within 5e-4 with ten volumes |
| `VariableArea_Balance` | two zones with a moving border over four wall areas, and four zones over two | heat flows as solved by overlap outside Modelica, within 1e-6 |
| `ClassicalCylinder_EndFaces` | node areas, heat through an end face of a rod and a ring, average temperatures | values by hand within 1e-6 |
| `ClassicalCylinder_VariableConductivity` | `Cylinder_FD` with stainless steel, 80 kW/m³, and the exact solution in the library example `Cylinder_NodeCentered_2O_vs_Analytic_1Dradial` | exact solution within 1e-6; `Cylinder_FD` with 20 nodes agrees with it within 1e-3 |
