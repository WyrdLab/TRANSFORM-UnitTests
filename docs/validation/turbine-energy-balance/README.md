# Turbine energy balance (PartialTurbine)

`TRANSFORM.Fluid.Machines.BaseClasses.PartialTurbine` is the base of `Turbine_SinglePhase_Stodola`,
`Turbine_SinglePhase` and `Turbine_SinglePhase_Mechanical`. It has the ports, the shaft and the energy
balance, with the isentropic efficiency `eta_is` and the mechanical efficiency `eta_mech` as inputs; the
class that extends it adds one more equation, in `Turbine_SinglePhase_Stodola` for the flow rate.

## Equations

With $h_{in}$ the enthalpy entering at `port_a` and $h_{is}$ the enthalpy after an isentropic
expansion to the outlet pressure (`Medium.isentropicEnthalpy`), the enthalpy drop is

$$\Delta h = \eta_{is}\,(h_{in} - h_{is}), \qquad h_{out} = h_{in} - \Delta h$$

The gas gives up $\dot m\,\Delta h$, and the shaft gets the share $\eta_{mech}$ of it:

$$Q_{mech} = -\omega\,\tau = \eta_{mech}\,\dot m\,\Delta h$$

`SteamTurbine` uses the same relation. It is meant for a turbine: if the shaft drove the fluid, the
shaft would still give only $\eta_{mech}$ times what the fluid takes. For an ideal gas with constant $c_p$ the outlet temperature is

$$T_{out} = T_{in}\left(1 - \eta_{is}\left(1 - (p_{out}/p_{in})^{R/c_p}\right)\right)$$

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Machines.Turbine_MechanicalEfficiency` | `Turbine_SinglePhase_Stodola` with $\eta_{is} = 0.8$; air with constant $c_p$ from 10 bar and 580 K; outlet pressure ramped from 5 to 2 bar while $\eta_{mech}$ ramps from 1 to 0.8; shaft at a fixed speed | the shaft power equals $\eta_{mech}$ times $\dot m\,c_p\,(T_{in} - T_{out})$ from the formula above, within rounding (389 kW from the gas, 311 kW at the shaft at the end) |
| `TRANSFORMTest.Fluid.Machines.StodolaTurbines_Nominal` | the flow of `Turbine_SinglePhase_Stodola` at its nominal point | within 1e-9 of the nominal flow |

Not covered by a test: reverse flow, a medium whose $c_p$ varies, `Turbine_SinglePhase` and
`Turbine_SinglePhase_Mechanical` (under construction).

![Left: the power the gas gives up, eta_mech times that, and the power at the shaft. Right: eta_mech](figure.svg)
