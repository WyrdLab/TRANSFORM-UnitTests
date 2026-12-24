within TRANSFORMTest.HeatExchangers;
model BaffledShell_FlowModel
  "Flow model of the baffled shell alone: a salt that rises and cools along the shell, in both flow directions"
  extends TRANSFORM.Icons.Example;
  package Medium = TRANSFORM.Media.Fluids.FLiBe.LinearFLiBe_pT;
  parameter TRANSFORM.Fluid.ClosureRelations.Geometry.Records.BaffledShell shell(D_i=0.597, D_l=0.59, H=0.1345, nBaffles=8, S=0.25, S_E_a=0.315, d_o=0.025, d_B=0.026,
    s1=0.032, s2=0.0277, n_T=258, n_W=82, DB=0.56, e1=0.029, nes=16, n_MR=11, n_MRE=15.5, n_RW=4.5, d_N_a=0.21, d_N_b=0.17);
  parameter SI.Temperature Ts[3]={900,850,800} "Temperatures of the salt";
  parameter SI.Temperature Ts_wall[3]={860,800,740} "Temperatures of the wall";
  SI.Pressure ps[3](each start=3e5) "Pressures, the first one given";
  TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.BaffledShell_BellDelaware flowModel(
    redeclare package Medium = Medium,
    shell=shell,
    nFM=2,
    momentumDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    from_dp=false,
    dps_start={1e3,1e3},
    m_flows_start={60,60},
    states=Medium.setState_pTX(ps, Ts),
    vs=zeros(3),
    Ts_wall=Ts_wall,
    dimensions=fill(0.025, 3),
    crossAreas=fill(0.15, 3),
    perimeters=fill(20, 3),
    dlengths={1.5,0.88},
    roughnesses=zeros(3),
    dheights={1.2,0.5}) annotation (Placement(transformation(extent={{-20,-20},{20,20}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=5, x={flowModel.dps_f[1],flowModel.dps_f[2],flowModel.dps_g[1],flowModel.dps_g[2],ps[3]})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  ps[1] = 3e5;
  flowModel.m_flows = fill(60*Modelica.Math.cos(Modelica.Constants.pi*time), 2);
  annotation (experiment(StopTime=1, Interval=0.005, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for the flow model of the baffled shell with a fluid whose density and viscosity change along the shell. The salt FLiBe flows
through two segments of unequal length and height, from 60 kg/s forward to 60 kg/s in reverse; it cools from 900 K to 800 K, and the wall is 40 to 60 K colder.</p>
<p>x[1], x[2]: friction loss of the two segments, with the properties of the side the flow comes from and the viscosity at its wall. x[3], x[4]: their
static head. x[5]: pressure at the end of the shell.</p>
<p>Status: validated (reference: own calculation of the published equations outside Modelica).</p>
</html>"));
end BaffledShell_FlowModel;
