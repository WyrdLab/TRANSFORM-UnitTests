within TRANSFORMTest.Experiments;
partial model PartialWaterLoop "Rectangular glass loop in which water is driven by heat alone (BARC/2001/E/034)"
  extends TRANSFORM.Icons.Example;
  replaceable package Medium = Modelica.Media.Water.StandardWater constrainedby Modelica.Media.Interfaces.PartialMedium;
  parameter SI.Length D=0.0269 "Inner diameter of the glass tube";
  parameter Real K_bend=0.9 + 3*0.4/4 "Loss coefficient of a bend, with a quarter of the three tees: values of the report";
  parameter Integer nRun=5 "Number of volumes in each straight run";
  parameter SI.Length heater_run[2] "Heater: length, and height change in flow direction";
  parameter SI.Length hot_runs[:,2] "Straight runs from heater to cooler: length, height change";
  parameter SI.Length cooler_run[2] "Cooler: length, height change";
  parameter SI.Length cold_runs[:,2] "Straight runs from cooler to heater: length, height change";
  parameter SI.Power Qs[:] "Measured: heater power of each steady state";
  parameter SI.Temperature Tms[size(Qs, 1)] "Measured: mean temperature of the loop";
  parameter SI.TemperatureDifference dTs[size(Qs, 1)] "Measured: temperature rise over the heater";
  parameter SI.Time period=4000 "Time given to each steady state";
  parameter SI.MassFlowRate m_flow_start=0.02 "Start value of the flow rate";
  final parameter SI.TemperatureDifference dT_start=Qs[1]/(4180*m_flow_start) "Start value of the rise over the heater";
  parameter SI.Time ramp=1000 "Time from one steady state to the next";
  final parameter Integer nQ=size(Qs, 1) "Number of steady states";
  Real s[nQ - 1]={noEvent(max(0, min(1, (time - k*period)/ramp))) for k in 1:nQ - 1}
    "Way from each steady state to the next. Without events: a restart of the solver can fail here, because water is hardly compressible";
  SI.Power Q=Qs[1] + sum((Qs[k + 1] - Qs[k])*s[k] for k in 1:nQ - 1) "Heater power";
  SI.Temperature Tm_set=Tms[1] + sum((Tms[k + 1] - Tms[k])*s[k] for k in 1:nQ - 1) "Mean temperature to be reached";
  SI.Temperature Tm=sum({heater.Vs*heater.mediums.T,hotLeg.Vs*hotLeg.mediums.T,cooler.Vs*cooler.mediums.T,coldLeg.Vs*coldLeg.mediums.T})
      /(sum(heater.Vs) + sum(hotLeg.Vs) + sum(cooler.Vs) + sum(coldLeg.Vs)) "Mean temperature of the loop";
  SI.Power Q_cooler=Q + 20*(Tm - Tm_set) "Heat taken out: settles where the mean temperature is the measured one";
  SI.TemperatureDifference dT=hotLeg.mediums[1].T - coldLeg.mediums[coldLeg.nV].T "Temperature rise over the heater";
  SI.TemperatureDifference dT_measured=dTs[1] + sum((dTs[k + 1] - dTs[k])*s[k] for k in 1:nQ - 1) "Measured rise over the heater";
  SI.MassFlowRate m_flow=heater.port_a.m_flow "Flow rate around the loop";
  LoopPipe heater(
    D=D, runs={heater_run}, n=nRun, Q=Q,
    T_a_start=Tms[1] - dT_start/2, T_b_start=Tms[1] + dT_start/2, m_flow_a_start=m_flow_start,
    redeclare package Medium = Medium)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=90, origin={-60,0})));
  LoopPipe hotLeg(
    D=D, runs=hot_runs, n=nRun, K_bend=K_bend,
    T_a_start=Tms[1] + dT_start/2, m_flow_a_start=m_flow_start, iVs={hotLeg.nV},
    redeclare package Medium = Medium)
    annotation (Placement(transformation(extent={{-10,50},{10,70}})));
  LoopPipe cooler(
    D=D, runs={cooler_run}, n=nRun, Q=-Q_cooler,
    T_a_start=Tms[1] + dT_start/2, T_b_start=Tms[1] - dT_start/2, m_flow_a_start=m_flow_start,
    redeclare package Medium = Medium)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=-90, origin={60,0})));
  LoopPipe coldLeg(
    D=D, runs=cold_runs, n=nRun, K_bend=K_bend,
    T_a_start=Tms[1] - dT_start/2, m_flow_a_start=m_flow_start,
    redeclare package Medium = Medium)
    annotation (Placement(transformation(extent={{10,-70},{-10,-50}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance tankLine(R=1000, redeclare package Medium = Medium)
    annotation (Placement(transformation(extent={{20,74},{40,94}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT tank(p=101325, T=Tms[1], nPorts=1, redeclare package Medium = Medium)
    "Expansion tank, open to the air" annotation (Placement(transformation(extent={{80,74},{60,94}})));
  inner TRANSFORM.Fluid.SystemTF systemTF annotation (Placement(transformation(extent={{-100,-100},{-80,-80}})));
protected
  model LoopPipe "Straight runs of the tube, one after the other, with heat given to the water"
    parameter SI.Length D "Inner diameter";
    parameter SI.Length runs[:,2] "Straight runs: length, height change";
    parameter Integer n "Number of volumes in each run";
    parameter Real K_bend=0 "Loss coefficient of the bend between two runs";
    input SI.Power Q=0 "Heat given to the water";
    extends TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface(
      redeclare model Geometry = TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.GenericPipe (
          nV=n*size(runs, 1),
          dimensions=fill(D, n*size(runs, 1)),
          roughnesses=fill(1.5e-6, n*size(runs, 1)),
          dlengths={runs[div(j - 1, n) + 1, 1]/n for j in 1:n*size(runs, 1)},
          dheights={runs[div(j - 1, n) + 1, 2]/n for j in 1:n*size(runs, 1)}),
      redeclare model FlowModel =
          TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable (
            Ks_ab={if mod(j, n) == 0 and j < n*size(runs, 1) then K_bend else 0 for j in 1:n*size(runs, 1)}),
      redeclare model InternalHeatGen =
          TRANSFORM.Fluid.ClosureRelations.InternalVolumeHeatGeneration.Models.DistributedVolume_1D.GenericHeatGeneration (
            Q_gen=Q/(n*size(runs, 1))),
      p_a_start=101325,
      p_b_start=101325);
  end LoopPipe;
equation
  connect(heater.port_b, hotLeg.port_a) annotation (Line(points={{-60,10},{-60,60},{-10,60}}, color={0,127,255}));
  connect(hotLeg.port_b, cooler.port_a) annotation (Line(points={{10,60},{60,60},{60,10}}, color={0,127,255}));
  connect(cooler.port_b, coldLeg.port_a) annotation (Line(points={{60,-10},{60,-60},{10,-60}}, color={0,127,255}));
  connect(coldLeg.port_b, heater.port_a) annotation (Line(points={{-10,-60},{-60,-60},{-60,-10}}, color={0,127,255}));
  connect(hotLeg.fluidPorts[1], tankLine.port_a) annotation (Line(points={{0,65},{0,84},{23,84}}, color={0,127,255}));
  connect(tankLine.port_b, tank.ports[1]) annotation (Line(points={{37,84},{60,84}}, color={0,127,255}));
  annotation (Documentation(info="<html>
<p>A loop of glass tube filled with water. One side is heated and the other cooled, and the water flows because the warm side is lighter. The model goes through the measured steady states one after the other and compares the temperature rise over the heater, <code>dT</code>, with the measured one, <code>dT_measured</code>.</p>
<h4>Use</h4>
<ul>
<li>The four extending models place heater and cooler as in the experiment. They give the straight runs of each leg as rows of length and height change.</li>
<li>The cooler takes out as much heat as keeps the mean temperature at the measured value, since the report does not give the state of the cooling water.</li>
<li>The loss of a bend is put at one place, not spread over the pipe: losses well below 1 Pa in one flow segment come out too large.</li>
</ul>
<h4>References</h4>
<p>BARC/2001/E/034, Bhabha Atomic Research Centre, 2001: dimensions from Table 12, measured values from Appendix 3.</p>
</html>"));
end PartialWaterLoop;
