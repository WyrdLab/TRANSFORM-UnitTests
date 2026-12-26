within TRANSFORMTest.HeatAndMassTransfer.HeatTransfer;
model SinglePhase_Nusselt "Nusselt numbers across tube banks, in rectangular ducts and in pipes"
  extends TRANSFORM.Icons.Example;
  import F = TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase;
  parameter SI.Time t_end=1 "Length of the run";
  parameter SI.Length D=0.016 "Tube diameter of the banks";
  SI.ReynoldsNumber Re=2000 + 6000*time/t_end "In front of the banks";
  SI.NusseltNumber Nu_aligned=F.ExternalFlow.Nu_Grimison_FlowAcrossTubeBanks(
      Re=Re,
      Pr=0.71,
      D=D,
      S_T=1.75*D,
      S_L=1.6*D,
      nRows=4,
      tubesAligned=true) "Aligned tubes, between the points of the table";
  SI.NusseltNumber Nu_diagonal=F.ExternalFlow.Nu_Grimison_FlowAcrossTubeBanks(
      Re=Re,
      Pr=5,
      D=D,
      S_T=2.5*D,
      S_L=0.9*D,
      nRows=2) "Staggered tubes, narrowest gap on the diagonal";
  SI.NusseltNumber Nu_transverse=F.ExternalFlow.Nu_Grimison_FlowAcrossTubeBanks(
      Re=Re,
      Pr=0.71,
      D=D,
      S_T=1.5*D,
      S_L=1.3*D,
      nRows=12) "Staggered tubes, narrowest gap in the row";
  Real AR=0.1 + 0.9*time/t_end "Shorter to longer side of the duct";
  SI.NusseltNumber Nu_T=F.InternalFlow.Nu_Laminar_Local_Developed_Rectangular(AR) "Duct, constant wall temperature";
  SI.NusseltNumber Nu_H=F.InternalFlow.Nu_Laminar_Local_Developed_Rectangular(AR, constantTwall=false) "Duct, constant heat flux";
  SI.NusseltNumber Nu_join=F.InternalFlow.Nu_Overall_Local_Developed_Circular(
      Re=1500 + 9300*time/t_end,
      Pr=5,
      x=0.6,
      dimension=0.02,
      roughness=3e-4,
      constantTwall=false) "Rough pipe from laminar to turbulent flow";
  SI.NusseltNumber Nu_viscosity=F.InternalFlow.Nu_SiederTate(
      Re=2e4 + 6e4*time/t_end,
      Pr=30,
      R_mu=0.5 + 2*time/t_end) "Pipe whose wall is colder, then hotter than the fluid";
  SI.NusseltNumber Nu_far=F.InternalFlow.Nu_Overall_Local_Developed_Circular(
      Re=800 + 1300*time/t_end,
      Pr=0.71,
      x=8,
      dimension=0.02) "Laminar flow far from the inlet, constant wall temperature";
  SI.NusseltNumber Nu_inlet=F.InternalFlow.Nu_Overall_Local_Developed_Circular(
      Re=11000 + 3e4*time/t_end,
      Pr=5.5,
      x=0.045,
      dimension=0.03) "Turbulent flow in a smooth pipe close to the inlet";
  SI.NusseltNumber Nu_smooth=F.InternalFlow.Nu_Turbulent_Local_Developed(
      Re=1e5 + 1e5*time/t_end,
      Pr=2,
      x=1,
      dimension=0.2) "The same, five diameters from the inlet";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=10, x={Nu_aligned,Nu_diagonal,Nu_transverse,Nu_T,Nu_H,Nu_join,Nu_viscosity,Nu_far,Nu_inlet,Nu_smooth})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for functions of <code>HeatTransfer.Functions.SinglePhase</code>.</p>
<p>x[1] to x[3]: <code>Nu_Grimison_FlowAcrossTubeBanks</code>, Reynolds number 2000 to 8000 in front of the bank: 4 rows of aligned tubes with pitches between
the points of the table, 2 rows of staggered tubes whose narrowest gap is the diagonal one, and 12 rows whose narrowest gap is that in the row. x[4], x[5]:
<code>Nu_Laminar_Local_Developed_Rectangular</code> for sides of 0.1 to 1, at constant wall temperature and at constant heat flux. x[6]:
<code>Nu_Overall_Local_Developed_Circular</code> in a rough pipe, 30 diameters from the start of heating, Reynolds number 1500 to 10800. x[7]:
<code>Nu_SiederTate</code> with a ratio of the viscosities of 0.5 to 2.5. x[8]: <code>Nu_Overall_Local_Developed_Circular</code> in laminar flow, 400 diameters from the start of heating,
at constant wall temperature. x[9], x[10]: turbulent flow in a smooth pipe near the start of heating, <code>Nu_Overall_Local_Developed_Circular</code> after 1.5 diameters
(Reynolds number 11000 to 41000) and <code>Nu_Turbulent_Local_Developed</code> after 5 diameters (1e5 to 2e5).</p>
<p>Status: validated (reference: x[4], x[5] the energy equation of the duct, solved outside Modelica; the others the published equations and tables, written
out outside Modelica).</p>
</html>"));
end SinglePhase_Nusselt;
