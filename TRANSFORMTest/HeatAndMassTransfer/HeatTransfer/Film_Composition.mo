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
  model Wall "Gas or liquid along a wall that is 100 K, or 20 K, warmer"
    replaceable package Medium = Modelica.Media.Water.StandardWater constrainedby Modelica.Media.Interfaces.PartialMedium;
    input Medium.ThermodynamicState state;
    input SI.Temperature T_wall;
    TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Nus_SinglePhase_2Region h(
      redeclare package Medium = Medium,
      nHT=1,
      states={state},
      Ts_wall={T_wall},
      Ts_fluid={Medium.temperature(state)},
      vs={10},
      dimensions={0.02},
      crossAreas={3.1416e-4},
      dlengths={1},
      roughnesses={1e-5});
  end Wall;
  Real X_H2=0.1 + 0.8*time "Mass fraction of hydrogen";
  Real X_steam=0.005 + 0.02*time "Mass fraction of steam in the air";
  Wall gas(redeclare package Medium = H2N2, state=H2N2.setState_pTX(2e5, 300, {X_H2,1 - X_H2}), T_wall=400);
  Wall air(redeclare package Medium = Air, state=Air.setState_pTX(1e5, 330, {X_steam,1 - X_steam}), T_wall=350);
  Wall water(redeclare package Medium = Water, state=Water.setState_pT(5e5, 300), T_wall=320 + 20*time);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={gas.h.mediums_film[1].d,gas.h.mediums_film[1].cp,air.h.mediums_film[1].d,water.h.mediums_film[1].d,
        gas.h.alphas[1]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.02, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the film state of the heat transfer models of <code>HeatAndMassTransfer</code>: the pressure and composition of the fluid at the
mean of its temperature and that of the wall. The hydrogen in the gas rises from 0.1 to 0.9, the steam in the air from 0.005 to 0.025 kg/kg.</p>
<p>x[1], x[2]: density and heat capacity of the gas film at 350 K. x[3]: density of the air film at 340 K. x[4]: density of a film of water, a
fluid of one substance. x[5]: heat transfer coefficient of the gas.</p>
<p>Status: validated (reference: x[1] and x[3] ideal gas law, x[2] ideal gas heat capacities and x[4] density from CoolProp; x[5] is compared
with its baseline).</p>
</html>"));
end Film_Composition;
