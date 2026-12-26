# Solid volumes with one temperature or concentration

`HeatAndMassTransfer.Volumes.SimpleWall_noMedia` is a plane wall with one temperature between two heat ports; density, heat
capacity and conductivity are inputs. The default properties are those of `Media.Solids.CustomSolids.Lambda_fT_d_7763_cp_fT`, whose conductivity falls up to 1073 K and is constant above ([solid-properties](../solid-properties/README.md)). `Resistances.Mass.Plane` is the diffusion resistance of a plane layer, and
`Volumes.UnitVolume_wTraceMass` a volume with one concentration for each substance; joined in a row they divide a slab into volumes.

## Equations

Wall with the thickness $\delta$, the area $A$ and the resistance $R = \delta/(\lambda A)$:

$$m\, c_p \frac{dT}{dt} = \dot Q_a + \dot Q_b + \dot Q_{gen}, \qquad \dot Q_{a,b} = \frac{T_{a,b} - T}{R/2}$$

With one of `exposeState_a` and `exposeState_b` true, that port is at $T$ and the other is joined to it through all of $R$; with
both true, both ports are at $T$. The mass $m = \rho \delta A$ is that at the start of the run and stays fixed. Where $c_p$ is an expression of $T$, the stored energy changes by $m \int c_p\, dT$, the integral of the right side in time; the output $U = m c_p (T - T_{ref})$ is the stored energy only for a constant $c_p$. `Volumes.UnitVolume`, the volume with one port that `UnitVolume_wTraceMass` and `ModelicaMethod.Conduction_1D` are built on, has the same balance.

The conductivity in $R$ is that at the mean temperature of the wall: $\lambda(T)$ with $T$ in the middle, and $\lambda((T_a + T_b)/2)$ where one port is at $T$. For a conductivity
linear in the temperature the steady heat flow $\frac{A}{\delta} \int_{T_b}^{T_a} \lambda\, dT$ is then exact. `SimpleWall_Cylinder` is the same wall with $R = \ln(r_2/r_1)/(2 \pi \lambda L)$.

Diffusion through a layer, for each substance $k$, and a slab of the thickness $L$ that starts at $c_0$ and has $c_s$ at both faces:

$$\dot n_k = \frac{D_k A}{\delta} (c_{a,k} - c_{b,k}), \qquad \frac{\bar c - c_s}{c_0 - c_s} = \frac{8}{\pi^2} \sum_{j=0}^{\infty} \frac{1}{(2j+1)^2} \exp\left(-\frac{(2j+1)^2 \pi^2 D_k t}{L^2}\right)$$

A layer with one face at $c_s$ and the other closed is half of such a slab, so $L$ is then twice the thickness of the layer: 20 mm for the 10 mm of `MassPlane_Slab`.

`HeatExchangers.Components.WallAndInsulationHX` is the wall of a shell and its insulation, each with one temperature, along each shell volume of the length $L$. With the radii $r_1$ inside the wall, $r_2$ between wall and
insulation and $r_3$ outside, the wall at the temperature of its port, and the insulation at that of $r_2$:

$$R_w = \frac{\ln(r_2/r_1)}{2 \pi \lambda_w L}, \quad R_i = \frac{\ln(r_3/r_2)}{2 \pi \lambda_i L}, \quad R_a = \frac{1}{\alpha_a 2 \pi r_3 L}, \qquad
C_w \dot T_w = \dot Q + \dot Q_{gen} - \frac{T_w - T_i}{R_w}, \quad C_i \dot T_i = \frac{T_w - T_i}{R_w} - \frac{T_i - T_a}{R_i + R_a}$$

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.HeatAndMassTransfer.LumpedWall_GivenProperties` | five walls of 40 mm and 0.5 m² (36 kJ/K, 0.00533 K/W): between two temperatures with a heat source of 1.5 kW, with each port at the wall temperature, with both ports at it and a heat capacity that rises with the temperature, and with a steady balance; four parallel volumes of 2 l that take two substances through the mass port while one is lost and the other released inside | temperatures and heat flow rates match the exponential solutions and the root of the integrated energy balance, and the concentrations (from 5 to 3.5 and from 1 to 8.5 mol/m³) the mole balance, by hand within 1e-5 |
| `TRANSFORMTest.HeatAndMassTransfer.LumpedWall_HotDefault` | two walls with the default material, heated from 700 to 1400 K and from 850 to 1556 K: `SimpleWall_noMedia` and `SimpleWall` with `Lambda_fT_d_7763_cp_fT` | temperatures and heat flow rates match the balance above, integrated outside Modelica, within 1e-5 |
| `TRANSFORMTest.HeatAndMassTransfer.LumpedWall_ExposedState` | `SimpleWall_Cylinder`, `SimpleWall` and `SimpleWall_noMedia` with one port at the wall temperature: insulation of a pipe and flat insulation between a hot face that rises from 450 to 750 K and air at 290 K, a wall with the default properties between that face and one at 290 K, and an insulation that cools from 800 K | heat flow rates and temperatures match the integral of the conductivity, and the balance of the last wall integrated outside Modelica, within 1e-5 |
| `TRANSFORMTest.HeatAndMassTransfer.LumpedSolids_VariableHeatCapacity` | a wall of 10 mm with the default heat capacity (461 J/(kg K) at 300 K, 606 at 662 K) heated with 80 kW; three parallel `UnitVolume` with $c_p = 200 + 1.5\,T$ cooled from 900 to 532 K; one whose heat capacity rises with time | temperatures match the integral of the heat capacity by hand within 1e-6 |
| `TRANSFORMTest.HeatAndMassTransfer.Resistances.MassPlane_Slab` | three equal slabs of 10 mm in parallel, one side at a fixed concentration and the other closed, with 20 and with 5 volumes; one substance diffuses in (2e-8 m²/s, from 2 to 8 mol/m³), another out (8e-8 m²/s, from 5 to 3 mol/m³) | with 20 volumes the mean concentrations are within 0.3 % and the flow into the slabs within 1 % of the series from 100 s on; with 5 volumes the mean concentrations are within 1e-5 of the exact solution of the five balances, which itself is up to 5 % from the series at 100 s and 0.8 % at 1000 s |
| `TRANSFORMTest.HeatExchangers.WallAndInsulation_Loss` | two shell volumes of unequal radius, length, wall, insulation, ambient and start temperature that heat up for 40,000 s, one with a heat source | heat flow rates and temperatures match the two balances solved outside Modelica within 1e-5 |

The error of a divided slab is largest at the start, while the change of concentration has not yet passed the first volume.
