within TRANSFORMTest.HeatExchangers;
model StartValues_BesideParts "An exchanger, a separator and walls do not change the start values of the volumes beside them"
  extends TRANSFORM.Icons.Example;
  import SI = Modelica.Units.SI;
  package Water = Modelica.Media.Water.StandardWater;
  model Vessel "A volume inside another component, as the pipes of a heat exchanger are"
    replaceable package Medium = Modelica.Media.Interfaces.PartialMedium "Fluid";
    parameter SI.AbsolutePressure p_start "Start pressure";
    parameter SI.Temperature T_start "Start temperature";
    parameter SI.Volume V "Volume";
    TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_a(redeclare package Medium = Medium) "Inlet";
    TRANSFORM.Fluid.Interfaces.FluidPort_State port_b(redeclare package Medium = Medium) "Outlet";
    TRANSFORM.Fluid.Volumes.SimpleVolume volume(
      redeclare package Medium = Medium,
      p_start=p_start,
      T_start=T_start,
      redeclare model Geometry =
          TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=V)) "Volume, start values are guesses";
  equation
    connect(port_a, volume.port_a);
    connect(volume.port_b, port_b);
  end Vessel;
  model Body "A solid inside another component"
    TRANSFORM.HeatAndMassTransfer.Interfaces.HeatPort_State port "Surface";
    TRANSFORM.HeatAndMassTransfer.Volumes.UnitVolume solid(V=0.01, d=8000, cp=500, T_start=500) "Solid, its start value is a guess";
  equation
    connect(solid.port, port);
  end Body;
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T inlet(redeclare package Medium = Water, m_flow=1, T=370, nPorts=1);
  Vessel before(redeclare package Medium = Water, p_start=2.2e5, T_start=380, V=0.01) "Water before the exchanger";
  TRANSFORM.HeatExchangers.EffectivenessNTU_HX exchanger(redeclare package Medium_1 = Water, redeclare package Medium_2 = Water, R_1=1e4, R_2=1e4, UA=1000, cp_1=4200, cp_2=4200) "Exchanger with default start values";
  Vessel after(redeclare package Medium = Water, p_start=2.1e5, T_start=350, V=0.01) "Water after the exchanger";
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance(redeclare package Medium = Water, R=1e4);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Water, p=2e5, T=360, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T coolant(redeclare package Medium = Water, m_flow=1, T=300, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT coolantOutlet(redeclare package Medium = Water, p=3e5, T=300, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h wet(redeclare package Medium = Water, m_flow=1, h=1e6, nPorts=1);
  TRANSFORM.Fluid.Volumes.Separator separator(redeclare package Medium = Water, p_start=4e5, use_T_start=false, h_start=1e6, nPorts_a=1, nPorts_b=1,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.1)) "Separator at 4 bar";
  Vessel liquid(redeclare package Medium = Water, p_start=2.1e5, T_start=350, V=0.01) "Water at the liquid port";
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance liquidResistance(redeclare package Medium = Water, R=1e5), steamResistance(redeclare package Medium = Water, R=1e6);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT liquidOutlet(redeclare package Medium = Water, p=2e5, T=360, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT steamOutlet(redeclare package Medium = Water, p=3e5, T=450, nPorts=1);
  Body body[3] "Solids of 500 K, each at a wall of the default start temperature";
  TRANSFORM.HeatAndMassTransfer.Volumes.SimpleWall wall(th=0.01, surfaceArea=1, redeclare package Material = TRANSFORM.Media.Solids.SS304);
  TRANSFORM.HeatAndMassTransfer.Volumes.SimpleWall_Cylinder wall_Cylinder(length=1, r_inner=0.1, r_outer=0.11, redeclare package Material = TRANSFORM.Media.Solids.SS304);
  TRANSFORM.HeatAndMassTransfer.Volumes.SimpleWall_noMedia wall_noMedia(th=0.01, surfaceArea=1, d=8000, cp=500, lambda=20);
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow insulation[3](each Q_flow=0);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x=cat(1, {before.volume.medium.p,after.volume.medium.p,liquid.volume.medium.p}, body.solid.T)) "Pressures and temperatures of the volumes"
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(inlet.ports[1], before.port_a);
  connect(before.port_b, exchanger.port_a1);
  connect(exchanger.port_b1, after.port_a);
  connect(after.port_b, resistance.port_a);
  connect(resistance.port_b, outlet.ports[1]);
  connect(coolant.ports[1], exchanger.port_a2);
  connect(exchanger.port_b2, coolantOutlet.ports[1]);
  connect(wet.ports[1], separator.port_a[1]);
  connect(separator.port_b[1], steamResistance.port_a);
  connect(steamResistance.port_b, steamOutlet.ports[1]);
  connect(separator.port_Liquid, liquid.port_a);
  connect(liquid.port_b, liquidResistance.port_a);
  connect(liquidResistance.port_b, liquidOutlet.ports[1]);
  connect(body[1].port, wall.port_a);
  connect(body[2].port, wall_Cylinder.port_a);
  connect(body[3].port, wall_noMedia.port_a);
  connect(insulation[1].port, wall.port_b);
  connect(insulation[2].port, wall_Cylinder.port_b);
  connect(insulation[3].port, wall_noMedia.port_b);
  annotation (
    experiment(StopTime=20, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Volumes of water stand before and after an exchanger and at the liquid port of a separator, solids at three walls. The volumes and solids are part of another model, so that a start value of the part beside them would come before theirs.</p>
<ul>
<li>x[1], x[2]: pressure before and after <code>EffectivenessNTU_HX</code>, 2.2 and 2.1 bar at the start.</li>
<li>x[3]: pressure at the liquid port of <code>Separator</code>, 2.1 bar at the start.</li>
<li>x[4] to x[6]: temperature of the solids at <code>SimpleWall</code>, <code>SimpleWall_Cylinder</code> and <code>SimpleWall_noMedia</code>, 500 K at the start.</li>
</ul>
<p>Status: validated (reference: the start values of the volumes at time 0; regression-locked afterwards).</p>
</html>"));
end StartValues_BesideParts;
