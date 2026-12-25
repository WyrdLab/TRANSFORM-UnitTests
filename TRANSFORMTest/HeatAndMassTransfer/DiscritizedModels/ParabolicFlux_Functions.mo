within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model ParabolicFlux_Functions "Parts of ParabolicFlux: moments, weights and matrix of a line of volumes, and its change with the geometry"
  extends TRANSFORM.Icons.Example;
  package DM = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses;
  import F = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Functions;
  import Modelica.Constants.pi;
  parameter SI.Time t_end=1 "Length of the run";
  // One layer of a ball
  SI.Length r_i=0.02 + 0.06*time/t_end "Inner radius";
  Real J[4]=F.fluxMoments(
      A_a=4*pi*r_i^2,
      A_b=4*pi*0.1^2,
      V=4/3*pi*(0.1^3 - r_i^3),
      dlength=0.1 - r_i);
  // Solid ball in four layers
  parameter SI.Length rb[5]={0,0.2,0.5,0.6,1} "Radii of the faces";
  parameter SI.Area Ab[5]={4*pi*rb[i]^2 for i in 1:5};
  parameter SI.Volume Vb[4]={4/3*pi*(rb[i + 1]^3 - rb[i]^3) for i in 1:4};
  parameter Real Jb[4, 4]={F.fluxMoments(
      Ab[i],
      Ab[i + 1],
      Vb[i],
      rb[i + 1] - rb[i]) for i in 1:4};
  parameter Real w[5]=F.parabolicFluxWeights(
      {4/3*pi*(rb[i]^3 - rb[1]^3) for i in 1:5},
      Jb,
      3,
      false,
      false,
      false,
      true,
      false) "Weights of the step across face 3";
  // Tube in four layers with the first state at its inner face
  parameter SI.Length rt[5]={1,1.5,2.5,3,3.2} "Radii of the faces";
  parameter Real G[4, 4]=F.parabolicFluxMatrix(
      {2*pi*rt[i] for i in 1:5},
      {pi*(rt[i + 1]^2 - rt[i]^2) for i in 1:4},
      {rt[i + 1] - rt[i] for i in 1:4},
      true,
      false,
      false);
  Real Q[4]=G*{3,5*(1 + time/t_end),-2,1} "Flow rates for given steps";
  // Tube whose layers get thicker, no state at a face
  SI.Length rl[4]={1,1.5 + 0.5*time/t_end,2.5 + time/t_end,3 + 2*time/t_end} "Radii of the faces";
  DM.ParabolicFluxLine line(
    n=3,
    exposeState_a=false,
    exposeState_b=false,
    closedDim=false,
    faceAreas={2*pi*rl[i] for i in 1:4},
    Vs={pi*(rl[i + 1]^2 - rl[i]^2) for i in 1:3},
    dlengths={rl[i + 1] - rl[i] for i in 1:3});
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={J[1],J[4],w[2],w[3],w[4],Q[1],Q[3],line.scale[1],line.G0[2, 2]*line.scale[2]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.02, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>fluxMoments</code>, <code>parabolicFluxWeights</code> and <code>parabolicFluxMatrix</code> and for <code>ParabolicFluxLine</code>, the parts of
<code>ParabolicFlux</code> and <code>ParabolicFluxMass</code>.</p>
<p>x[1], x[2]: first and fourth moment of a layer of a ball with a growing inner radius. x[3] to x[5]: weights of the heat flow rates at faces 2 to 4 for the step across
face 3 of a solid ball in four layers of unequal thickness. x[6], x[7]: heat flow rates across faces 2 and 4 of a tube in four layers for given steps of the temperature,
with the first state at the inner face. x[8], x[9]: a tube whose three layers get thicker: change of the first step, and conductance of the second.
<code>ParabolicFluxLine</code> does not integrate again then, it scales the values of the start with the resistance of each step. This is an approximation: at the end x[9] is 2.9 % above
the integrals for the grown tube.</p>
<p>Status: validated (reference: the integrals over radius of the heat flow, a parabola in the volume through the flow rates at three faces, by numerical
integration outside Modelica, for x[1] to x[7] and for x[9] at the start; as the tube grows, x[8] and x[9] only repeat the scaling rule of the model).</p>
</html>"));
end ParabolicFlux_Functions;
