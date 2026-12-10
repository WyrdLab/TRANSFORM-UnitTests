# Pump options: heat port, trace-substance port, extra fluid ports and stored composition

`TRANSFORM.Fluid.Machines.TurboPump`, `TurboPump_homologouscurves`, `Pump_Controlled`,
`Pump_Mechanical` and `Pump_FourQuadrant` (all built on `BaseClasses.PartialPump_Simple`) have three
optional ports, each off by default and switched on by a Boolean parameter:

| Parameter | Port | Connector |
| --- | --- | --- |
| `use_HeatPort` | `heatPort` (bottom centre) | `HeatAndMassTransfer.Interfaces.HeatPort_State` |
| `use_TraceMassPort` | `traceMassPort` (bottom right), molar masses `MMs` | `HeatAndMassTransfer.Interfaces.MolePort_State` |
| `use_FluidPorts` | `fluidPorts[nFluidPorts]` (bottom left) | `Fluid.Interfaces.FluidPort_State` |

The names and connectors are those of `Fluid.Machines.Pump`; the extra fluid ports are those of the
pipes' side ports. A port's heat or substance flow is that of all $n_{Parallel}$ pumps, as at
`port_a` and `port_b`. The shaft power, `W_lost` and the balances without the options are described
on the [pump energy balance](../pump-energy-balance/README.md) page.

## With a volume (`V > 0`)

The fluid held in the pump has mass, energy, composition and trace-substance balances. With
$\dot m_a$, $\dot m_b$ the flows in at the two ports, $\dot m_q$ those in through the extra fluid ports,
$Q$ the heat in through `heatPort` and $\dot m_C$ the trace substances in through `traceMassPort`:

$$\frac{dm}{dt} = \dot m_a + \dot m_b + \sum_q \dot m_q, \qquad
\frac{dU}{dt} = \dot m_a h_a + \dot m_b h_b + \sum_q \dot m_q h_q + W\,n_{Parallel} + Q$$

$$\frac{d(m X_i)}{dt} = \dot m_a X_{i,a} + \dot m_b X_{i,b} + \sum_q \dot m_q X_{i,q}, \qquad
\frac{d(m C)}{dt} = \dot m_a C_a + \dot m_b C_b + \sum_q \dot m_q C_q + \dot m_C$$

Each $h$, $X_i$ and $C$ at a port is the inflow's where fluid enters and the held fluid's where it
leaves: all ports, the extra ones included, are at the held fluid's state (pressure, enthalpy,
composition, trace substances). The held fluid is at the `port_b` pressure. `heatPort.T` is the held
fluid's temperature, `traceMassPort.C` its trace substances in moles per volume,
$C\rho/MM$, and `traceMassPort.n_flow` is $\dot m_C/MM$. `energyDynamics` and `massDynamics` choose
dynamic, steady or fixed-start balances as in `Fluid.Volumes`; the composition and trace substances
follow `massDynamics` and with `FixedInitial` start at `X_start` and `C_start`. For a medium with one
substance and no trace substances the composition and trace balances are empty.

The pump's own enthalpy rise `dh`, from which the extending classes compute `eta_is`, leaves out the
heat and what enters through the extra fluid ports, per unit of flow through the pump and with the
bound $f(\dot m)$ of the next section:

$$\Delta h = h - h_{in} - \frac{Q + \sum_q \dot m_q\,(h_q - h)}{n_{Parallel}\,f(\dot m)}$$

A port's outflow leaves at $h$ and adds nothing. In steady flow $\Delta h = W/|\dot m|$; in a
transient it also carries the change of the held energy, as without the options.

## Without a volume (`V = 0`, the default)

The heat and trace substances go into the fluid leaving, in the flow direction, with the bound
$f(\dot m)$ the pump uses for the shaft power (exactly $|\dot m|$ above $\dot m_s$ = `m_flow_small`,
a C1 bound $\ge \dot m_s/2$ below it):

