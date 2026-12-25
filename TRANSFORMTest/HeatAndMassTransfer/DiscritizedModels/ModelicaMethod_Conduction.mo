within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model ModelicaMethod_Conduction "Cooling plates and blocks, and steady steel walls, with ModelicaMethod.Conduction_12D and Conduction_123D"
  extends TRANSFORM.Icons.Example;
  package Geo = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  package MM = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.ModelicaMethod;
  package BC = TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat;
  package Mat = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_8000_cp_500;
  package Steel = TRANSFORM.Media.Solids.SS316;
  import Modelica.Constants.pi;
  import Modelica.Fluid.Types.Dynamics;
  parameter SI.Time t_end=100 "Length of the run";
  model Plate "Insulated plate of 0.06 x 0.04 m with half a cosine along both sides"
    parameter Integer n[2];
    MM.Conduction_12D wall(
      use_dim2=true,
      exposeState_a1=false,
      exposeState_a2=false,
      energyDynamics=Dynamics.FixedInitial,
      redeclare package Material = Mat,
      redeclare model Geometry = Geo.Plane_2D (nX=n[1], nY=n[2], length_x=0.06, length_y=0.04, length_z=0.5),
      Q_gen=zeros(n[1], n[2]),
      Ts_start={{500 + 80*cos(pi*(i - 0.5)/n[1])*cos(pi*(j - 0.5)/n[2]) for j in 1:n[2]} for i in 1:n[1]});
  end Plate;
  model Block "Insulated block of 0.06 x 0.04 x 0.09 m with half a cosine along all sides"
    parameter Integer n[3];
    MM.Conduction_123D wall(
      use_dim2=true,
      use_dim3=true,
      exposeState_a1=false,
      exposeState_a2=false,
      exposeState_a3=false,
      energyDynamics=Dynamics.FixedInitial,
      redeclare package Material = Mat,
      redeclare model Geometry = Geo.Plane_3D (nX=n[1], nY=n[2], nZ=n[3], length_x=0.06, length_y=0.04, length_z=0.09),
      Q_gen=zeros(n[1], n[2], n[3]),
      Ts_start={{{500 + 80*cos(pi*(i - 0.5)/n[1])*cos(pi*(j - 0.5)/n[2])*cos(pi*(k - 0.5)/n[3]) for k in 1:n[3]} for j in 1:n[2]} for i in 1:n[1]});
  end Block;
  Plate coarse(n={4,3});
  Plate fine(n={8,6});
  Block coarse3(n={3,2,4});
  Block fine3(n={4,4,6});
  // Three parallel steel walls of 60 mm between two temperatures, in layers of 10, 20 and 30 mm
  MM.Conduction_12D layers(
    nParallel=3,
    use_dim2=true,
    energyDynamics=Dynamics.SteadyState,
    redeclare package Material = Steel,
    redeclare model Geometry = Geo.Plane_2D (nX=2, nY=3, length_x=0.2, length_z=0.5, dys={{0.01,0.02,0.03},{0.01,0.02,0.03}}),
    Q_gen=zeros(2, 3),
    T_a1_start=500,
    T_a2_start=500) "State of the first layer at the hot face";
  MM.Conduction_123D layers3(
    nParallel=3,
    use_dim2=true,
    use_dim3=true,
    exposeState_a3=false,
    exposeState_b3=true,
    energyDynamics=Dynamics.SteadyState,
    redeclare package Material = Steel,
    redeclare model Geometry = Geo.Plane_3D (nX=2, nY=1, nZ=3, length_x=0.2, length_y=0.5, dzs={{{0.01,0.02,0.03}},{{0.01,0.02,0.03}}}),
    Q_gen=zeros(2, 1, 3),
    Ts_start=fill(500, 2, 1, 3)) "State of the last layer at the cold face";
  // The same layers with a constant conductivity and a heat source, both faces cold
  parameter SI.Power Q_layers[3]={6000,18000,12000} "Heat of the layers in half of the three walls, at the start";
  MM.Conduction_12D heated(
    nParallel=3,
    use_dim2=true,
    exposeState_a2=false,
    exposeState_b2=false,
    energyDynamics=Dynamics.SteadyState,
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Plane_2D (nX=2, nY=3, length_x=0.2, length_z=0.5, dys={{0.01,0.02,0.03},{0.01,0.02,0.03}}),
    Q_gen={{Q_layers[j]*(1 + time/t_end) for j in 1:3} for i in 1:2});
  BC.Temperature hot(use_port=true, T_ext=600 + 200*time/t_end);
  BC.Temperature cold(T=350);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={coarse.wall.unitCell[1, 1].T,fine.wall.unitCell[1, 1].T,coarse3.wall.unitCell[1, 1, 1].T,
        fine3.wall.unitCell[1, 1, 1].T,sum(layers.port_a2.Q_flow),layers.unitCell[2, 2].T,layers3.port_a3[1, 1].Q_flow,layers3.unitCell[2, 1, 2].T,heated.unitCell[1, 2].T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  for i in 1:2 loop
    connect(hot.port, layers.port_a2[i]);
    connect(cold.port, layers.port_b2[i]);
    connect(hot.port, layers3.port_a3[i, 1]);
    connect(cold.port, layers3.port_b3[i, 1]);
    connect(cold.port, heated.port_a2[i]);
    connect(cold.port, heated.port_b2[i]);
  end for;
  annotation (experiment(StopTime=100, Interval=1, Tolerance=1e-08, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>ModelicaMethod.Conduction_12D</code> and <code>Conduction_123D</code>.</p>
<p>Insulated bodies start with half a period of a cosine along each side. The profile keeps its shape and fades. x[1], x[2]: corner volume of a plate of 4 x 3 and of
8 x 6 volumes. x[3], x[4]: corner volume of a block of 3 x 2 x 4 and of 4 x 4 x 6 volumes.</p>
<p>Three parallel steel walls of 0.1 m2 whose conductivity rises with temperature, in layers of 10, 20 and 30 mm between 600 to 800 K and 350 K. x[5], x[6]: heat
flow rate and temperature of the second layer in 2-D, where the state of the first layer lies at the hot face. x[7], x[8]: heat flow rate into half of the walls and
the same temperature in 3-D, where the state of the last layer lies at the cold face.</p>
<p>x[9]: temperature of the second layer of the same three walls with a constant conductivity, both faces at 350 K, while a heat source in the layers of all three walls doubles.</p>
<p>Status: validated (reference: the fading of a cosine profile on a grid; for the walls the integral of the conductivity and, for x[9], the resistances of the layers, by hand).</p>
</html>"));
end ModelicaMethod_Conduction;
