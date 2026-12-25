# Unit conversions

`TRANSFORM.Units.Conversions.Functions` holds one package for each quantity. `from_X` converts a number from the unit X to the SI unit,
`to_X` from the SI unit to X. `TRANSFORM.Units.Conversions.Models.Conversion` applies one of these functions to a signal.
A sensor offers the functions built on `BaseClasses.to` of its quantity as the unit of its icon.

## Equations

With the scale $a$ and the offset $b$ of a unit,

$$y_{from} = a\,u + b, \qquad y_{to} = \frac{u - b}{a}$$

The offset is zero except for temperatures in degrees Celsius and Fahrenheit. All scales follow from these definitions:

| Unit | Definition |
| --- | --- |
| inch, foot | 0.0254 m, 0.3048 m |
| pound (avoirdupois) | 0.45359237 kg |
| pound-force, psi | the weight of a pound at 9.80665 m/s2; pound-force per square inch |
| horsepower (mechanical) | 550 foot pounds-force per second |
| gallon | US liquid gallon, 231 cubic inches |
| atmosphere, torr | 101325 Pa; 1/760 of it |
| inch of mercury (conventional) | mercury of 13595.1 kg/m3 at 9.80665 m/s2 |
| meter of water | water of 998.2071 kg/m3 (20 degC, 101325 Pa) at 9.80665 m/s2 |
| calorie, Btu (International Table) | 4.1868 J; the heat that warms one pound by 1 degF at 1 cal/(g.K), 1055.05585262 J |
| electronvolt | 1.602176634e-19 J |
| curie, barn | 3.7e10 Bq; 1e-28 m2 |
| year | 365 days |
| degree Celsius, Fahrenheit, Rankine | 0 degC = 32 degF = 273.15 K; 1 degF = 1 degR = 5/9 K |

Compared with the NIST Guide for the Use of the International System of Units (Special Publication 811, appendix B), the scales that
follow from these definitions agree for 24 units in all seven digits printed there.

Some scales in the library are rounded. The relative differences from the definitions are 2.1e-6 for the megaelectronvolt, 1.2e-6 for the
pound-force, 8.2e-7 for the pound and everything per or with it (mass, mass flow rate, density, viscosity), 4.7e-7 for the gallon as a volume,
4.3e-7 for the specific heat capacity in Btu/(lb.degF) and cal/(g.K), 1.7e-7 for the horsepower and 1.1e-7 for the inch of mercury.
All others are within 1.1e-8.

## Tests

Each test of the functions converts a number that rises from 2.5 to 3.5, or from 300 to 400 for temperatures and thermal properties, and compares both ends of the line, which fixes scale and offset.

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Units.Conversions_Geometry` | length, area, volume, angle | the definitions, calculated outside Modelica, within 1e-6 |
| `TRANSFORMTest.Units.Conversions_TimeAndRates` | time, angular velocity, frequency, velocity, volume flow rate, activity | the same, within 1e-6 |
| `TRANSFORMTest.Units.Conversions_Mass` | mass, mass flow rate, density, molar concentration, dynamic viscosity | the same, within 1e-6; units with a pound within 3e-6 |
| `TRANSFORMTest.Units.Conversions_ForceAndEnergy` | force, pressure, energy, power | the same, within 1e-6; pound-force and megaelectronvolt within 3e-6 |
| `TRANSFORMTest.Units.Conversions_Thermal` | temperature, temperature difference, specific heat capacity, specific energy, heat transfer coefficient, thermal conductivity; the model `Conversion` with and without an input port | the same, within 1e-6 |
| `TRANSFORMTest.Units.Conversions_Prefixes` | the SI prefixes from yocto to yotta | the powers of ten, within 1e-6 |
| `TRANSFORMTest.Fluid.Sensors.DisplayUnits_Choices` | the icons of three fluid sensors: volume flow rate in ft3/min, pressure in psi, specific entropy in cal/(g.K) | by hand, within 1e-6 |

Every function is called in both directions. Not covered by a test: the density of the water column, which is taken as given, and which functions a tool offers as the unit of an icon.