$$\Delta h_Q = \frac{Q}{n_{Parallel}\,f(\dot m)}, \qquad \Delta C = \frac{\dot m_C}{n_{Parallel}\,f(\dot m)},
\qquad h_{out} = h_{in} + \Delta h + \Delta h_Q, \qquad C_{out} = C_{in} + \Delta C$$

What the flow does not carry is reported beside `W_lost`:

$$Q_{lost} = Q - |\dot m|\,n_{Parallel}\,\Delta h_Q, \qquad mC_{lost} = \dot m_C - |\dot m|\,n_{Parallel}\,\Delta C$$

zero outside the band and all of $Q$ (or $\dot m_C$) at zero flow; with `V > 0` both are 0. The
composition passes through. `heatPort.T` is the temperature of the fluid leaving and
`traceMassPort.C` its trace substances in moles per volume, picked between the two ports with
`Modelica.Fluid.Utilities.regStep` over the same band. Inside the band the outlet temperature and
trace substances are not physical. With `m_flow_small = 0` nothing is regularized and the pump with
a heat or trace-substance port cannot pass exactly zero flow. The extra fluid ports need a held
fluid: with `use_FluidPorts = true` and `V = 0` the translation stops with a message.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Machines.Pump_Options_HeatPort` | `Pump_Controlled` (two in parallel) and `Pump_FourQuadrant`, each with `V = 2 L` and `V = 0`, 20 kW into the heat port, flow from the design flow to zero for 20 s and back | with `V > 0` the held energy equals the time integral of heat, shaft power and enthalpy flows in (error below 100 J); with `V = 0` heat, shaft power and enthalpy flows in equal `W_lost` + `Q_lost` (error below 1 W); `Q_lost` is 20 kW at zero flow and 0 above `m_flow_small` (figure); in steady flow `eta_is` with `V > 0` equals that with `V = 0` (within 1e-3); `heatPort.T` with `V = 0` is the leaving water's, with the outlet 30 K warmer than the inlet |
| `TRANSFORMTest.Fluid.Machines.Pump_Options_TracePort` | two groups of two `TurboPump` (`nParallel = 2`), `V = 2 L` and `V = 0`, a trace substance into the port, the same flow history | the trace substance balances close (error below 1e-3 with `V > 0`, below 1e-6 /s with `V = 0`); `mC_lost` is all of the injection at zero flow; with `V = 0` the rise of C equals the injection over the whole flow (within 1e-8) |
| `TRANSFORMTest.Fluid.Machines.Pump_Options_FluidPorts` | `Pump_FourQuadrant`, `V = 2 L`, a leak from one extra fluid port through a resistance and 0.5 kg/s of water 50 K warmer injected into a second, speed falling by 30 % | mass and energy balances close over the four ports (errors below 1e-5 kg and 10 J); leak and main flow fall with the held pressure; in steady flow `eta_is` equals `dh_ideal*m_flow/W` (within 1e-3) |
| `TRANSFORMTest.Fluid.Machines.Pump_Options_Composition` | `Pump_Controlled` with `V = 0.1 m³` in nitrogen and oxygen, inlet composition ramped, against a pump without a volume followed by a `SimpleVolume` of the same size | the held composition follows the volume's within 1e-4 (figure); the nitrogen balance closes (error below 1e-5 kg) |
| `TRANSFORMTest.Fluid.Machines.Pump_Options_AllOn` | the five pumps, each with `V = 2 L` and every option on | each translates and runs in Dymola and OpenModelica |

Every test is regression-locked only: the balances are checked against the model's own flows, and
the composition against another class of the library, not against an outside reference.

Not covered by a test: flow reversal with the options on, $n_{Parallel} > 1$ with the extra fluid
ports.

![Heat port: Q_lost without a volume and the heat port temperature with and without one; the held composition against a SimpleVolume's](figure.svg)
