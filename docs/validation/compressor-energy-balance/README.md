# Compressor (PartialCompressor, Compressor)

`TRANSFORM.Fluid.Machines.BaseClasses.PartialCompressor` is the base of a compressor: it has the
ports, the shaft and the energy balance, and leaves two equations to the class that extends it, one
for the flow rate and one for the isentropic efficiency `eta_is`.

## Equations

With $h_{in}$ the enthalpy entering at `port_a` and $h_{is}$ the enthalpy after an isentropic
compression to the outlet pressure (`Medium.isentropicEnthalpy`), the enthalpy rise is

$$\Delta h_{ideal} = h_{is} - h_{in}, \qquad \Delta h = \frac{\Delta h_{ideal}}{\eta_{is}}, \qquad h_{out} = h_{in} + \Delta h$$

so `eta_is` is the isentropic efficiency of a compressor, $\eta_{is} = (h_{is} - h_{in})/(h_{out} - h_{in})$.
The fluid leaves at `port_b` with $h_{out}$. The energy balance gives the shaft power
`Q_mech` $= \eta_{mech}\,\omega\,\tau$:

$$0 = \dot m\,(h_{in} - h_{out}) + Q_{mech} \quad\Rightarrow\quad Q_{mech} = \dot m\,\Delta h$$

Below the shaft speed $\omega_s$ (`omega_small`, 1 rad/s by default) torque and enthalpy rise fall to 0. With $u = \omega/\omega_s$ and $P = \dot m\,\Delta h/\eta_{mech}$ the
shaft power at full speed,

$$\tau = \frac{P}{\omega_s}\,u\,(3 - 2|u|), \qquad \Delta h = \frac{\Delta h_{ideal}}{\eta_{is}}\,u^2\,(3 - 2|u|) \qquad (|u| < 1)$$

which meets $P/\omega$ at $\omega_s$ with the same value and slope and always acts against the rotation. The torque is largest at $u = 0.75$, $1.125\,P/\omega_s$: with a flow and a pressure
ratio that do not depend on the speed, a weaker drive stays at a low speed.

In compression ($p_{out} > p_{in}$, $\dot m > 0$) $\Delta h$ and $Q_{mech}$ are positive. For an
ideal gas with constant $c_p$ the outlet temperature is

$$T_{out} = T_{in}\left(1 + \frac{(p_{out}/p_{in})^{R/c_p} - 1}{\eta_{is}}\right)$$

## Performance map

`Compressor` adds the two missing equations. A map gives flow, pressure ratio and efficiency along lines of constant speed; the position on a line is $x$, 0 at surge and 1 at choke. With the relative
speed $n$ and the density $\rho$ and the speed of sound $a$ at the inlet,

$$n = \frac{N}{N_{nom}}\frac{a_{nom}}{a}, \qquad \frac{\dot m}{\rho\,a} = \frac{\dot m_{nom}}{\rho_{nom}\,a_{nom}}\,n\,f(n,x), \qquad \frac{\Delta h_{ideal}}{a^2} = \frac{\Delta h_{ideal,nom}}{a_{nom}^2}\,n^2\,g(n,x), \qquad \Delta h = \frac{\Delta h_{ideal}}{\eta_{is}(n,x)}$$

