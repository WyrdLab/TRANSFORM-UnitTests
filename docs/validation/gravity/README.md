# Gravity (SystemTF)

`TRANSFORM.Fluid.SystemTF` sets the gravity of a whole model. The components whose pressures depend on
a height or a level take it as the default of their own `g_n`.

## Settings

| Setting | Kind | Use |
| --- | --- | --- |
| `systemTF.g_n_start` | parameter, 9.80665 m/s2 by default | a constant gravity, and the start pressures of the tanks |
| `systemTF.g_n` | input, equal to `g_n_start` by default | gravity during the run, which may change in time |
| `g_n` of a component | input, equal to `systemTF.g_n` by default | another gravity for one component |

`BoilerDrum` and `Deaerator` also have their own `g_n_start`. If it differs from that of the system, they keep
that gravity for the whole run, unless their `g_n` is set too.

A `systemTF` inside a subsystem hides the one at the top level, so the subsystem no longer follows it.
Pumps keep the standard gravity of the earth, because their head curves are in meters at that gravity,
and so do the boiling, condensation and bubble-rise correlations.

## Equations

A column of height $h$, or a liquid level $h$, adds the static head

$$\Delta p = \rho\, g_n\, h$$

`PipeLoss` takes $\rho$ of the fluid that enters, `ElevationChange` that of the fluid at `port_a`, or with `use_arrivingFluid = true` also of the fluid that enters. In `Buoyancy_withFriction` and `Buoyancy_specifyFriction`, a passage between two vessels with the denser fluid on top,
the density difference drives the fluid and friction balances it:

$$\left(f \frac{L}{D} + K\right) \frac{\rho v^2}{2} = g_n\, h\, \Delta\rho$$

## Tests

In all tests but `Gravity_Rules`, gravity starts at 1.62 m/s2, that of the moon, and doubles during the run. Each value
is compared with the equation above, worked out by hand.

| Test | Components | Agreement required |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Gravity.Gravity_Pipes` | the six `GenericPipe` models, closed at the top | 1e-4 |
| `TRANSFORMTest.Fluid.Gravity.Gravity_Pipes_OwnValue` | the same pipes with their own `g_n`, under a `systemTF` with the gravity of the earth | 1e-4 |
| `TRANSFORMTest.Fluid.Gravity.Gravity_FittingsAndVolumes` | `ElevationChange`, `SimpleVolume`, `SimpleVolume_1Port`, `MixingVolume`, `Buoyancy_specifyFriction`, `Buoyancy_withFriction`, `PipeLoss` | 1e-4 |
| `TRANSFORMTest.Fluid.Gravity.Gravity_Tanks` | `ExpansionTank`, `ExpansionTank_1Port`, `DumpTank`, `Thermocline` and its start pressure, `Pressurizer` | 1e-6 |
| `TRANSFORMTest.Fluid.Gravity.Gravity_Tanks_OwnValue` | the same tanks with their own `g_n` and `g_n_start`, under a `systemTF` with the gravity of the earth | 1e-6 |
| `TRANSFORMTest.Fluid.Gravity.Gravity_Vessels` | `BoilerDrum`, `Deaerator`, `Condenser`, `MoistureSeparator` | 1e-6 |
| `TRANSFORMTest.Fluid.Gravity.Gravity_DymolaOnly` | `TransportDelayPipe` (1e-4), `Condenser2` (1e-6) | see left |
| `TRANSFORMTest.Fluid.Gravity.Gravity_Rules` | which gravity applies: set on the component, a nested `systemTF`, the deprecated name `g`, `g_n_start` set on a drum or deaerator (also when the gravity of the system changes), a pump | 1e-4, 1e-6 for the drum and deaerator, 1e-3 for the pump |

Not covered by a test: the start attributes of the port pressures of the expansion tanks, gravity below
zero, and a flow that gravity reverses.

![Left: static head of a pipe and of an expansion tank while gravity doubles, from the model and by hand. Right: the largest error of each group of components](figure.svg)
