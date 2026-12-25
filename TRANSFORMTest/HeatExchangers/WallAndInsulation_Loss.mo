within TRANSFORMTest.HeatExchangers;
model WallAndInsulation_Loss "Shell wall with insulation that heats up and loses heat to the ambient"
  extends TRANSFORM.Icons.Example;
  package BC = TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat;
  import Modelica.Constants.pi;
  import Modelica.Fluid.Types.Dynamics;
  TRANSFORM.HeatExchangers.Components.WallAndInsulationHX shell(
    nV=2,
    dlengths={0.5,1.2},
    surfaceAreas={2*pi*0.15*0.5,2*pi*0.2*1.2},
    ths_wall={0.01,0.02},
    ths_insulation={0.05,0.08},
    Ts_ambient={290,310},
    alphas_ambient={8,15},
    redeclare package Material_wall = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_8000_cp_500,
    redeclare package Material_insulation = TRANSFORM.Media.Solids.CustomSolids.Lambda_0_33_d_1200_cp_500,
    energyDynamics_wall=Dynamics.FixedInitial,
    energyDynamics_insulation=Dynamics.FixedInitial,
    T_wall_start={350,400},
    T_insulation_start={300,320},
    Q_gen={0,200}) "Radius 0.15 and 0.2 m";
  TRANSFORM.HeatAndMassTransfer.Resistances.Heat.Specified_Resistance film[2](R_val={0.05,0.02});
  BC.Temperature fluid[2](T={500,450});
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={shell.port[1].Q_flow,shell.port[2].Q_flow,shell.wall[1].material.T,shell.insulation[1].material.T,shell.insulation[2].material.T,
        shell.boundary.port[2].Q_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(fluid.port, film.port_a);
  connect(film.port_b, shell.port);
  annotation (experiment(StopTime=40000, Interval=200, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>WallAndInsulationHX</code> with two shell volumes of unequal radius, length, wall, insulation, ambient and start temperature. The wall of the second makes
200 W itself. The fluid stands behind a given resistance. At the end of the run the shell is at steady state.</p>
<p>x[1], x[2]: heat into the wall of each volume. x[3]: temperature of the first wall. x[4], x[5]: temperature of the insulation of both. x[6]: heat into the ambient at the second.</p>
<p>Status: validated (reference: the two heat balances with the resistances of cylindrical shells, solved outside Modelica).</p>
</html>"));
end WallAndInsulation_Loss;
