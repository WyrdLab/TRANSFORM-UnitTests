# Start with reversed flow

Pipes, heat exchangers and core channels start from a pressure at `port_a` and a mass flow rate. This page
covers the pressure they take at `port_b`, and the pressure drop that `HeatExchangers.Simple_HX` and
`Simple_HX_A` derive from both for the whole run.

## Equations

With the start flow $\dot m_0$, positive from `port_a` to `port_b`, the default start pressure at `port_b` is

$$p_{b,0} = p_{a,0} - \Delta p_0 \, \mathrm{sign}(\dot m_0), \qquad \Delta p_0 = 1\ \mathrm{kPa}$$

(2 kPa for fluid 2 of the simple heat exchangers), so that the pressure falls in the direction of the flow. The simple
heat exchangers have a linear flow resistance, by default

$$R = \frac{p_{a,0} - p_{b,0}}{\dot m_0}$$

which is positive for both directions. With a start flow of zero it is $\Delta p_0$ over 1 kg/s.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Pipes.ReversedStart_Pipe` | `GenericPipe` with three volumes and a start flow of -0.5 kg/s | the pressures start at 200, 200.5 and 201 kPa |
| `TRANSFORMTest.HeatExchangers.ReversedStart_Distributed` | `GenericDistributed_HX`, `GenericDistributed_HX_withMass` and `GenericDistributed_HX_Rwall`, both sides reversed | the pressure starts 1 kPa higher at the ports b, on all six sides |
| `TRANSFORMTest.Nuclear.ReversedStart_CoreChannels` | `Nuclear.CoreSubchannels.Regions_1`, `Regions_2` and `Regions_3` with coolant from `port_b` to `port_a` | the pressure starts 1 kPa higher at `port_b` |
| `TRANSFORMTest.HeatExchangers.Simple_HX_ReversedStart` | `Simple_HX` and `Simple_HX_A` with start flows of -0.2 and -0.5 kg/s and flows of -0.3 and -0.4 kg/s, and both with start flows of zero | the pressure drops are 1500 and 1600 Pa against `port_a`, and 300 and 800 Pa with start flows of zero; the heat flows match the balance of two well-mixed volumes per fluid (26118.7 and 33372.1 W) within 1e-4 |
| `TRANSFORMTest.HeatExchangers.Simple_HX_EqualStartPressures` | `Simple_HX` and `Simple_HX_A` with equal start pressures, one pair equal only up to rounding, start flows of 0.2, 0.5 and 2 kg/s and flows of 0.3 and 0.4 kg/s | the pressure drops are 0.3, 0.4 and 0.2 Pa: 1 Pa/(kg/s), or 1 Pa over the start flow above 1 kg/s; the heat flows match the balance of two well-mixed volumes per fluid (26122.5 and 33378.5 W) within 1e-4 |

After the start, the first three tests are only compared with their own baseline.

## Start temperatures from a function

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Fluid.Pipes.StartTemperature_Calculated` | `GenericPipe_withWall`, and a `SimpleVolume` in front of a `GenericPipe`, whose start temperatures are parameters 62.2 and 35.5 K below the saturation temperature, between the boundaries of this library; the arriving water is 15 K warmer and 10 K colder | the water starts at the IAPWS-IF97 values, the volume follows a stirred tank by hand, and all end at the temperature of the arriving water, within 0.05 K |
| `TRANSFORMTest.Fluid.Pipes.StartTemperature_Volumes` | closed pipes with air at rest, free start: one pressure for all volumes with 300 to 600 K along the pipe, a start temperature for each volume, and a start from the enthalpy of 450 K | each volume keeps the temperature that was set, within 0.01 K |
| `TRANSFORMTest.Fluid.Pipes.StartTemperature_Ends` | closed pipes with air at rest, free start: a `GenericPipe_MultiTransferSurface` between two temperatures, one between two enthalpies, and a `GenericPipe` between two enthalpies | the first and the last volume start at the values of the two ends, the others at even steps, within 0.01 K |
