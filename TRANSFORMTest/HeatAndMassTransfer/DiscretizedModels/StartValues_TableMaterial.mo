within TRANSFORMTest.HeatAndMassTransfer.DiscretizedModels;
model StartValues_TableMaterial "Divided walls of a material whose energy comes from a table search start at the given temperatures"
  extends TRANSFORM.Icons.Example;
  package DM = TRANSFORM.HeatAndMassTransfer.DiscretizedModels;
  package Geo = TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models;
  import Modelica.Fluid.Types.Dynamics;
  function energy_T "Energy from a table, without a derivative"
    extends Modelica.Icons.Function;
    input SI.Temperature T;
    output SI.SpecificEnthalpy h;
  protected
    constant SI.Temperature Ts[4]={200,400,700,1500};
    constant SI.SpecificEnthalpy hs[4]={-9e4,0,1.5e5,6.3e5};
    Integer k=1;
  algorithm
    while k < 3 and T > Ts[k + 1] loop
      k := k + 1;
    end while;
    h := hs[k] + (T - Ts[k])*(hs[k + 1] - hs[k])/(Ts[k + 1] - Ts[k]);
    annotation (Inline=false);
  end energy_T;
  package Mat "500 J/(kg.K) from 400 to 700 K"
    extends TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy(mediumName="Table", T_min=200, T_max=1500);
    redeclare function extends density
    algorithm
      d := 8000;
    end density;
    redeclare function extends thermalConductivity
    algorithm
      lambda := 20;
    end thermalConductivity;
    redeclare function extends specificEnthalpy
    algorithm
      h := energy_T(state.T);
    end specificEnthalpy;
    redeclare function extends specificHeatCapacityCp
    algorithm
      cp := 500;
    end specificHeatCapacityCp;
  end Mat;
  DM.Conduction_1D wall_1D(
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Plane_1D (nX=2, length_x=0.1),
    energyDynamics=Dynamics.DynamicFreeInitial,
    exposeState_a1=false,
    exposeState_b1=false,
    Ts_start={600,500}) annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  DM.Conduction_2D wall_2D(
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Plane_2D (nX=2, nY=2, length_x=0.1, length_y=0.2),
    energyDynamics=Dynamics.DynamicFreeInitial,
    exposeState_a1=false,
    exposeState_b1=false,
    exposeState_a2=false,
    exposeState_b2=false,
    Ts_start=[620,560; 520,460]) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  DM.Conduction_3D wall_3D(
    redeclare package Material = Mat,
    redeclare model Geometry = Geo.Plane_3D (nX=2, nY=2, nZ=2, length_x=0.1, length_y=0.2, length_z=0.15),
    energyDynamics=Dynamics.DynamicFreeInitial,
    exposeState_a1=false,
    exposeState_b1=false,
    exposeState_a2=false,
    exposeState_b2=false,
    exposeState_a3=false,
    exposeState_b3=false,
    Ts_start={{{640,600},{580,540}},{{540,500},{480,440}}}) annotation (Placement(transformation(extent={{40,-10},{60,10}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={wall_1D.materials[1].T,wall_2D.materials[1, 2].T,wall_3D.materials[2, 1, 2].T})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=500, Interval=5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Insulated blocks of two, four and eight volumes that start at different temperatures (<code>DynamicFreeInitial</code>) and come to rest at the average. The energy of the material is found in a table by a
search, a function without a derivative, so a tool takes the stored energy as state instead of the temperature. The start temperatures have to hold all the same.</p>
<p>x[1] to x[3]: temperature of one volume of <code>Conduction_1D</code>, <code>Conduction_2D</code> and <code>Conduction_3D</code>.</p>
<p>Status: validated (reference: heat conduction between two halves in each direction, the sum of one exponential function per direction, by hand).</p>
</html>"));
end StartValues_TableMaterial;
