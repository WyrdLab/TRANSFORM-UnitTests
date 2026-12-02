# Pump energy balance at zero flow and zero speed

`TRANSFORM.Fluid.Machines.TurboPump`, `TurboPump_homologouscurves`, `Pump_Controlled` and
`Pump_Mechanical` (all built on `BaseClasses.PartialPump_Simple`) give the enthalpy the fluid gains in
the pump from the shaft power $W$. This page covers how they do that when the flow or the speed passes
through zero: a pump trip, a start against a closed valve, flow reversal.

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
Composition and trace substances are not stored.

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

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Machines.TurboPump_Trip` | both turbo pumps, `V = 0`, through a motor trip: flow reversal at about 15.6 s, zero speed at about 38.4 s, reverse rotation | flow and speed of the two pump models agree within 0.1 % of range; $\Delta h$ peaks at about 7.42 kJ/kg at zero flow |
| `TRANSFORMTest.Fluid.Machines.TurboPump_TripVolume` | the same trip with `V = 1 L` | `h_V` rises from 113.3 to 114.5 kJ/kg just after zero flow and falls as the reverse flow flushes the pump |
| `TRANSFORMTest.Fluid.Machines.Pump_DeadHead` | start against a closed valve for 10 s: water `V = 0`, water `V = 1 L`, helium `V = 1 L` (states $p$, $T$) | `W_lost` equals the shaft power (8.46 kW) while the flow is zero; the held water heats from 114.5 to 199.8 kJ/kg; the held helium heats and expands, so its mass falls from 4.02 to 3.19 g |
| `TRANSFORMTest.Fluid.Machines.Pump_Controlled_ZeroFlow` | `Pump_Controlled` with a power curve, flow imposed from the design flow through zero to reverse | $\Delta h$ peaks at $2W/\dot m_s \approx$ 36 kJ/kg at zero flow |
| `TRANSFORMTest.Fluid.Machines.Pump_Controlled_NoNominal` | `Pump_Controlled` with a power curve and no `m_flow_nominal` | the exact balance, no regularization |
| `TRANSFORMTest.Fluid.Machines.Pump_Controlled_Storage` | two `Pump_Controlled` in parallel with a constant efficiency 0.7 and `V = 1 L`, held water starting at 350 K (`FixedInitial`) above the 300 K inlet, flow imposed from twice the design flow through zero to reverse | `medium.T` starts at 350 K; $W$ stays at or above 0 in both flow directions (12.9 kW per pump in reverse flow, 0 at zero flow) |
| `TRANSFORMTest.Fluid.Machines.TurboPump_LockedRotor` | both turbo pumps held at zero speed, flow imposed from forward through zero to reverse | runs from the start at zero speed; the two pump models give the same pressure change and torque |

Not covered by a test: `V > 0` with steady initial balances, media with several substances, and
`Pump_Mechanical` at zero flow.

![Motor trip of both turbo pumps: flow and speed, the enthalpy rise without a volume, the held enthalpy with V = 1 L](figure.svg)
