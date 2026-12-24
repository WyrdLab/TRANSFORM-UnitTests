within TRANSFORMTest.HeatAndMassTransfer.HeatTransfer;
model Film_Composition "The film at a wall has the composition of the fluid: hydrogen with nitrogen, humid air, and water"
  extends TRANSFORM.Icons.Example;
  package H2N2 "Hydrogen and nitrogen, reference composition half and half"
    extends Modelica.Media.IdealGases.Common.MixtureGasNasa(
      mediumName="H2N2",
      data={Modelica.Media.IdealGases.Common.SingleGasesData.H2,Modelica.Media.IdealGases.Common.SingleGasesData.N2},
      fluidConstants={Modelica.Media.IdealGases.Common.FluidData.H2,Modelica.Media.IdealGases.Common.FluidData.N2},
      substanceNames={"H2","N2"},
      reference_X={0.5,0.5});
  end H2N2;
  package Air = Modelica.Media.Air.MoistAir;
  package Water = Modelica.Media.Water.StandardWater;
  model Wall "Two segments of gas or liquid along a warmer wall"
    replaceable package Medium = Modelica.Media.Water.StandardWater constrainedby Modelica.Media.Interfaces.PartialMedium;
    input Medium.ThermodynamicState states[2];
    input SI.Temperature Ts_wall[2];
    TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Nus_SinglePhase_2Region h(
      redeclare package Medium = Medium,
      nHT=2,
      states=states,
      Ts_wall=Ts_wall,
      Ts_fluid={Medium.temperature(states[1]),Medium.temperature(states[2])},
      vs={10,10},
      dimensions={0.02,0.02},
      crossAreas={3.1416e-4,3.1416e-4},
      dlengths={1,1},
      roughnesses={1e-5,1e-5});
  end Wall;
  Real X_H2=0.1 + 0.8*time "Mass fraction of hydrogen in the first segment";
  Real X_steam=0.005 + 0.02*time "Mass fraction of steam in the air of the first segment";
  Wall gas(redeclare package Medium = H2N2, states={H2N2.setState_pTX(2e5, 300, {X_H2,1 - X_H2}),H2N2.setState_pTX(5e5, 340, {0.2,0.8})}, Ts_wall={400,440});
  Wall air(redeclare package Medium = Air, states={Air.setState_pTX(1e5, 330, {X_steam,1 - X_steam}),Air.setState_pTX(3e5, 330, {0.02,0.98})}, Ts_wall={350,370});
  Wall water(redeclare package Medium = Water, states={Water.setState_pT(5e5, 300),Water.setState_pT(150e5, 400)}, Ts_wall={320,500});
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={gas.h.mediums_film[1].d,gas.h.mediums_film[1].cp,gas.h.mediums_film[2].d,gas.h.mediums_film[2].cp,
        air.h.mediums_film[1].d,air.h.mediums_film[2].d,water.h.mediums_film[1].d,water.h.mediums_film[2].d,gas.h.alphas[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.02, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the film state of the heat transfer models of <code>HeatAndMassTransfer</code>: the pressure and composition of the fluid at the
mean of its temperature and that of the wall. Each fluid has two segments of different pressure, temperature and composition. In the first, the
hydrogen in the gas rises from 0.1 to 0.9, the steam in the air from 0.005 to 0.025 kg/kg.</p>
<p>x[1], x[2]: density and heat capacity of the gas film in the first segment, x[3], x[4]: in the second. x[5], x[6]: density of the air film in the
two segments. x[7], x[8]: density of a film of water, a fluid of one substance. x[9]: heat transfer coefficient of the gas in the first segment.</p>
<p>Status: validated (reference: densities of the gases from the ideal gas law, heat capacities and density of water from CoolProp; x[9] is compared
with its baseline).</p>
</html>"));
end Film_Composition;