Between the points of a speed line the values follow a smooth curve without new maxima or minima, between two lines they are linear in $n$. Each line is made to rise in $f$ and to fall in $g$ along $x$, so that a
given pressure belongs to one flow. At rest the map has shrunk to one point and the machine is a resistance, $\Delta h_{ideal}/\Delta h_{ideal,nom} = -K_{rest}\,(\dot m/\dot m_{nom})\,|\dot m/\dot m_{nom}|$ at the nominal inlet state; the same loss comes on top in reverse flow. Between the surge line and no flow the pressure rises by about 2 %.
Outside the map the enthalpy rise $\Delta h$ over $n^2$ keeps the value at the edge.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Machines.Compressor_EnergyBalance` | a compressor that extends `PartialCompressor` with $\eta_{is} = 0.8$ and 2 kg/s imposed; air with constant $c_p$ from 1 bar and 300 K; outlet pressure ramped from 1.5 to 3 bar; shaft at a fixed speed. Tracks the outlet temperature, `dh` and `Q_mech` | the outlet temperature equals the formula above (346.0 K at a pressure ratio of 1.5, 438.2 K at 3); `Q_mech` $= \dot m\,\Delta h > 0$ (92.5 kW at 1.5, 277.8 kW at 3) |
| `TRANSFORMTest.Fluid.Machines.Compressor_StartFromRest` | three such compressors with 3 kg/s from 1 to 2.2 bar, $\eta_{mech} = 0.9$ and `omega_small` = 400 rad/s, each with a rotor: driven from rest by 1500 N·m and by 500 N·m, and turning backward without a drive | speeds by the equation of motion integrated in Python within 0.05 rad/s: 895 rad/s after 6 s, a stop at 103 rad/s, and a slowing from -500 to -9 rad/s; the outlet temperature from 290 K at rest to 381.5 K |
| `TRANSFORMTest.Fluid.Machines.Compressor_MapPoints` | `Compressor` with air at five points of the map `AxialFiveStage`, inlets from 0.8 to 3 bar and 260 to 310 K | corrected mass flow rate and isentropic efficiency of the map within 0.1 % |
| `TRANSFORMTest.Fluid.Machines.Compressor_MeasuredStage` | `Compressor` with the measured lines of a fan stage at 80 and 100 % speed as map, run at 90 % speed with the five measured flows (NASA TM X-3342, table VI) | pressure ratio within 0.0032 of the measured 1.153 to 1.163; 1.146 for 1.129 near choke, where the line is steep; isentropic efficiency within 0.035 |
| `TRANSFORMTest.Fluid.Machines.Compressor_ManyStages` | the maps `AxialSixStage` (argon, NASA TM X-2194, figure 9) and `AxialThreeStage` (air, NASA TP-2597, figure 18) without their lines of 80 % speed, run at 80 % speed with the measured flows | six stages: pressure ratio within 0.048 of the measured 1.53 to 2.12, efficiency within 0.026; three stages: within 0.083 of 2.59 to 2.89 and within 0.021 |
| `TRANSFORMTest.Fluid.Machines.Compressor_OtherMachine` | each of these two machines from the map of the other, scaled to its nominal point, at 60, 80 and 100 % speed and a pressure half-way between the highest and the last measured one | mass flow rate within 5.2 %; the efficiencies are regression-locked only |
| `TRANSFORMTest.Fluid.Machines.Compressor_BesideTheMap` | `Compressor` at rest with an outlet pressure from 5 % below to 5 % above the inlet pressure; at nominal speed while the flow falls from the nominal one to 5 % of it; at a nominal point of 3 bar and an efficiency of 0.8; with a map whose nominal point lies left of the highest pressure of its line | flow at rest by the loss above within 0.001 kg/s of 0.9 kg/s, 0 at equal pressures; the nominal flow and efficiency within 1e-5. The values beyond the surge line have no outside reference |

`TRANSFORMTest.Fluid.Machines.Compressor_StartAndSurge` locks the results of a start from rest, a closing valve and coasting down with air, helium and carbon dioxide; it has no outside reference.

### Two machines with many stages

Each inner speed line predicted from the map of the other lines, in OpenModelica. Values against the measured ones:

| | six stages, argon | three stages, air |
| --- | --- | --- |
| speeds | 60, 70, 80, 90 % | 70, 80, 85, 90, 95 % |
| highest pressure rise | within 2.5 % | within 3.0 % |
| flow at the last measured pressure | within 0.5 % | within 2.8 % |
| largest efficiency | within 0.006 | within 0.015 |
| efficiency at each point with a measured one, read at the nearest point of the calculated line | within 0.021 | within 0.032 |

Where a line is flat or steep, one value at a fixed other one is further off: at 90 % speed the largest flow of the three stages is about 3 % too small, and at the measured flows there the pressure ratio is up to 0.95 and the efficiency up to 0.29 too low.

A machine of which only the nominal point is known, here the point of best efficiency at 100 % speed, from a map of the library. Flow half-way down each line:

| Speed | six stages from `AxialThreeStage` | three stages from `AxialSixStage` | both from `AxialFiveStage` |
| --- | --- | --- | --- |
| 100 % | -5 % | +2 % | -4 and 0 % |
| 90 % | +5 % | -9 % | -13 and -19 % |
| 80 % | +3 % | -5 % | -32 % and reversed |
| 70 % | -1 % | +1 % | reversed |
| 60 % | -1 % | 0 % | reversed |

With the map of the other machine, the surge flow is up to 17 % off and the largest efficiency up to 0.10. Nine tenths of the way up to the highest measured pressure, the flow is up to 20 % off at 80 to 100 % speed. At the highest measured pressure itself the scaled map can lie below the measured line; the calculated flow then falls to about 0 or reverses. This happens for the three stages at 90 and 95 % speed and for the six stages at 50 to 80 % speed, there at 50 to 70 % already nine tenths of the way up.

The points are read from the figures of the reports; flows read from the pressure and from the efficiency plot agree within about 0.5 %. The efficiency plot of the three stages has no points at the surge line of 60 and 70 % speed; the map holds the nearest efficiency there. Two neighbouring measured points at 80 % speed are averaged, twice.

Not covered by a test: reverse flow; the measured machines with carbon dioxide near its critical point.

![Measured and calculated pressure ratio and efficiency of the two machines, each line predicted from the others](many-stages.svg)

![Measured lines of the two machines and two maps scaled to their nominal points](other-machine.svg)

![Measured and calculated pressure ratio and efficiency of the fan stage at 90 % speed](stage55.svg)

![Outlet temperature and shaft power against the pressure ratio, model and formula](figure.svg)
