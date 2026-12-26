within TRANSFORMTest.Fluid.ClosureRelations;
model Friction_FlowFromPressure_WarmBelow "Rising pipe with warm water below and cold water above, flow from the pressure drop"
  extends Friction_FlowFromPressure(T_lower=363.15, T_upper=293.15);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test: <code>Friction_FlowFromPressure</code> with the warm water below. The flow must fall with the pressure drop without a jump.</p>
<p>x[1] to x[5]: as there.</p>
<p>Status: validated (reference: hand calculation outside Modelica with the friction factors of Colebrook and of fully
rough flow, <code>g*dz*rho</code> and properties of IAPWS-IF97; it holds outside the short curve that joins both directions).</p>
</html>"));
end Friction_FlowFromPressure_WarmBelow;
