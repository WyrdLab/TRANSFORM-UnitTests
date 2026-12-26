within TRANSFORMTest.Fluid.ClosureRelations;
model WallState_GasMixture "Viscosity at the wall of a mixture of hydrogen and nitrogen"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.IdealGases.MixtureGases.CombustionAir (
      mediumName="HydrogenNitrogen",
      data={Modelica.Media.IdealGases.Common.SingleGasesData.H2,Modelica.Media.IdealGases.Common.SingleGasesData.N2},
      fluidConstants={Modelica.Media.IdealGases.Common.FluidData.H2,Modelica.Media.IdealGases.Common.FluidData.N2},
      substanceNames={"Hydrogen","Nitrogen"},
      reference_X={0.5,0.5}) "Mixture with another composition as its default";
  package HM = TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
  parameter SI.MassFraction X_H2[2]={0.02,0.2} "Hydrogen in the two segments";
  parameter SI.Temperature Ts[2]={300,350} "Gas temperatures";
  parameter SI.Temperature Ts_wall[2,1]={{300.01},{450}} "Wall temperatures";
  Medium.ThermodynamicState states[2]={Medium.setState_pTX(2e5, Ts[i], {X_H2[i],1 - X_H2[i]}) for i in 1:2};
  HM.Nus_SinglePhase_2Region_modelBased heatTransfer(
    redeclare package Medium = Medium,
    redeclare model Nus_region2 = HM.BaseClasses.SinglePhase.Nu_SiederTate (A=0.023),
    nHT=2,
    nSurfaces=1,
    states=states,
    vs={30 + 5*time,60 - 5*time},
    dimensions={0.05,0.04},
    crossAreas={2e-3,1.2e-3},
    dlengths={0.5,1.5},
    roughnesses={1e-5,1e-5},
    surfaceAreas={{0.08},{0.19}},
    Ts_start=Ts) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature wall[2,1](T=Ts_wall)
    annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=4, x={heatTransfer.Nus[1, 1],heatTransfer.Nus[2, 1],
        1e5*Medium.dynamicViscosity(heatTransfer.states_wall[1, 1]),1e5*Medium.dynamicViscosity(heatTransfer.states_wall[2, 1])})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(wall.port, heatTransfer.heatPorts);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the state of the fluid at the wall in the heat transfer models of a pipe. The gas has 2 % and 20 % hydrogen by mass in the two segments, the
default composition of the medium is 50 %. The viscosity at the wall, which the correlation of Sieder and Tate uses, must be that of the gas in the segment.</p>
<p>x[1], x[2]: Nusselt numbers in both segments, with a wall 0.01 K and 100 K warmer than the gas. x[3], x[4]: viscosity at the wall times 1e5.</p>
<p>Status: validated for x[1], x[3] and x[4] (reference: the formula of Wilke with tabulated viscosities of hydrogen and nitrogen, 2 % and 5 % above the viscosity at the wall; in the first segment
the wall has the viscosity of the gas, so the last factor of the correlation is 1, and the Nusselt number is within 4 % of the equation with tabulated properties), regression-locked for x[2].</p>
</html>"));
end WallState_GasMixture;
