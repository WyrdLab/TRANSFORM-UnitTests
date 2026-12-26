within TRANSFORMTest.HeatAndMassTransfer.DiscritizedModels;
model ClassicalCylinder_LargeTube "Tube of 0.7 to 3.1 m with the default nodes, whose positions are rounded"
  extends TRANSFORM.Icons.Example;
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.ClassicalMethod.Cylinder_FD tube(
    redeclare package Material = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_8000_cp_500,
    r_inner=0.7,
    r_outer=3.1,
    length=3.66,
    nR=3,
    nZ=12,
    use_q_ppp=true,
    Tref=350,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    q_ppp_input=fill(2e6*(1 + time/50), 3, 12)) "Insulated, with the same heat source everywhere";
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.ClassicalMethod.Cylinder_FD rod(
    redeclare package Material = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_8000_cp_500,
    redeclare model SolutionMethod_FD = TRANSFORM.HeatAndMassTransfer.DiscritizedModels.ClassicalMethod.Cylindrical.SolutionMethods.AxVolCentered_2D,
    r_inner=0,
    r_outer=0.005,
    length=3.66,
    nR=3,
    nZ=24,
    zs={integer(3660*(i - 0.5)/24 + 0.5)/1000 for i in 1:24},
    use_q_ppp=true,
    Tref=350,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    q_ppp_input=fill(4e6*(1 + time/50), 3, 24)) "Insulated, 24 volumes with centers to the millimeter";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={tube.solutionMethod.Ts[2, 5],tube.solutionMethod.Q_gen_total,rod.solutionMethod.Ts[2, 5],rod.solutionMethod.T_effective,rod.solutionMethod.cp_effective,rod.solutionMethod.d_effective/8000 + rod.solutionMethod.lambda_effective/20})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=100, Interval=1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the check of the node positions in <code>ClassicalMethod.Cylinder_FD</code>: with these sizes the last of the evenly spaced positions differs from the
outer radius or the length in the last digit, and the volumes of a rod with rounded centers add up to 0.3 % more than its length. Tube and rod are insulated and heated evenly, so all of each warms up at the same rate.</p>
<p>x[1]: temperature of an inner node. x[2]: heat generated in the whole tube. x[3]: temperature of an inner node of the rod.
x[4], x[5]: average temperature and average heat capacity of the rod, which are those of each node. x[6]: average density over 8000 kg/m3 plus average conductivity over 20 W/(m.K), 2.</p>
<p>Status: validated (reference: heat source over heat capacity, by hand).</p>
</html>"));
end ClassicalCylinder_LargeTube;
