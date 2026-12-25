# DC motor and speed source

`Mechanics.SimpleMotor` is a DC motor driven by its armature voltage; `Mechanics.Rotational.Sources.VariableSpeed` turns a shaft at a given speed, whatever torque that takes.

## Equations

With the voltage $U$, the current $i$, the speed $\omega$, the torque constant $k_T$ and the torque $\tau_L$ that the load takes:

$$L \frac{di}{dt} = U - R\, i - k_T\, \omega, \qquad J \frac{d\omega}{dt} = k_T\, i - d\, \omega - \tau_L$$

The speed source gives the torque that the parts on its shaft need: $\tau = J_L\, d\omega/dt + d_L\, \omega$ for a rotor with a damper.

## Tests

| Test | What it checks | Result |
| --- | --- | --- |
| `TRANSFORMTest.Mechanics.Motor_SpeedSources` | a motor (2 ohm, 0.05 H, 0.6 N.m/A, 0.02 kg.m²) with a flywheel and a braking torque of 1.5 N.m, from rest, while the voltage falls from 24 to -8 V in 1 s; the speed source at a constant speed, and at a speed that falls from 50 to -30 rad/s with a rotor of 0.5 kg.m² and a damper | speed, current and shaft torque match the two differential equations, solved outside Modelica, within 1e-4; the torques and the angle of the driven shafts match the balance by hand within 1e-5 |
