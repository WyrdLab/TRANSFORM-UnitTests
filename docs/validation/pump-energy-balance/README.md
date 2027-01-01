# Pump energy balance at zero flow and zero speed

`TRANSFORM.Fluid.Machines.TurboPump`, `TurboPump_homologouscurves`, `Pump_Controlled` and
`Pump_Mechanical` (all built on `BaseClasses.PartialPump_Simple`) give the enthalpy the fluid gains in
the pump from the shaft power $W$. `Pump` and `Pump_wShaft` (built on `BaseClasses.PartialPump`) hold
a fluid state of their own and are covered in their own section below. This page covers how both
families give that enthalpy when the flow or the speed passes through zero: a pump trip, a start against a closed valve, flow
reversal.

## Without a volume (`V = 0`, the default)

The pump holds no fluid, so all of the shaft power goes into the fluid that passes:

$$\Delta h = \frac{W}{f(\dot m)}, \qquad f(\dot m) = \begin{cases} |\dot m| & |\dot m| \ge \dot m_s \\ \bigl(\dot m^2/\dot m_s + \dot m_s\bigr)/2 & |\dot m| < \dot m_s \end{cases}, \qquad \dot m_{out} h_{out} = \dot m_{in} h_{in} + W - W_{lost}$$

with $\dot m_s$ = `m_flow_small` (default 1 % of `m_flow_nominal`). $f$ is exactly $|\dot m|$ outside
the band and a smooth (C1) bound $f \ge \dot m_s/2$ inside; it is evaluated without events. So $\Delta h$ stays finite at zero flow, at
most $2W/\dot m_s$. The shaft power not given to the fluid there is reported as

$$W_{lost} = W\,n_{Parallel} - |\dot m|\,n_{Parallel}\,\Delta h,$$

zero outside the band and all of $W$ at zero flow. The outlet temperature inside the band is not
physical. With `m_flow_small = 0`, or without `m_flow_nominal`, $f = |\dot m|$: the exact balance
($W_{lost} = 0$), and the pump cannot pass exactly zero flow.

## With a volume (`V > 0`)

