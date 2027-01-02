# Turbine energy balance and flow (PartialTurbine, SteamTurbine)

`TRANSFORM.Fluid.Machines.BaseClasses.PartialTurbine` is the base of `Turbine_SinglePhase_Stodola`
and of the obsolete `Turbine_SinglePhase` and `Turbine_SinglePhase_Mechanical`. It has the ports, the shaft and the energy
balance, with the isentropic efficiency `eta_is` and the mechanical efficiency `eta_mech` as inputs; the
class that extends it adds one more equation, in `Turbine_SinglePhase_Stodola` for the flow rate.

## Equations

With $h_{in}$ the enthalpy entering at `port_a` and $h_{is}$ the enthalpy after an isentropic
expansion to the outlet pressure (`Medium.isentropicEnthalpy`), the enthalpy drop is

$$\Delta h = \eta_{is}\,(h_{in} - h_{is}), \qquad h_{out} = h_{in} - \Delta h$$

The gas gives up $\dot m\,\Delta h$, and the shaft gets the share $\eta_{mech}$ of it:

$$Q_{mech} = -\omega\,\tau = \eta_{mech}\,\dot m\,\Delta h$$

`SteamTurbine` uses the same relation. Below the shaft speed $\omega_s$ (`omega_small`, 1 rad/s by default) the power falls to 0 with the speed, so
that the torque stays finite and a rotor starts from rest. With $u = \omega/\omega_s$ and $P$ the power by the efficiency $\eta_{is}$,

$$-\tau = \frac{P}{\omega_s}\,(2 - u), \qquad Q_{mech} = P\,u\,(2 - u), \qquad \Delta h = \eta_{is}\,(h_{in} - h_{is})\,u\,(2 - u) \qquad (0 \le u < 1)$$

which meets $P/\omega$ at $\omega_s$ with the same value and slope. With $\omega_s$ the rated speed these are the straight torque line and the efficiency parabola of an ideal
impulse stage. A shaft that turns backward is braked: $2 - u$ becomes $2 - u - u^2(4 + 2u)$ for $-1 < u < 0$, which meets $P/|\omega|$ at $-\omega_s$ with the same slope. The power of the
shaft then heats the fluid ($\Delta h < 0$).
In a rotor with inertia $J$ and constant $P$, started from rest, $u = 2(1 - e^{-Pt/(J\omega_s^2)})$ up to $u = 1$ and
$\omega^2 = \omega_s^2 + 2P(t - t_1)/J$ after that, at $t_1 = \ln 2\, J\omega_s^2/P$.

The power of `SteamTurbine` is shared by `nUnits` units, by the shares `Q_fracs`, each with a first-order delay `taus` unless `energyDynamics` is `SteadyState`.

The relation is meant for a turbine: if the shaft drove the fluid, the
shaft would still give only $\eta_{mech}$ times what the fluid takes. For an ideal gas with constant $c_p$ the outlet temperature is

$$T_{out} = T_{in}\left(1 - \eta_{is}\left(1 - (p_{out}/p_{in})^{R/c_p}\right)\right)$$

Flow of `Turbine_SinglePhase_Stodola` and `SteamTurbine`, with the admission $a$ (`partialArc`):

$$\dot m = K_t\, a \sqrt{p_{in}\, \rho_{in}} \sqrt{1 - (p_{out}/p_{in})^2}$$

$K_t$ follows from the nominal point, so that `m_flow_nominal` flows at the nominal pressures, the
admission `partialArc_nominal` and the nominal inlet density. That density is the one at `T_a_start`, or
at `h_a_start` with `use_T_start = false`, unless `T_nominal` or `d_nominal` is set. The nominal outlet pressure must be below the nominal inlet pressure. With
`use_Stodola = false` the flow is

$$\dot m = \dot m_{nom} \frac{a}{a_{nom}} \frac{p_{in}}{p_{in,nom}}$$

With `use_etaCurve = true` the isentropic efficiency of `Turbine_SinglePhase_Stodola` is `eta_is` times a curve $c$ over the speed and the ideal enthalpy drop $\Delta h_{ideal} = h_{in} - h_{is}$:

$$\eta_{is} = \eta_{nom}\,c(\nu), \qquad \nu = \frac{N}{N_{nom}}\sqrt{\frac{\Delta h_{ideal,nom}}{\Delta h_{ideal}}}, \qquad c = 2\nu - \nu^2 \text{ by default}$$

The isentropic efficiency of `SteamTurbine` comes from one of three models in `BaseClasses.WetSteamEfficiency`: `eta_Constant`,
`eta_Variable` (`eta_nominal` times an input) or Baumann's rule with the factor $\alpha$ and the steam quality $x$ at both ends,
held between 0 and 1:

