# Properties of solids and molar masses of the elements

This page covers the solids in `TRANSFORM.Media.Solids` whose density $d$, heat capacity $c_p$, conductivity $\lambda$ and
enthalpy $h$ were compared with published values, and the molar masses in `TRANSFORM.PeriodicTable`. The formulas are on the
help page of each material.

## Enthalpy

The conduction models store energy as mass times enthalpy. The enthalpy must therefore be the integral of the heat capacity:

$$h(T) = \int_{T_\mathrm{ref}}^{T} c_p(T')\, \mathrm{d}T'$$

The tests check this for the materials listed as "enthalpy" below. The integrals are calculated by hand with Simpson's rule from the published heat capacity.

Beryllium changes its structure at 1527 K. The heat this takes, 760 kJ/kg, is spread over 33 K to both sides with `Math.spliceTanh`, and the heat capacity is the derivative of that
enthalpy, so both contain it. At 1560 K, the melting point, all of it is taken up.

The metal fuels `UZr` and `UPuZr` do the same with their changes of structure, 20 kJ/kg at 940 to 1000 K and about 30 kJ/kg at 600 to 650 °C. A solver could step over such a narrow range and lose its heat. In
these materials and in beryllium, the constant `Ts_event` holds the start, the middle and the end of the range. Volumes, divided solids and the rods of `Cylinder_FD` compare their temperatures with it, which makes the solver stop there.

`PartialSimpleAlloy_SplineBased` (molybdenum, tungsten) puts a cubic between two rows $i$ and $i+1$ of the table of the heat capacity, with the slopes $c'$ at the rows. `Math.csplineIntegral` integrates it: a whole interval of the width $\Delta$ gives

$$\frac{\Delta}{2}(c_i + c_{i+1}) + \frac{\Delta^2}{12}(c'_i - c'_{i+1})$$

## Metals and alloys

| Material | Property | Reference | Range | Difference |
| --- | --- | --- | --- | --- |
| SS304, SS316 | conductivity | AK Steel, 16.2 W/(m K) at 100 °C and 21.4 at 500 °C | 100 to 500 °C | none |
| SS304_TRACE, SS316_TRACE | density, conductivity | ANL-75-55 | 400 to 1000 K | none, same equations |
| SS304_TRACE, SS316_TRACE | heat capacity, enthalpy | ANL-75-55, Table 2 | 300 to 1700 K | within 0.1 %, the digits of the table |
| AlloyN, Hastelloy_N_Haynes | conductivity | Haynes International, brochure H-2052 | 200 to 700 °C | within 3 % |
| AlloyN | heat capacity | Georgia Institute of Technology, measurements | 400 to 700 °C | within 5 % |
| Hastelloy_N_Haynes | heat capacity / enthalpy | table of the supplier in INL/EXT-11-23076, Table 2-20 | 100 to 700 °C | within 2 % / 1 % |
| ZrNb_E125 | density, heat capacity, conductivity, enthalpy | IAEA-THPH, Eqs. 6.20 to 6.22 | 400 to 1000 K | none, same equations |
| HT9 | conductivity | Leibowitz and Blomquist 1988, Eq. 6 below 1027 K, Eq. 7 above 1050 K | 400 to 1200 K | none, same equations, joined smoothly between |
| Beryllium | heat capacity, enthalpy | NIST-JANAF tables | 400 to 1400 K | none, same equation |
| Beryllium | enthalpy, integral of the heat capacity | NIST-JANAF, table Be-001 | 1400, 1500 and 1560 K, across the change of structure at 1527 K | within 0.03 % |
| Beryllium | conductivity | IAEA-THPH, Table 4.11 | 100 to 1287 °C | within 1 % |
| Molybdenum | conductivity / heat capacity, enthalpy | IAEA-THPH / NIST-JANAF tables | 600 to 1500 K | within 3 % |
| Rhenium | conductivity | Ho, Powell and Liley 1972 | 300 to 2600 K | within 1 % |
| Tungsten | conductivity / heat capacity, enthalpy | IAEA-THPH / NIST-JANAF tables | 600 to 1500 K | within 3 % / 1 % |
| Cr225Mo1 | density; heat capacity, enthalpy | IAEA-THPH, Table 6.10 for low-alloy steel; Table 6.13 and Eq. 6.23 for steels with 2 % chromium | 20 to 1000 °C | none; within 0.3 % |
| Inconel625 | heat capacity / conductivity | Special Metals, bulletin | 21 to 982 °C | within 0.5 % / 1.2 % |
| Inconel690 | conductivity | Special Metals, bulletin SMC-079 | 100 to 1000 °C | within 0.5 % |
| Copper.OFHC_RRR200 | conductivity | NIST, mean for ratios of 150 and 300 | 100 to 300 K | within 3 % |
| Copper.OFHC_RRR200 | conductivity | Ho, Powell and Liley 1972 | 400 to 700 K | none, same table |
| Copper.OFHC_RRR200 | heat capacity / enthalpy | NIST, OFHC copper, and NIST-JANAF tables | 50 to 700 K / 100 to 700 K | within 1.5 % |
| Sodium | density, heat capacity | IAEA-THPH, Table 3.14 at 943 K | constant | none |

## Fuel, graphite and insulation

| Material | Property | Reference | Range | Difference |
| --- | --- | --- | --- | --- |
| UO2, 5 % porosity | density, heat capacity, conductivity, enthalpy | ORNL/TM-2000/351, Eqs. 4.1, 4.2 and 6.2 | 500 to 1500 K | none, same equations |
| UC | density, heat capacity, conductivity, enthalpy | IAEA-THPH, Eqs. 2.80 to 2.84 | 400 to 1500 K | none, same equations |
| UN | density at 1000 K, heat capacity, conductivity, enthalpy | IAEA-THPH, Eqs. 2.70 to 2.74 | 400 to 1500 K | none, same equations |
| UZr, 10 % zirconium | density, heat capacity, enthalpy, conductivity | INL/EXT-15-36520 Rev. 3, Eqs. 8, 18, 28 and 39; Takahashi 1989, Table 3, above 1000 K | 300 to 1300 K | none, same equations |
| UZr, 6 % zirconium | heat capacity | measured, Takahashi 1989, Table 3 | 300 to 1000 K | within 12 % |
| UPuZr, 15 % plutonium, 10 % zirconium | density, heat capacity, enthalpy, conductivity | INL/EXT-15-36520 Rev. 3, Eqs. 8, 51 and 52, Tables 29 to 31; SAS4A manual, Eq. A10.2-1 | 300 to 1300 K | none, same equations |
| UPuZr, 18.4 and 14.7 % plutonium | conductivity | measured, INL/EXT-15-36520 Rev. 3, Table 33 | 200 to 900 °C | within 12 % and 10 % |
| B4C | heat capacity, enthalpy | NIST-JANAF, table C-008 | 400 / 600 / 1000 to 2600 K | within 2.5 % / 1 % / 0.2 % |
| B4C | conductivity | NUREG/CR-6150, Vol. 4, Eqs. 8-8 and 8-9 | 300 to 2600 K | none, same equations |
| Concrete | heat capacity, enthalpy, conductivity | NUREG/CR-7031, Eqs. 2.118 to 2.121 and 2.87; Eq. 2.120 with 1000 where 900 is printed, so that it joins Eq. 2.119 | 20 to 940 °C | none, same equations |
| B4C, concrete | density | PNNL-15870 | constant | none |
| Graphite | heat capacity | IAEA-THPH, Table 4.4 | 500 to 1500 K | within 3 % |
| FOAMGLAS | conductivity | Owens Corning, data sheet | 10 to 204 °C | within 3 % |
| FOAMGLAS | enthalpy | Owens Corning, heat capacity 0.77 kJ/(kg K) | 400 to 1400 K | none |
| Lambda_fT_d_7763_cp_fT | conductivity, constant above 800 °C | EN 1993-1-2:2005, clause 3.4.1.3, carbon steel, 27.3 W/(m K) | 800 to 1200 °C | 3 % |
| Glass fiber | heat capacity, enthalpy | NCEL CR 83.005, Table 3-14, 0.23 Btu/(lb °F), organically bonded | 300 to 600 K / 400 to 600 K | within 0.4 % |
| YSZ | molar mass, that of ZrO2 | NIST | - | within 0.1 % |
| Helium in a gap, 1 bar | density, conductivity, enthalpy | IAEA-THPH, Table 3.2 | 100 to 1100 °C | within 0.2 %, 0.5 % and 0.1 % |
| Helium in a gap, 1 bar | conductivity | CoolProp | 0 to 1500 °C | within 7 % |
| Zirconium hydride | density | IAEA-THPH, Table 4.2 | room temperature | within 0.5 % |
| Zirconium hydride | heat capacity, enthalpy | LA-UR-24-23049, Fig. 7 | 300 to 900 K / 400 to 900 K | none, same equation |
| Zirconium hydride | conductivity | diffusivity of INL/RPT-22-68555 Rev. 2, Eq. 9, times density and heat capacity | 300 to 900 K | within 1 % |

## Elements

The molar masses of 20 elements agree with *Atomic Weights and Isotopic Compositions* of NIST within 0.01 %, lithium and
molybdenum within 0.02 %.

## Polynomials

`Media.Interfaces.Solids.Polynomials_Temp` works on $p(u) = p_1 u^{n-1} + \ldots + p_{n-1} u + p_n$: value, first and second derivative, integral between two limits, fit by least squares, and the time derivatives of
these. `evaluateWithRange` goes on along the tangent outside a range.

## Tests

| Test | Checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Media.Solids.FiberGlass_HeatCapacity` | heat capacity and enthalpy of glass fiber from 300 to 600 K | within 0.4 % |
| `TRANSFORMTest.Media.Solids.Metals_Sources` | 27 values of the first table | all within the differences given |
| `TRANSFORMTest.Media.Solids.SteelTRACE_HeatCapacity` | heat capacity of SS304_TRACE and SS316_TRACE from 300 to 1700 K, and their enthalpy from 400 K | within 0.1 % |
| `TRANSFORMTest.Media.Solids.Nonmetals_Sources` | 25 values of the second table and two custom solids | all within the differences given |
| `TRANSFORMTest.Media.Solids.Beryllium_Conductivity` | conductivity of beryllium from 300 to 1560 K | within 1 % |
| `TRANSFORMTest.Media.Solids.Enthalpies_FromHeatCapacity` | enthalpy of beryllium, UN, UC, alumina and cellular glass from 400 to 1400 K; enthalpy of beryllium and the integral of its heat capacity from 1360 to 1560 K; enthalpy of copper from 0 to 2 K | within 0.01 %; within 0.03 %; within 1e-6 of the integral of its own heat capacity |
| `TRANSFORMTest.Media.Solids.SplineAlloys_Enthalpy` | enthalpy of tungsten, molybdenum and a table of four rows from 260 to 1360 K, its time derivative, a heated block of tungsten | within 1e-7 of the integrals calculated outside Modelica; block within 2e-6 |
| `TRANSFORMTest.Media.Solids.Alloys_Tables` | heat capacity, enthalpy and density of Cr225Mo1, heat capacity and conductivity of Inconel 625, conductivity of Inconel 690 at rows of the tables | all within the differences given |
| `TRANSFORMTest.Media.Solids.OwnFunctions_Materials` | a material that extends UO2 or Inconel 625 and replaces the conductivity or the density: a steady plate, heat capacity, conductivity, density | law of Fourier and straight lines by hand, ORNL/TM-2000/351, Eq. 4.2, within 1e-6 |
| `TRANSFORMTest.Media.Solids.Copper_HeatCapacity` | heat capacity, enthalpy and conductivity of copper from 50 to 750 K | within 1.5 % |
| `TRANSFORMTest.Media.Solids.Helium_GapGas` | helium as the material of a fuel gap; `use_constantDensity = true` | all within the differences given |
| `TRANSFORMTest.Media.Solids.Rhenium_Conductivity` | conductivity of rhenium from 300 to 2600 K and its limit below 0 K | within 1 % |
| `TRANSFORMTest.PeriodicTable.Elements_AtomicWeights` | molar mass, atomic number, number of natural isotopes | all within the differences given |
| `TRANSFORMTest.Media.Solids.ZircHydride_Properties` | heat capacity, enthalpy and conductivity of zirconium hydride from 300 to 900 K | all within the differences given |
| `TRANSFORMTest.Media.Solids.MetalFuels_Properties` | density, heat capacity, enthalpy and conductivity of the metal fuels from 300 to 1300 K; heat capacity and conductivity of other contents | equations within 1e-4; measured values within 12 % |
| `TRANSFORMTest.Media.Solids.BoronCarbideConcrete_Properties` | boron carbide from 300 to 2600 K, concrete from 20 to 940 °C | all within the differences given |
| `TRANSFORMTest.Media.Solids.MetalFuels_RodHeatedAndCooled` | temperature of metal fuel in a rod of `Cylinder_FD` and in the three solids of `ModelicaMethod`, heated and cooled through the change of structure | energy balance solved outside Modelica, within 3e-4 |
| `TRANSFORMTest.Media.Solids.SolidBlocks_Heated` | temperature of blocks of the metal fuels, boron carbide, concrete and beryllium heated with constant power, through the changes of structure; the regions of the three that change | energy balance solved outside Modelica, within 3e-4 and 1e-5 |
| `TRANSFORMTest.Media.Solids.Beryllium_StructureChange` | temperature of a block of beryllium heated through its change of structure, with a tolerance of 1e-3 | energy balance solved outside Modelica, within 0.5 % |
| `TRANSFORMTest.Media.Solids.Polynomials_Functions` | a cubic and a parabola fitted to five points, along a path through both ends of the range; an integral whose two limits change | polynomial by hand, least squares and difference quotients outside Modelica, within 1e-5 |
| `TRANSFORMTest.Media.Solids.HastelloyN_HeatCapacity` | heat capacity and enthalpy of Hastelloy N from 100 to 700 °C | within 2 % and 1 % |

Not compared with a source: the conductivity of graphite, glass fiber and, below 800 °C, the custom solid with
temperature-dependent values, the heat capacity of alumina, the enthalpy of alloy N, rhenium and alumina (compared with the integral of their own heat capacity). Not covered
by a test: density, heat capacity and conductivity of YSZ, density and conductivity of alumina.
