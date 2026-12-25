within TRANSFORMTest.Experiments;
model Pressurizer_Surge "Water pushed into, and drawn from, a small tank of steam and water (MIT pressurizer tests)"
  extends TRANSFORM.Icons.Example;
  model Tank "Closed steel tank with a surge port and the heat that the steam gives to the wall"
    package Medium = Modelica.Media.Water.StandardWater;
    import Modelica.Fluid.Types.Dynamics;
    parameter SI.Length D=0.203 "Inner diameter";
    parameter SI.Length H=1.143 "Height";
    parameter SI.Length s_wall=0.0095 "Wall thickness";
    parameter SI.Pressure p_start "Measured: pressure at the start";
    parameter SI.Length level_start "Measured: water level at the start";
    parameter SI.Length level_end "Measured: water level after the surge";
    parameter SI.Time t_start "Measured: start of the surge";
    parameter SI.Time t_end "Measured: end of the surge";
    parameter SI.Temperature T_surge=Medium.saturationTemperature(p_start) "Temperature of the water that enters";
    parameter SI.CoefficientOfHeatTransfer alpha_wall "Heat transfer coefficient between steam and wall";
    parameter SI.Time tau=1 "Time in which steam bubbles leave the water, and drops the steam";
    parameter SI.Area A=0.25*Modelica.Constants.pi*D^2 "Cross section";
    parameter SI.Area A_wall=1 "Area of the modeled piece of wall; it gets the heat per area of the whole wall";
    parameter SI.Length w=1 "Width of that piece";
    parameter SI.MassFlowRate m_flow=A*(level_end - level_start)*Medium.density_pT(p_start, T_surge - 0.5)/(t_end - t_start) "Surge flow that gives the measured change of the level";
    SI.Pressure p=vessel.p "Pressure";
    SI.Length level=vessel.level "Water level";
    SI.Temperature T_vapor=vessel.T_vapor "Steam temperature";
    TRANSFORM.Fluid.Volumes.Pressurizer vessel(
      redeclare package Medium = Medium,
      redeclare model DrumType = TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.DrumTypes.SimpleCylinder (r_1=D/2, h_1=H),
      redeclare model BulkEvaporation = TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.Evaporation.ConstantTimeDelay (tau=tau),
      redeclare model BulkCondensation = TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.Condensation.ConstantTimeDelay (tau=tau),
      redeclare model MassTransfer_VL = TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.PhaseInterface.ConstantMassTransportCoefficient,
      redeclare model HeatTransfer_VL = TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.PhaseInterface.ConstantHeatTransferCoefficient,
      redeclare model HeatTransfer_WL = TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.HeatTransfer.ConstantHeatTransferCoefficient,
      redeclare model HeatTransfer_WV = TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.HeatTransfer.ConstantHeatTransferCoefficient (alpha0=alpha_wall),
      energyDynamics=Dynamics.FixedInitial,
      massDynamics=Dynamics.FixedInitial,
      p_start=p_start,
      Vfrac_liquid_start=level_start/H) "Water and steam" annotation (Placement(transformation(extent={{-20,-20},{20,20}})));
    TRANSFORM.HeatAndMassTransfer.DiscritizedModels.Conduction_1D wall(
      redeclare package Material = TRANSFORM.Media.Solids.SS304,
      redeclare model Geometry = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models.Plane_1D (nX=10, length_x=s_wall, length_y=A_wall/w, length_z=w),
      energyDynamics=Dynamics.FixedInitial,
      T_a1_start=Medium.saturationTemperature(p_start)) "One square meter of the wall in the steam, insulated outside" annotation (Placement(transformation(extent={{60,-10},{80,10}})));
    TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Adiabatic outside annotation (Placement(transformation(extent={{100,-10},{90,10}})));
    TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow toWall(use_port=true, Q_flow_ext=-(vessel.heatPort_WV.Q_flow + lid.Q_flow_ext)*A_wall/(vessel.A_surfaceWV + A)) annotation (Placement(transformation(extent={{36,-10},{56,10}})));
    TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature innerSide[2](each use_port=true, T_ext={wall.port_a1.T,vessel.T_liquid});
    TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow lid(use_port=true, Q_flow_ext=alpha_wall*A*(wall.port_a1.T - vessel.T_vapor)) "The flat lid is steel in the steam too; SimpleCylinder counts the side only";
    TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Adiabatic heater;
    Modelica.Fluid.Sources.MassFlowSource_T surge(
      redeclare package Medium = Medium,
      use_m_flow_in=true,
      T=T_surge - 0.5,
      nPorts=1) annotation (Placement(transformation(extent={{-60,-60},{-40,-40}})));
    Modelica.Fluid.Sources.MassFlowSource_T closed[2](redeclare each package Medium = Medium, each T=500, each m_flow=0, each nPorts=1);
  equation
    surge.m_flow_in = noEvent(if time > t_start and time < t_end then m_flow else 0);
    connect(surge.ports[1], vessel.surgePort);
    connect(closed[1].ports[1], vessel.sprayPort);
    connect(closed[2].ports[1], vessel.steamPort);
    connect(toWall.port, wall.port_a1);
    connect(outside.port, wall.port_b1);
    connect(innerSide[1].port, vessel.heatPort_WV);
    connect(innerSide[2].port, vessel.heatPort_WL);
    connect(heater.port, vessel.liquidHeater);
    connect(lid.port, vessel.vaporHeater);
  end Tank;
  Tank insurge(p_start=0.699e6, level_start=0.36, level_end=0.84, t_start=22, t_end=85, T_surge=297.65, alpha_wall=1e4) "Cold water enters; steam condenses on the wall";
  Tank insurge_insulated(p_start=0.699e6, level_start=0.36, level_end=0.84, t_start=22, t_end=85, T_surge=297.65, alpha_wall=0) "The same without heat to the wall";
  Tank outsurge(p_start=0.865e6, level_start=0.75, level_end=0.24, t_start=6.5, t_end=62.5, alpha_wall=10) "Hot water leaves; the rest boils";
  annotation (experiment(StopTime=150, Interval=0.5, Tolerance=1e-6));
end Pressurizer_Surge;
