within TRANSFORMTest.HeatExchangers;
model StartValues_BesideSecondPorts "The second side of an exchanger, two separators and the far face of walls do not change the start values beside them"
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
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T hot(redeclare package Medium = Water, m_flow=1, T=370, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT hotOutlet(redeclare package Medium = Water, p=2e5, T=360, nPorts=1);
  TRANSFORM.HeatExchangers.EffectivenessNTU_HX exchanger(redeclare package Medium_1 = Water, redeclare package Medium_2 = Water, R_1=1e4, R_2=1e4, UA=1000, cp_1=4200, cp_2=4200) "Exchanger with default start values";
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T coolant(redeclare package Medium = Water, m_flow=1, T=300, nPorts=1);
  Vessel before(redeclare package Medium = Water, p_start=3.3e5, T_start=310, V=0.01) "Coolant before the exchanger";
  Vessel after(redeclare package Medium = Water, p_start=3.2e5, T_start=330, V=0.01) "Coolant after the exchanger";
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance(redeclare package Medium = Water, R=1e4);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT coolantOutlet(redeclare package Medium = Water, p=3e5, T=300, nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h wet[2](redeclare package Medium = Water, each m_flow=1, each h=1e6, each nPorts=1);
  TRANSFORM.Fluid.Volumes.MoistureSeparator moistureSeparator(redeclare package Medium = Water, p_start=4e5, use_T_start=false, h_start=1e6,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.1)) "Moisture separator at 4 bar";
  TRANSFORM.Fluid.Volumes.Separator_2phaseOnly separator_2phaseOnly(redeclare package Medium = Water, p_start=4e5, use_T_start=false, h_start=1e6, nPorts_a=1, nPorts_b=1,
    redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (V=0.1)) "Separator at 4 bar";
  Vessel liquid[2](redeclare package Medium = Water, p_start={2.1e5,2.2e5}, each T_start=350, each V=0.01) "Water at the liquid ports";
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance liquidResistance[2](redeclare package Medium = Water, each R=1e5), steamResistance[2](redeclare package Medium = Water, each R=1e6);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT liquidOutlet[2](redeclare package Medium = Water, each p=2e5, each T=360, each nPorts=1);
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT steamOutlet[2](redeclare package Medium = Water, each p=3e5, each T=450, each nPorts=1);
  Body body[3] "Solids of 500 K, each at the far face of a wall of the default start temperature";
  TRANSFORM.HeatAndMassTransfer.Volumes.SimpleWall wall(th=0.01, surfaceArea=1, redeclare package Material = TRANSFORM.Media.Solids.SS304);
  TRANSFORM.HeatAndMassTransfer.Volumes.SimpleWall_Cylinder wall_Cylinder(length=1, r_inner=0.1, r_outer=0.11, redeclare package Material = TRANSFORM.Media.Solids.SS304);
  TRANSFORM.HeatAndMassTransfer.Volumes.SimpleWall_noMedia wall_noMedia(th=0.01, surfaceArea=1, d=8000, cp=500, lambda=20);
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow insulation[3](each Q_flow=0);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=7, x=cat(1, {before.volume.medium.p,after.volume.medium.p}, liquid.volume.medium.p, body.solid.T)) "Pressures and temperatures of the volumes"
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(hot.ports[1], exchanger.port_a1);
  connect(exchanger.port_b1, hotOutlet.ports[1]);
  connect(coolant.ports[1], before.port_a);
  connect(before.port_b, exchanger.port_a2);
  connect(exchanger.port_b2, after.port_a);
  connect(after.port_b, resistance.port_a);
  connect(resistance.port_b, coolantOutlet.ports[1]);
  connect(wet[1].ports[1], moistureSeparator.port_a);
  connect(moistureSeparator.port_b, steamResistance[1].port_a);
  connect(moistureSeparator.port_Liquid, liquid[1].port_a);
  connect(wet[2].ports[1], separator_2phaseOnly.port_a[1]);
  connect(separator_2phaseOnly.port_b[1], steamResistance[2].port_a);
  connect(separator_2phaseOnly.port_Liquid, liquid[2].port_a);
  for i in 1:2 loop
    connect(steamResistance[i].port_b, steamOutlet[i].ports[1]);
    connect(liquid[i].port_b, liquidResistance[i].port_a);
    connect(liquidResistance[i].port_b, liquidOutlet[i].ports[1]);
  end for;
  connect(insulation[1].port, wall.port_a);
  connect(insulation[2].port, wall_Cylinder.port_a);
  connect(insulation[3].port, wall_noMedia.port_a);
  connect(wall.port_b, body[1].port);
  connect(wall_Cylinder.port_b, body[2].port);
  connect(wall_noMedia.port_b, body[3].port);
  annotation (
    experiment(StopTime=20, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>As <code>StartValues_BesideParts</code>, for the ports it leaves out: the second side of the exchanger, the liquid ports of the two other separators and the far face of the walls.</p>
<ul>
<li>x[1], x[2]: pressure before and after side 2 of <code>EffectivenessNTU_HX</code>, 3.3 and 3.2 bar at the start.</li>
<li>x[3], x[4]: pressure at the liquid port of <code>MoistureSeparator</code> and <code>Separator_2phaseOnly</code>, 2.1 and 2.2 bar at the start.</li>
<li>x[5] to x[7]: temperature of the solids at <code>port_b</code> of <code>SimpleWall</code>, <code>SimpleWall_Cylinder</code> and <code>SimpleWall_noMedia</code>, 500 K at the start.</li>
</ul>
<p>Status: validated (reference: the start values of the volumes at time 0; regression-locked afterwards).</p>
</html>"));
end StartValues_BesideSecondPorts;
