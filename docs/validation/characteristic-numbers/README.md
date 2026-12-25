# Characteristic numbers and time constants

`TRANSFORM.Utilities.CharacteristicNumbers` holds the numbers as functions. Its package `Models` has some of them as models with a signal output, which also take the quantities a number is
made of.

## Definitions

With the velocity $v$, the mass flow rate $\dot m$, the flow area $A$, the characteristic length $D$ or $L$, the density $\rho$, the dynamic viscosity $\mu$, the kinematic viscosity
$\nu = \mu/\rho$, the conductivity $\lambda$, the thermal diffusivity $a = \lambda/(\rho c_p)$ and the diffusion coefficient $D_{ab}$:

| Number | Definition |
| --- | --- |
| Reynolds | $Re = \lvert v \rvert D/\nu$, or $\lvert \dot m \rvert D/(A \mu)$ |
| Prandtl, Schmidt, Lewis | $Pr = \nu/a$, $Sc = \nu/D_{ab}$, $Le = a/D_{ab} = Sc/Pr$ |
| Peclet | $Pe = Re\,Pr = \lvert v \rvert D/a$, or $Re\,Sc$ for diffusion |
| Nusselt, Sherwood | $Nu = \alpha D/\lambda$, $Sh = \alpha_M D/D_{ab}$ |
| Friction coefficient | $C_f = \tau_s/(\rho v^2/2)$, with the shear stress $\tau_s$ at the wall |
| Biot | $Bi = \alpha L/\lambda$ with the conductivity of the solid, or $R_{cond}/R_{conv}$ |
| Bond | $Bo = g\,(\rho_l - \rho_v)\,L^2/\sigma$ |
| Knudsen | $Kn$ = distance between interactions over the size of the problem |
| Time constants | $L^2/(4a)$ for conduction and $L^2/(4 D_{ab})$ for diffusion over a distance, $R\,C$ for a body with one temperature |

The Reynolds number is positive for both flow directions. The two Reynolds functions agree when $\dot m = \rho v A$. The Grashof and the Jakob number are tested on the page
[Checks of a run, plot maps, Grashof number, molar masses, sensors](../utilities-and-sensors/README.md).

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Utilities.CharacteristicNumbers_Flow` | ten functions for water whose viscosity and diffusion coefficient rise; velocity and mass flow rate turn independently of each other | the definitions by hand within 1e-6 |
| `TRANSFORMTest.Utilities.CharacteristicNumbers_Solids` | the five models, with both ways to give the inputs, and the functions of the same names; Bond and Knudsen number | the definitions by hand within 1e-6; functions and models differ by less than 1e-12 |
