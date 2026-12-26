# Generators, power boundaries and a battery

`TRANSFORM.Electrical.PowerConverters.Generator` is a synchronous machine between a shaft and an
electrical port; `Generator_Basic` holds the shaft at a fixed speed and has no electrical port.

## Equations

With the power of the shaft $P_m = \tau\,\omega$, positive into the machine, the inertia $J$ and the efficiency $\eta$, the power
left for the conversion is $P = P_m - J\,\omega\,d\omega/dt$ (`Generator_Basic` has no inertia), and the electrical power delivered is

$$P_e = \eta\,P \quad \text{for } P \ge 0, \qquad P_e = \frac{P}{\eta} \quad \text{for } P < 0$$

so that the power taken is always larger than the power given, by the factor $1/\eta$. `Generator_Basic` with $\eta = 0$ has no
electrical power in either direction. The electrical frequency is
$f = n_p\,\omega/(2\pi)$, where the parameter `nPoles` is the number $n_p$ of pole pairs: the synchronous speed is
$60 f/n_p$ rpm.

`Electrical.Sources.PowerSource` delivers a given power, `FrequencySource` sets the frequency and takes any power. `parallelElecPower` stands between a system and
one of $n$ equal units: $P_{single} = n\,P_{unit}$, at one frequency.

`Electrical.Grid` with a droop $\delta$ lets its frequency follow the power $P_e$ that it takes, relative to its nominal power $P_n$: $f = f_n + \delta f_n P_e/P_n$. With $\delta = 0$, the default, it is a stiff grid that holds
$f_n$ and takes any power. A machine on it cannot change its speed then, whatever its inertia is. With droop, a machine of the inertia $J$ goes over to a new shaft power along

$$J\,\omega\,\frac{d\omega}{dt} = P_m - P, \qquad P = \frac{P_e}{\eta} \quad \text{for } P_e \ge 0, \qquad P = \eta\,P_e \quad \text{for } P_e < 0$$

`momentumDynamics` of `Generator` decides about the inertia and the start: with `SteadyState` the speed changes without power for the inertia, with `SteadyStateInitial` the speed does not change at the start, and
with the other two it starts at the speed of `f_start`, unless the grid fixes the speed.

`Electrical.Batteries.SimpleBattery` stores energy without loss, $dE/dt = P$ for $E_{min} \le E \le E_{max}$. The power $P$ is the wanted one up to the maximum for charging or discharging, 0 where the wanted one is not above the
minimum, and 0 when the battery is full or empty. `PowerSensor` gives the power from its first to its second port, `FrequencySensor` the frequency at its port.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Electrical.Generator_GridDriven` | both machines with a shaft that first gives and then takes power; 3 pole pairs at 50 Hz; a machine with inertia at a rising frequency; one that turns backwards; one with the efficiency 0; the default speed of `Generator_Basic` | powers and speed agree with the equations above, by hand, within 1e-6 |
| `TRANSFORMTest.Electrical.PowerSource_ParallelUnits` | four units that first give and then take power, and a load, on a boundary whose frequency rises | power balance by hand within 1e-6 |
| `TRANSFORMTest.Electrical.Battery_Sensors` | a battery that is charged until it is full and discharged until it is empty, with a wanted power above, between and below its limits; both sensors | energy balance by hand within 1e-5 |
| `TRANSFORMTest.Electrical.Generator_Inertia` | a machine with inertia on a stiff grid, on a grid with droop and with a steady momentum balance, one that feeds a fixed load while its speed changes, and one whose inertia is a rotor on its shaft | powers and speeds by hand and from the equations above, integrated outside Modelica: within 1e-5, the power on a grid with droop within 1e-3 |

Not covered by a test: two machines with inertia on one grid.
