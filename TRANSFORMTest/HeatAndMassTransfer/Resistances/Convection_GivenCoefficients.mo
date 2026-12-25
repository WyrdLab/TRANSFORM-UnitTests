within TRANSFORMTest.HeatAndMassTransfer.Resistances;
model Convection_GivenCoefficients "Convection of heat and substances with given or infinite coefficients, joined and closed ports"
  extends TRANSFORM.Icons.Example;
  package BC = TRANSFORM.HeatAndMassTransfer.BoundaryConditions;
  package Res = TRANSFORM.HeatAndMassTransfer.Resistances;
  parameter SI.Time t_end=1 "Length of the run";
  Real f=1 + time/t_end "Rises from 1 to 2";
  // Two substances from a surface into a fluid, in opposite directions
  BC.Mass.Concentration surface(nC=2, use_port=true, C_ext={6*f,2});
  BC.Mass.Concentration fluid(nC=2, C={1,5});
  Res.Mass.Convection film(nC=2, surfaceArea=0.3, alphaM={1e-3,4e-4*f});
  // The same surface behind which nothing leaves: no concentration is lost on the way
  Res.Mass.Convection blind[2](each nC=2, each surfaceArea=0.3, each alphaM={1e-3,4e-4});
  BC.Mass.AdiabaticMass_multi closed(nPorts=2, nC=2);
  // Coefficients of two segments and two substances
  Res.Mass.ConvectionMedia segments(
    n=2,
    nC=2,
    Ts_wall={300,300},
    m_flows={0.01,0.02},
    dimensions={0.02,0.05},
    dlengths={2,3},
    redeclare model MassTransferCoeff = TRANSFORM.HeatAndMassTransfer.ClosureRelations.MassTransfer.Models.AlphasM (
      alphasM0={{0.01,0.02},{0.03,0.04*f}}, Ds_ab={{1e-5,2e-5},{3e-5,4e-5}}));
  // Three heat sources behind resistances, joined into one port
  BC.Heat.Collector collector(n=3);
  BC.Heat.Temperature sources[3](each use_port=true, T_ext={400*f,350,500});
  Res.Heat.Specified_Resistance R_source[3](R_val={0.5,0.25,2});
  Res.Heat.Specified_Resistance R_sink(R_val=0.1);
  BC.Heat.Temperature sink(T=300);
  // The default heat transfer model: wall at the fluid temperature
  Res.Heat.ConvectionMedia_singleNode ideal(dimension=0.02, v=1);
  Res.Heat.Specified_Resistance R_wall(R_val=0.2);
  BC.Heat.Temperature hot(T=400);
  BC.Heat.Temperature bulk(use_port=true, T_ext=300*f^0.25);
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=9, x={film.port_a.n_flow[1]*1e3,film.port_b.n_flow[2]*1e3,closed.port[2].C[1],segments.port_a[2].n_flow[2],
        segments.massTransferCoeff.Shs[2, 2],collector.port_b.T,collector.port_b.Q_flow,ideal.port_a.T,ideal.port_b.Q_flow})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(surface.port, film.port_a);
  connect(film.port_b, fluid.port);
  for i in 1:2 loop
    connect(surface.port, blind[i].port_a);
    connect(surface.port, segments.port_a[i]);
    connect(segments.port_b[i], fluid.port);
  end for;
  connect(blind.port_b, closed.port);
  connect(sources.port, R_source.port_a);
  connect(R_source.port_b, collector.port_a);
  connect(collector.port_b, R_sink.port_a);
  connect(R_sink.port_b, sink.port);
  connect(hot.port, R_wall.port_a);
  connect(R_wall.port_b, ideal.port_a);
  connect(ideal.port_b, bulk.port);
  annotation (experiment(StopTime=1, Interval=0.02, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>Resistances.Mass.Convection</code>, <code>MassTransfer.Models.AlphasM</code>, <code>HeatTransfer.Models.Ideal</code>, and the boundaries
<code>Mass.AdiabaticMass_multi</code> and <code>Heat.Collector</code>.</p>
<p>x[1], x[2]: molar flow rates of two substances through a film, in mmol/s; the first leaves the surface, the second leaves the fluid. x[3]: concentration at a closed port behind a
resistance, that of the surface. x[4], x[5]: molar flow rate and Sherwood number of the second substance in the second of two segments. x[6], x[7]: temperature and heat flow rate
where three heat sources join. x[8], x[9]: temperature and heat flow rate of a wall without resistance to the fluid.</p>
<p>Status: validated (reference: the resistances, by hand).</p>
</html>"));
end Convection_GivenCoefficients;
