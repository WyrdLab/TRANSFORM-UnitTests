within TRANSFORMTest.Experiments;
model SubcooledBoiling_SteamShare "Steam share along a heated tube, from cold water to boiling (Moscow Power Institute)"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.Water.StandardWater;
  model Tube "Upright tube, heated evenly"
    parameter SI.Pressure p "Pressure";
    parameter Real G(unit="kg/(m2.s)") "Mass flow per area";
    parameter SI.HeatFlux q "Heat flux at the inner wall";
    parameter SI.TemperatureDifference dT_sub "Inlet temperature below the boiling point";
    parameter SI.Length D=0.012 "Inner diameter";
    parameter SI.Length L=1.5 "Heated length";
    parameter Integer nV=10 "Number of volumes";
    input SI.Length z "Height at which the steam share is given";
    input Real heating "Heating as a share of the final heating";
    final parameter SI.Temperature T_in=Medium.saturationTemperature(p) - dT_sub "Inlet temperature";
    final parameter SI.SpecificEnthalpy h_l=Medium.bubbleEnthalpy(Medium.setSat_p(p)) "Boiling water";
    final parameter SI.SpecificEnthalpy h_v=Medium.dewEnthalpy(Medium.setSat_p(p)) "Dry steam";
    final parameter SI.SpecificEnthalpy h_in=Medium.specificEnthalpy_pT(p, T_in) "Inlet";
    // steady flow: the outlet of volume i has the enthalpy of the volume, so it belongs to the height i*L/nV
    Real x=Modelica.Math.Vectors.interpolate({i*L/nV for i in 0:nV}, cat(1, {(h_in - h_l)/(h_v - h_l)}, {(pipe.mediums[i].h - h_l)/(h_v - h_l) for i in 1:nV}), z) "Quality at z from the heat balance; negative below boiling";
    TRANSFORM.Units.VoidFraction alpha=TRANSFORM.Fluid.ClosureRelations.VoidFraction.Functions.alphaV_Homogeneous_wSlipRatio(
        max(x, 0), Medium.bubbleDensity(Medium.setSat_p(p)), Medium.dewDensity(Medium.setSat_p(p)), 1) "Steam share of the cross section at z, water and steam in equilibrium";
    final parameter Medium.ThermodynamicState liquid=Medium.setBubbleState(Medium.setSat_p(p)) "Boiling water";
    TRANSFORM.Units.VoidFraction alpha_wall=TRANSFORM.Fluid.ClosureRelations.VoidFraction.Functions.alphaV_DriftFlux(
        TRANSFORM.Fluid.ClosureRelations.VoidFraction.Functions.x_SubcooledBoiling(x, heating*q, G, D, Medium.thermalConductivity(liquid), Medium.specificHeatCapacityCp(liquid), h_v - h_l),
        G, Medium.density(liquid), Medium.dewDensity(Medium.setSat_p(p)), Medium.surfaceTension(Medium.setSat_p(p))) "The same with the steam that forms at the wall before the water boils, faster than the water";
    TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe(
      redeclare package Medium = Medium,
      redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (nV=nV, dimension=D, length=L, dheight=L),
      redeclare model FlowModel = TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.TwoPhase_Developed_2Region_NumStable,
      redeclare model InternalHeatGen = TRANSFORM.Fluid.ClosureRelations.InternalVolumeHeatGeneration.Models.DistributedVolume_1D.GenericHeatGeneration (Q_gen=heating*q*Modelica.Constants.pi*D*L/nV),
      p_a_start=p, p_b_start=p, T_a_start=T_in, m_flow_a_start=G*Modelica.Constants.pi*D^2/4) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
    TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T inlet(redeclare package Medium = Medium, m_flow=G*Modelica.Constants.pi*D^2/4, T=T_in, nPorts=1) annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
    TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(redeclare package Medium = Medium, p=p, T=T_in, nPorts=1) annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  equation
    connect(inlet.ports[1], pipe.port_a);
    connect(pipe.port_b, outlet.ports[1]);
  end Tube;
  Real heating=min(1, time/20) "The heating is raised over 20 s: at full power from the start, all water would begin to boil at once";
  SI.Length z=min(1.5, max(0, (time - 50)/100)) "Height: runs up the tube from 50 s, when the flow is steady";
  Tube p30(p=3.01e6, G=990, q=0.98e6, dT_sub=62.2, z=z, heating=heating) "3 MPa";
  Tube p44(p=4.41e6, G=994, q=0.90e6, dT_sub=66.4, z=z, heating=heating) "4.4 MPa";
  Tube p68(p=6.84e6, G=961, q=1.13e6, dT_sub=91.4, z=z, heating=heating) "6.8 MPa";
  Tube p108(p=10.81e6, G=966, q=1.13e6, dT_sub=87.9, z=z, heating=heating) "10.8 MPa";
  Tube p147(p=14.68e6, G=1000, q=1.13e6, dT_sub=80.6, z=z, heating=heating) "14.7 MPa";
  Tube q044(p=6.81e6, G=998, q=0.44e6, dT_sub=36.1, z=z, heating=heating) "6.8 MPa, 0.44 MW/m2";
  Tube q170(p=6.74e6, G=988, q=1.70e6, dT_sub=140.4, z=z, heating=heating) "6.7 MPa, 1.70 MW/m2";
  annotation (experiment(StopTime=200, Interval=0.5, Tolerance=1e-6));
end SubcooledBoiling_SteamShare;
