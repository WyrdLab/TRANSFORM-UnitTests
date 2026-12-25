within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model DiffusionCoefficients_Volumes "Diffusion coefficients of two substances in each volume of a wall"
  extends TRANSFORM.Icons.Example;
  package Dim1 = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1;
  package Mat = TRANSFORM.Media.Solids.SS316;
  parameter SI.Time t_end=1 "Length of the run";
  Mat.ThermodynamicState states[3]={Mat.setState_T(600 + 100*i*(1 + time/t_end)) for i in 1:3} "Temperatures of the volumes";
  Dim1.ArrheniusMassDiffusionCoefficient arrhenius(
    redeclare package Material = Mat,
    nVs={3},
    nC=2,
    states=states,
    Cs=fill(1, 3, 2),
    Vs=fill(1e-3, 3),
    crossAreas_1=fill(0.1, 4),
    lengths_1=fill(0.01, 3),
    Ea={{4e4,6e4},{5e4,7e4},{4.5e4,2e4}},
    A={{4e-7,2e-7},{3e-7,5e-7},{6e-7,1e-7}},
    beta={{1,1},{1,1},{1,2}});
  Dim1.GenericMassDiffusionCoefficient same(
    redeclare package Material = Mat,
    nVs={3},
    nC=2,
    states=states,
    Cs=fill(1, 3, 2),
    Vs=fill(1e-3, 3),
    crossAreas_1=fill(0.1, 4),
    lengths_1=fill(0.01, 3),
    D_ab0={2e-9,5e-9*(1 + time/t_end)}) "The same in every volume";
  Dim1.GenericMassDiffusionCoefficient each_volume(
    redeclare package Material = Mat,
    nVs={3},
    nC=2,
    states=states,
    Cs=fill(1, 3, 2),
    Vs=fill(1e-3, 3),
    crossAreas_1=fill(0.1, 4),
    lengths_1=fill(0.01, 3),
    D_abs0={{1e-9,2e-9},{3e-9*(1 + time/t_end),4e-9},{6e-9,8e-9*(1 + time/t_end)}}) "Another one in each volume";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={arrhenius.D_abs[1, 2],arrhenius.D_abs[2, 1],arrhenius.D_abs[3, 2],same.D_abs[3, 2],each_volume.D_abs[2, 1],each_volume.D_abs[3, 2]}*1e9)
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.02, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>ArrheniusMassDiffusionCoefficient</code> and <code>GenericMassDiffusionCoefficient</code> with three volumes whose temperatures rise
from 700, 800 and 900 K to 800, 1000 and 1200 K. All values are in 1e-9 m2/s.</p>
<p>x[1]: second substance in volume 1. x[2]: first substance in volume 2. x[3]: second substance in volume 3, with the exponent 2. x[4]: a given coefficient that
changes in time, second substance in volume 3. x[5], x[6]: another given coefficient in each volume, first substance in volume 2 and second in volume 3.</p>
<p>Status: validated (reference: the equation, by hand).</p>
</html>"));
end DiffusionCoefficients_Volumes;
