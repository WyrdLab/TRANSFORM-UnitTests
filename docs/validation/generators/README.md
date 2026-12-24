# Generators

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

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Electrical.Generator_GridDriven` | both machines with a shaft that first gives and then takes power; 3 pole pairs at 50 Hz; a machine with inertia at a rising frequency; one that turns backwards; one with the efficiency 0 | powers and speed agree with the equations above, by hand, within 1e-6 |

Not covered by a test: a shaft and a grid that both change their speed because of the inertia.