$$\eta_{is} = \eta_{nom} \left(1 - \alpha \left(1 - \frac{x_{in} + x_{out}}{2}\right)\right)$$

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Machines.Turbine_MechanicalEfficiency` | `Turbine_SinglePhase_Stodola` with $\eta_{is} = 0.8$; air with constant $c_p$ from 10 bar and 580 K; outlet pressure ramped from 5 to 2 bar while $\eta_{mech}$ ramps from 1 to 0.8; shaft at a fixed speed | the shaft power equals $\eta_{mech}$ times $\dot m\,c_p\,(T_{in} - T_{out})$ from the formula above, within rounding (389 kW from the gas, 311 kW at the shaft at the end) |
| `TRANSFORMTest.Fluid.Machines.Turbines_StartFromRest` | rotors started from rest without a load: a helium turbine with `omega_small` the rated speed and with the default, a steam turbine with two units and a delay of 3 s; a helium turbine that turns backward at 350 rad/s at the start | speed by the closed form above, with the delay solved in the same way, within 0.05 rad/s of 450 to 880 rad/s, the backward one by integration of the same torque in Python; the outlet enthalpy of the steam within 1.5 kJ/kg of a drop of 442 kJ/kg; the helium leaves at the inlet temperature at rest and at 665.25 K from the rated speed on |
| `TRANSFORMTest.Fluid.Machines.StodolaTurbines_LowDensity` | helium of 0.0022 kg/m³ by Stodola's law; both classes with `use_Stodola = false`; inlet pressure raised to 1.5 times the nominal one | the flow by the law, 1.7 to 2.6815 kg/s, and the nominal flow times the pressure ratio, within 1e-4 |
| `TRANSFORMTest.Fluid.Machines.StodolaTurbines_Nominal` | the flow of `Turbine_SinglePhase_Stodola` at its nominal point | within 1e-9 of the nominal flow |
| `TRANSFORMTest.Fluid.Machines.StodolaTurbines_PartialArc` | both classes with `partialArc_nominal` = 0.5 at their nominal pressures, with and without Stodola's law, the admission raised from 0.5 to 0.8; one with a given `Kt_constant` | 70 and 112 kg/s of steam, 20 and 32 kg/s of air, the nominal flow times $a/a_{nom}$, within 1e-5; with `Kt_constant` the flow of the law by hand within 5e-4 |
| `TRANSFORMTest.Fluid.Machines.StodolaTurbines_EnthalpyStart` | both classes with `use_T_start = false` at their nominal point: superheated and wet steam, air; one with its own `T_nominal` | the nominal flow within 1e-5; with its own `T_nominal`, the nominal flow times the square root of the density ratio, within 1e-3 |
| `TRANSFORMTest.Fluid.Machines.WetSteam_Efficiencies` | the three efficiency models in `SteamTurbine` from 60 to 8 bar, the inlet steam from 37 % of moisture to superheated | with $\eta_{nom}$ = 0.88 and $\alpha$ = 0.8 the efficiency rises from 0.6248 to 0.8596; efficiency and outlet enthalpy by hand with the steam properties of CoolProp within 2e-4 |
| `TRANSFORMTest.Fluid.Machines.MultiStageTurbine_OffDesign` | `MultiStageTurbine` with two stages sized for 60, 15 and 1 bar, run from 45 bar and 680 K to 1.5 bar, with 8 and then 3 kg/s of steam taken between the stages | flows, pressure and temperature of the tap, outlet enthalpy and shaft power (20.0 and 21.1 MW) by the law above for both stages, solved outside Modelica with IAPWS-IF97, within 1e-4 |
| `TRANSFORMTest.Fluid.Machines.SteamPlant_DesignFlow` | two `SteamTurbine` in series in `Examples.MoltenSaltReactor.Components.BOP3`, sized for 248, 79 and 34.5 bar and 1353 kg/s, $\eta_{is}$ = 0.85; the steam between them is colder than the temperature the second one is sized for | 245.5 and 69.1 bar before the two turbines and 614.3 MW at the shaft, by the law above solved outside Modelica with IAPWS-IF97, within 1e-4 |
| `TRANSFORMTest.Fluid.Machines.Turbine_EfficiencyCurve` | `Turbine_SinglePhase_Stodola` with the default curve from rest to 1.8 times the nominal speed; and with a curve from the lines of 60, 80, 100 and 120 % speed of the turbine map lpt2269 of NPSS, run at 70, 90 and 110 % | torque over that at nominal speed $2 - N/N_{nom}$ within 1e-4; efficiency of the map at the other speeds within 1 % |

Not covered by a test: reverse flow, a medium whose $c_p$ varies, `Turbine_SinglePhase` and
`Turbine_SinglePhase_Mechanical` (obsolete).

![Left: the power the gas gives up, eta_mech times that, and the power at the shaft. Right: eta_mech](figure.svg)
