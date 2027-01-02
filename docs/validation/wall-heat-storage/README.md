# Heat stored by walls and solid volumes

The solids of `TRANSFORM.HeatAndMassTransfer` (`DiscretizedModels.Conduction_1D/2D/3D`, `HMTransfer_1D/2D/3D`, the volumes and
walls in `Volumes`, and the finite difference cylinder `ClassicalMethod.Cylinder_FD` of the fuel models) store the heat of a
fixed mass, also when the density falls with temperature or when the size changes in time.

## Fixed mass

Volume $i$ with the size $V_i$ holds the mass

$$m_i = V_i(0)\, \rho_\mathrm{ref}, \qquad \rho_\mathrm{ref} = \rho(T_\mathrm{ref})$$

with the size at the start of the run and the density at the reference temperature of the material, 25 °C for most
(`ds_reference` or `d_reference`, which can be set). The mass does not depend on the start temperature. The geometry is that of
the cold part; thermal expansion of the areas and lengths is not modeled.

With the specific internal energy $u(T)$, equal to the specific enthalpy $h(T)$ in the solids:

$$m_i \frac{du_i}{dt} = \sum \dot Q_i$$

where $\sum \dot Q_i$ is all heat that enters by conduction, through ports and from sources.

## Size that changes in time

The volumes are pieces of material that are stretched or compressed: $m_i$ stays, so an insulated wall keeps its temperature.
The moles of trace substances stay too, and the concentration is $C_i = n_i/V_i(t)$. Material that is really added or lost, as by
corrosion, is not modeled.

## Material that moves through the volumes

With `velocity_1` ($w$, in `Conduction_1D` and `HMTransfer_1D`) the mass flow rate through a face of the area $A$ is

$$\dot m = w\, \rho_\mathrm{ref} A$$

the same at every face when the cross-section is uniform, so each volume keeps its mass. The enthalpy at a face is that of the
volume, or the port, the material comes from:

$$m_i \frac{du_i}{dt} = \sum \dot Q_i + \dot m\, (h_{i-1} - h_i) \qquad (w > 0)$$

## Temperature along one direction

`summary` of `Conduction_2D/3D` and `HMTransfer_2D/3D` has the temperature along each direction, averaged by mass over the
other directions. In two directions:

$$T_{1,i} = \frac{\sum_j m_{ij} T_{ij}}{\sum_j m_{ij}}, \qquad T_{2,j} = \frac{\sum_i m_{ij} T_{ij}}{\sum_i m_{ij}}$$

## Tests

All in `TRANSFORMTest.HeatAndMassTransfer.DiscretizedModels`.

| Test | What it checks | Result |
| --- | --- | --- |
| `FixedMass_UO2Pulse` | fuel rods of uranium dioxide at 600 K, 40 GW/m³ for 0.1 s and then 0.3 GW/m³: `Conduction_1D` with five volumes and `Cylinder_FD` with six nodes; an insulated `UnitVolume_withMedia` that gets 4.6 GJ/m³ | temperatures of a separate solution of the same balances (1870.4 and 1871.2 K at the center after 1 s) and 1737.5 K by hand, within 2e-4; mass of the rod within 1e-6 |
| `FixedMass_ChangingSize` | insulated cylinders heated with 1 MW each while the outer radius goes from 60 mm to 63, 57 and back to 60 mm: `Conduction_1D/2D/3D`, `HMTransfer_1D`, `UnitVolume_withMedia`, `UnitVolume`, `SimpleWall_Cylinder`, `SimpleWall_noMedia`, `Cylinder_FD` | temperatures and concentration by hand within 1e-4 |
| `FixedMass_HeatBalance` | walls of steel (1-D), a zirconium alloy (2-D) and uranium carbide (3-D) heated from 300 to 900 K; steel strips that move at 2 mm/s through ten volumes, in both directions | heat taken is mass times rise of the enthalpy at any time, within 1e-4, and in all within 2e-4 of the values by hand; strip temperatures of a separate solution of the ten balances within 2e-4 |
| `FixedMass_GivenPower` | insulated steel solids from 900 K whose volumes, of different sizes, get 1 kW per kg of the mass given by hand: `SimpleWall`, `SimpleWall_Cylinder`, `Conduction_2D/3D`, `Cylinder_FD`, the tube wall of `GenericDistributed_HX_withMass`, `ModelicaMethod.Conduction_1D/12D/123D` | the same temperature in every volume, 1226.4 K after 200 s (1300 K with a heat capacity of 500 J/(kg K)), within 5e-5 |
| `Conduction_TemperatureProfiles` | insulated ring (2-D) and sector of a ring (3-D), volumes of unequal size and density, given start temperatures; a steady plate without mass | the temperatures along each direction are the averages by mass, plain averages without mass, calculated by hand, at the start and when the temperature has become the same everywhere, within 0.001 K |
| `StartValues_TableMaterial` | insulated blocks of 2, 2 x 2 and 2 x 2 x 2 volumes that start at different temperatures, of a material whose energy comes from a table search without a derivative; one wall of a material made from the base class `PartialAlloy` | the given start temperatures, then a sum of one exponential function per direction by hand, within 1e-5 |

Only the reference density of materials is used, not a measured heat content: the tests check the balance, not the property fits.
