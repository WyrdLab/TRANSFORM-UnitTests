within TRANSFORMTest.Fluid.ClosureRelations;
model Friction_WarmBelow "Rising pipe with warm water below and cold water above, flow up and down"
  extends Friction_ColdAndWarmEnd(T_lower=363.15, T_upper=293.15, m_flow_up=0.4, m_flow_down=0.35);
  annotation (experiment(StopTime=1, Interval=0.01, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test: <code>Friction_ColdAndWarmEnd</code> with the warm water below. The static head is now smaller on the way up than on the way down. The pressure drop must
still rise with the flow everywhere, also through zero flow, or one pressure drop would have several flows.</p>
<p>x[1] to x[6]: as there.</p>
<p>Status: validated (reference: hand calculation outside Modelica with the friction factors of Swamee and Jain and of fully
rough flow, <code>g*dz*rho</code> and properties of IAPWS-IF97; it holds outside the short curve that joins both directions).</p>
</html>"));
end Friction_WarmBelow;
