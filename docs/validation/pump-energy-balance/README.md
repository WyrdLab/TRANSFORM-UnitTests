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
$\Delta h\,\eta = \Delta h_{ideal}$ and the energy balance gives $W$; with a volume
$W\,\eta = |\dot m|\,\Delta h_{ideal}$. Either way the shaft power is
$|\dot m|\,\Delta h_{ideal}/\eta \ge 0$ in both flow directions. The enthalpy rise stays finite only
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
$W = W_{ideal}/\eta$, $W_{ideal} = \dot m\,\Delta p/\rho_b$. With a power characteristic the efficiency
$\eta = W_{ideal}/W$ is an output, reported as 0 where $|W| \le$ `W_small` (default
$10^{-6}$ `W_nominal`), so a power characteristic that gives 0 W (the default `PowerChar`, `Power.Constant`, gives 0 W at
every flow; `Power.PerformanceCurve`'s default curve gives 0 W at zero flow) does not divide by zero. Near a point where $W$ passes zero, $\eta$ is large.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Machines.TurboPump_Trip` | both turbo pumps, `V = 0`, through a motor trip: flow reversal at about 15.6 s, zero speed at about 38.4 s, reverse rotation | flow and speed of the two pump models agree within 0.1 % of range; $\Delta h$ peaks at about 7.42 kJ/kg at zero flow |
| `TRANSFORMTest.Fluid.Machines.TurboPump_TripVolume` | the same trip with `V = 1 L` | `h_V` rises from 113.3 to 114.5 kJ/kg just after zero flow and falls as the reverse flow flushes the pump |
| `TRANSFORMTest.Fluid.Machines.Pump_DeadHead` | start against a closed valve for 10 s: water `V = 0`, water `V = 1 L`, helium `V = 1 L` (states $p$, $T$) | `W_lost` equals the shaft power (8.46 kW) while the flow is zero; the held water heats from 114.5 to 199.8 kJ/kg; the held helium heats and expands, so its mass falls from 4.02 to 3.19 g |
| `TRANSFORMTest.Fluid.Machines.Pump_Controlled_ZeroFlow` | `Pump_Controlled` with a power curve, flow imposed from the design flow through zero to reverse | $\Delta h$ peaks at $2W/\dot m_s \approx$ 36 kJ/kg at zero flow |
| `TRANSFORMTest.Fluid.Machines.Pump_Controlled_NoNominal` | `Pump_Controlled` with a power curve and no `m_flow_nominal` | the exact balance, no regularization |
| `TRANSFORMTest.Fluid.Machines.Pump_Controlled_Storage` | two `Pump_Controlled` in parallel with a constant efficiency 0.7 and `V = 1 L`, held water starting at 350 K (`FixedInitial`) above the 300 K inlet, flow imposed from twice the design flow through zero to reverse | `medium.T` starts at 350 K; $W$ stays at or above 0 in both flow directions (12.9 kW per pump in reverse flow, 0 at zero flow) |
| `TRANSFORMTest.Fluid.Machines.Pump_ZeroFlow` | three groups of two `Pump` in parallel ($n_{Parallel} = 2$) in water with a trace substance, flow imposed from the design flow to exactly zero for 10 s, then reverse: a power curve with `V = 0`, the same with `V = 1 L`, the default power curve (0 W at zero flow) with `V = 0` | at zero flow, `V = 0`: the outlet enthalpy is $h_{up} + 2W/\dot m_s$, `W_lost` equals the shaft power of both pumps and the trace substance is the mean of the inflows (1 and 0), 0.5; `V = 1 L`: the held water takes the shaft power and heats; default power curve: $\eta = 0$ |
| `TRANSFORMTest.Fluid.Machines.Pump_wShaft_Trip` | `Pump_wShaft`, `V = 0`, constant efficiency, behind a suction line with fluid inertia, through a motor trip | the shaft coasts down to the speed at which the shutoff head equals the back pressure, and the flow decays to zero, where the shaft keeps turning; `W_lost` is 0 outside the band |
| `TRANSFORMTest.Fluid.Machines.Pump_SpeedToZero` | `Pump` with a power curve, `V = 0`, speed ramped to zero, flow through zero to reverse | the run passes zero flow; the outlet temperature stays finite; $W$ from the power curve passes zero in reverse flow and is 0 at zero speed |
| `TRANSFORMTest.Fluid.Machines.TurboPump_LockedRotor` | both turbo pumps held at zero speed, flow imposed from forward through zero to reverse | runs from the start at zero speed; the two pump models give the same pressure change and torque |

Not covered by a test: `V > 0` with steady initial balances, media with several substances,
`Pump_Mechanical` at zero flow, and `Pump_wShaft` below zero speed.

![Motor trip of both turbo pumps: flow and speed, the enthalpy rise without a volume, the held enthalpy with V = 1 L](figure.svg)
