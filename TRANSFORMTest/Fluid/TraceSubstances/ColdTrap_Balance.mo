within TRANSFORMTest.Fluid.TraceSubstances;
model ColdTrap_Balance "Separator whose fractions follow the temperature, with a volume that collects the substances"
  extends TRANSFORM.Fluid.TraceComponents.Examples.ColdTrap_Test(unitTests(n=5, x=cat(1, trap.port_b.C_outflow*1e6, {1e6*(sum(store.mC) + sum(cooler.mC) + left)})));
  Real left(start=0, fixed=true, nominal=1e-6) "Amount that has left through the outlet";
equation
  der(left) = -trap.port_b.m_flow*sum(trap.port_b.C_outflow);
  annotation (experiment(StopTime=1200, Tolerance=1e-6, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for <code>SimpleSeparator</code> with fractions <code>eta</code> that depend on the temperature, and for the use of <code>mC_flows_sep</code> in a volume: the library example <code>ColdTrap_Test</code>.</p>
<p>x[1] to x[4]: concentration of each substance behind the trap, times 1e6: the supplied one while the gas is warmer than its trapping temperature, then the part that is not removed. x[5]: amount in the collecting volume, in
the gas of the trap and in the outflow, together, times 1e6.</p>
<p>Status: validated (reference: by hand).</p>
</html>"));
end ColdTrap_Balance;