The fluid held in the pump, `medium` (`Medium.BaseProperties` at the `port_b` pressure, with the
medium's own states, as in `Fluid.Volumes`), has mass and energy balances:

$$\frac{dm}{dt} = \dot m_a + \dot m_b, \qquad \frac{dU}{dt} = \dot m_a h_a + \dot m_b h_b + W\,n_{Parallel}, \qquad m = V\rho, \quad U = m\,u$$

The fluid leaves both ports at the held enthalpy `h_V`, and `dh` is the rise over the inlet. Nothing
is regularized and $W_{lost} = 0$: at zero flow the shaft power heats the held fluid. `energyDynamics`
and `massDynamics` choose dynamic, steady or fixed-start balances as in `Fluid.Volumes`; with
`FixedInitial` the held fluid starts at `T_b_start` (`use_T_start = true`) or `h_b_start`.
The held fluid also stores its composition and trace substances; they, and the optional heat,
trace-substance and extra fluid ports, are on the [pump options](../pump-options/README.md) page.

## Efficiency

`eta_is` $= \Delta h_{ideal}/\Delta h$ is an output, reported as 0 where $|\Delta h| \le$ `dh_small`
(default 1e-3 J/kg), so it stays finite at zero speed. In `TurboPump` and `TurboPump_homologouscurves`
the efficiencies `eta_actual` $= \dot V \Delta p/(\tau\omega)$ and `eta_curve` are outputs too,
reported as 0 at zero shaft power, so a locked rotor (zero speed) with flow through it runs.

`Pump_Controlled` and `Pump_Mechanical` with an efficiency characteristic
(`use_powerCharacteristic = false`) instead take the efficiency $\eta$ as given. Without a volume
$\Delta h\,\eta = \Delta h_{ideal}$. With and without a volume the shaft power is
$|\dot m|\,\Delta h_{ideal}/\eta \ge 0$ in both flow directions, except in a reverse flow below $2\,\dot m_s$, where it changes sign as in
[Pump](#pump-and-pump_wshaft-baseclassespartialpump); without a volume $W_{lost}$ is the difference. The enthalpy rise stays finite only
where $\eta > 0$; the quadratic efficiency curves give $\eta = 0$ at zero flow by default.

## Pump and Pump_wShaft (`BaseClasses.PartialPump`)

These pumps hold one fluid state, `medium`, with the mass, energy, composition and trace-substance
balances of `Fluid.Volumes`, and the fluid leaves both ports in that state. $W$ is the power of one
pump; the fluid takes $W n_{Parallel}$. The port flows are those of all $n_{Parallel}$ pumps; without
a volume $\dot m_a = -\dot m_b = n_{Parallel}\,\dot m$.

Without a volume (`V = 0`, the default) the balances are algebraic. Each carries a term that is zero
outside the band $|\dot m| < \dot m_s$; the energy balance reads

$$0 = \dot m_a h_a + \dot m_b h_b + W n_{Parallel} + n_{Parallel}\,\delta\dot m\,(h_{up} - h), \qquad \delta\dot m = f(\dot m) - |\dot m|$$

with $h_a$, $h_b$ the enthalpies carried by the port flows, $f$ the bound of the section above
(`TRANSFORM.Math.smoothMax_quadratic`) and $h_{up}$ the upstream enthalpy picked smoothly with
`Modelica.Fluid.Utilities.regStep` over the same band: the inflow outside it, the mean of the two
inflows at zero flow. Outside the band $\delta\dot m = 0$, and $h = h_{in} + W/|\dot m|$, the
balance without the term. At zero flow $h = h_{up} + 2W/\dot m_s$, finite (without a heat port). The mass fractions and
trace substances have the same term without $W$, so at zero flow they take the mean of the two
inflows. With a heat port, its heat flow enters the energy balance beside $W n_{Parallel}$. The power
(shaft and heat port) not given to the flowing fluid is reported as

$$W_{lost} = n_{Parallel}\,\delta\dot m\,(h - h_{up}),$$

zero outside the band and all of that power at zero flow. Inside the band the outlet state, and the
density, volume flow and pressure rise the pump computes from it, are not physical, and the
composition and trace substances are not conserved. With `m_flow_small = 0` nothing is regularized ($f = |\dot m|$, $\delta\dot m = 0$) and the
pump cannot pass exactly zero flow without `V > 0`.

With a volume (`V > 0`) $\delta\dot m = 0$: the balances are those of `Fluid.Volumes`, the held fluid
takes all of the shaft power, and $W_{lost} = 0$.

With an efficiency characteristic (`use_powerCharacteristic = false`) the power is
$W = s\,\dot m\,\Delta p/(\rho_b\,\eta)$. The sign $s$ is 1 for $\dot m \ge 0$ and -1 below $-2\,\dot m_s$, smooth in between
(`Modelica.Fluid.Utilities.regStep`), and changes at $-\dot m_s$. So $W$ is positive in both flow directions while the pump
raises the pressure, except in a reverse flow smaller than $\dot m_s$, where it is at least -0.35 % of the nominal power at the nominal pressure rise,
-0.7 % at rated speed with the default curves. There a small reverse flow speeds a shaft up, which stops the reverse flow, so a tripped pump can stay at
zero flow. It does without bearing friction, for back pressure rises below about 0.6 % of the nominal pressure rise and where the shaft is not light for the length of the
line; otherwise the flow reverses, as in a real pump without a check valve, which runs backward. With $W = |\dot m|\,\Delta p/(\rho_b\,\eta)$
rounding errors alone would end in full reverse flow. `Pump_Controlled` and `Pump_Mechanical` use the same power. Without a volume their
enthalpy rise is $\Delta h = s\,\Delta p/(\rho\,\eta)$ in forward and $-s\,\Delta p/(\rho\,\eta)$ in reverse flow, so that $|\dot m|\,\Delta h = W$ at any flow and $W_{lost} = 0$. With a power characteristic the efficiency
$\eta = W_{ideal}/W$, $W_{ideal} = \dot m\,\Delta p/\rho_b$, is an output, reported as 0 where $|W| \le$ `W_small` (default
$10^{-6}$ `W_nominal`), so a power characteristic that gives 0 W (the default `PowerChar`, `Power.Constant`, gives 0 W at
every flow, or a `Power.PerformanceCurve` with 0 W at zero flow) does not divide by zero. Near a point where $W$ passes zero, $\eta$ is large.

The volume flow, the head and the hydraulic power take the density of the fluid that leaves, at the outlet pressure and the enthalpy of
the held fluid: $\dot V = \dot m/\rho(p_b, h)$, $\Delta p = \rho(p_b, h)\, g H$. So a pump that draws a saturated liquid works with the density of the liquid.
With an efficiency of 1 the enthalpy rises by $\Delta p/\rho$, for one pump as for a group.

With `controlType = "pressure"` a `Pump` holds the pressure at the port whose state it exposes, `port_a` with `exposeState_a = true`;
`Pump_Controlled` has the two choices `"pressure_a"` and `"pressure_b"`. The default set point is the start pressure of that port.

## Shaft at rest (`Pump_wShaft`, `Pump_Mechanical`)

The shaft torque is $\tau = W/\omega$. Below $\omega_s$, 5 % of the nominal speed, it is $\tau = W\,\omega/\omega_s^2$, which is 0 at rest
and continuous at $\omega_s$, so a shaft can start from rest, also while fluid flows through the pump. Below 1e-3 rpm the characteristics are read
at 1e-3 rpm. Here $W$ is the power that the characteristics give. In all four pumps, also those without a shaft, the shaft power
and the power that the fluid takes are $W\,(\omega/\omega_s)^2$ below $\omega_s$. So a pump at rest has no shaft power, and fluid driven through it keeps its
enthalpy: the head loss heats it. In reverse flow $W > 0$, so a pump starts only if the motor torque is above about $W/\omega_s$. With a constant torque
$\tau_m$, an inertia $J$ and a line with inertia $L/A$ and a linear loss $R$ between the two ports of the pump, above $\omega_s$,

$$J\,\dot\omega = \tau_m - \frac{s\,\dot m\,\Delta p(\omega, \dot m)}{\rho\,\eta\,\omega}, \qquad \frac{L}{A}\,\ddot m = \Delta p(\omega, \dot m) - R\,\dot m, \qquad \omega(0) = \dot m(0) = 0$$

with $\ddot m$ the time derivative of the flow.

## Range of the simple pumps

`Pump`, `Pump_wShaft`, `Pump_Controlled` and `Pump_Mechanical` are for normal running. They warn, once and without an event, where

- the speed is below 5 % of `N_nominal`: at rest, near zero speed, reverse rotation;
- the flow is below `-m_flow_small`: reverse flow;
- a shaft-driven pump takes its power from an efficiency and the flow is not above `m_flow_small`: the efficiency then gives no torque.

The warning names `Pump_FourQuadrant`, whose tests cover zero flow, reverse flow, zero speed and reverse rotation
([four-quadrant pump](../pump-four-quadrant/README.md)). A warning changes no result, so no test checks it.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Machines.TurboPump_Trip` | both turbo pumps, `V = 0`, through a motor trip: flow reversal at about 15.6 s, zero speed at about 38.4 s, reverse rotation | flow and speed of the two pump models agree within 0.1 % of range; $\Delta h$ peaks at about 7.42 kJ/kg at zero flow |
| `TRANSFORMTest.Fluid.Machines.TurboPump_TripVolume` | the same trip with `V = 1 L` | `h_V` rises from 113.3 to 114.5 kJ/kg just after zero flow and falls as the reverse flow flushes the pump |
| `TRANSFORMTest.Fluid.Machines.Pump_DeadHead` | start against a closed valve for 10 s: water `V = 0`, water `V = 1 L`, helium `V = 1 L` (states $p$, $T$) | `W_lost` equals the shaft power (8.46 kW) while the flow is zero; the held water heats from 114.4 to 199.7 kJ/kg; the held helium heats and expands, so its mass falls from 4.03 to 3.19 g |
| `TRANSFORMTest.Fluid.Machines.Pump_Controlled_ZeroFlow` | `Pump_Controlled` with a power curve, flow imposed from the design flow through zero to reverse | $\Delta h$ peaks at $2W/\dot m_s \approx$ 36 kJ/kg at zero flow |
| `TRANSFORMTest.Fluid.Machines.Pump_Controlled_NoNominal` | `Pump_Controlled` with a power curve and no `m_flow_nominal` | the exact balance, no regularization |
| `TRANSFORMTest.Fluid.Machines.Pump_Controlled_Storage` | two `Pump_Controlled` in parallel with a constant efficiency 0.7 and `V = 1 L`, held water starting at 350 K (`FixedInitial`) above the 300 K inlet, flow imposed from twice the design flow through zero to reverse | `medium.T` starts at 350 K; $W$ is positive in both flow directions (12.9 kW per pump in reverse flow, 0 at zero flow) |
| `TRANSFORMTest.Fluid.Machines.Pump_StorageStart` | `Pump_Controlled`, `TurboPump` and `Pump_FourQuadrant` with `V = 10 L` and start values that are guesses, in water and in helium | the held fluid starts at `T_b_start`, or at `h_b_start` with `use_T_start = false` |
| `TRANSFORMTest.Fluid.Machines.Pump_ZeroFlow` | three groups of two `Pump` in parallel ($n_{Parallel} = 2$) in water with a trace substance, flow imposed from the design flow to exactly zero for 10 s, then reverse: a power curve with `V = 0`, the same with `V = 1 L`, a power curve with 0 W at zero flow and `V = 0` | at zero flow, `V = 0`: the outlet enthalpy is $h_{up} + 2W/\dot m_s$, `W_lost` equals the shaft power of both pumps and the trace substance is the mean of the inflows (1 and 0), 0.5; `V = 1 L`: the held water takes the shaft power and heats; power curve with 0 W at zero flow: $\eta = 0$ |
| `TRANSFORMTest.Fluid.Machines.Pump_wShaft_Trip` | `Pump_wShaft`, `V = 0`, constant efficiency, behind a suction line with fluid inertia, through a motor trip | the shaft coasts down to the speed at which the shutoff head equals the back pressure, and the flow decays to zero, where the shaft keeps turning; `W_lost` is 0 outside the band |
| `TRANSFORMTest.Fluid.Machines.Pump_TripAtRest` | `Pump_wShaft` and `Pump_Mechanical`, `V = 0`, constant efficiency, through a motor trip against 1.5 bar; the back pressure rises by 1000 Pa at 100 s | speed and flow equal to the balances of the shaft and the line above integrated outside the library; the flow stays at zero and the speed rises from 78.54 to 78.80 rad/s |
| `TRANSFORMTest.Fluid.Machines.Pump_PowerAtRest` | the nominal flow of 300 K water driven backwards with 50 bar of loss through `Pump` and `Pump_Controlled` at rest, through `Pump_wShaft` and `Pump_Mechanical` turned from rest to 10 % of the nominal speed, and through `Pump_wShaft` turned backwards as fast | outlet temperature equal to that of water throttled at constant enthalpy (IAPWS-95, CoolProp), 301.10 K; no shaft power at rest; the shaft power, the power the water takes and torque times speed equal to each other and to the equation above |
| `TRANSFORMTest.Fluid.Machines.Pump_SmallReverseFlow` | two parallel `Pump_Controlled` and two parallel `Pump_Mechanical`, `V = 0`, efficiency 0.7, at nominal speed, the flow from 6 % of nominal through zero to as much reverse flow | the power that the water takes, from the flows and enthalpies at the ports, and the shaft power, both equal to the equation above within 0.5 W: 3.4 kW at both ends, 0 at $-\dot m_s$ |
| `TRANSFORMTest.Fluid.Machines.Pump_StartFromRest` | `Pump_wShaft` with the quadratic head curve and `Pump_Mechanical` with its default flow curve, efficiency 0.75, started from rest by 70 N m | speed, flow and torque equal to the two balances above integrated outside the library, from rest to the operating point |
| `TRANSFORMTest.Fluid.Machines.Pump_StartInFlow` | `Pump_wShaft` and `Pump_Mechanical` with the quadratic head curves, efficiency 0.75, started from rest by 70 N m while 1 bar drives water through them, forward and in reverse, against a linear loss | speed and flow equal to the balance of the shaft integrated outside the library, from rest to the operating point |
| `TRANSFORMTest.Fluid.Machines.Pump_SpeedToZero` | `Pump` with a power curve, `V = 0`, speed ramped to zero, flow through zero to reverse | the run passes zero flow; the outlet temperature stays finite; $W$ from the power curve passes zero in reverse flow and is 0 at zero speed |
| `TRANSFORMTest.Fluid.Machines.Pump_NoVolume_Joined` | `Pump` with `V = 0` into a volume and `Pump_wShaft` with `V = 0` into a pipe, plain water, while the speed falls from 1500 to 1200 rpm | the enthalpy rise times the flow is the shaft power within 1e-6 |
| `TRANSFORMTest.Fluid.Machines.Pump_HeldFluid` | two `Pump` that hold 0.1 m³ of moist air with a trace substance, while flow, temperature, moisture and concentration entering rise | mass, energy, moisture and trace substance held are those of the start plus what flowed in, within 1e-5; the air begins at its start values |
| `TRANSFORMTest.Fluid.Machines.Pump_OutletDensity` | `Pump` at 10 kg/s from 0.5 to 3 bar, the inlet a saturated liquid and a liquid at 60 °C, efficiency 1 | volume flow $\dot m/\rho(p_b, h)$ and enthalpy rise $\Delta p/\rho$ within 1e-9 |
| `TRANSFORMTest.Fluid.Machines.Pump_ParallelPower` | one `Pump` and a group of two ($n_{Parallel} = 2$) from 1 to 11 bar, 10 kg/s in each pump, efficiency 1 | enthalpy rise $\Delta p/\rho$ in both, within 1e-9 |
| `TRANSFORMTest.Fluid.Machines.Pump_PressureControl` | two `Pump` with `controlType = "pressure"`, the inlet or the outlet state exposed, and `Pump_Controlled` with `"pressure_a"`, set points not given | each holds its port at the start pressure of that port, 1 or 3 bar, within 1e-9 |
| `TRANSFORMTest.Fluid.Machines.TurboPump_LockedRotor` | both turbo pumps held at zero speed, flow imposed from forward through zero to reverse | runs from the start at zero speed; the two pump models give the same pressure change and torque |

Not covered by a test: `V > 0` with steady initial balances, media with several substances, and `Pump_wShaft` turning backwards at more than 10 % of the nominal speed.

![Motor trip of both turbo pumps: flow and speed, the enthalpy rise without a volume, the held enthalpy with V = 1 L](figure.svg)
