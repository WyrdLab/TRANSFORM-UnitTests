within TRANSFORMTest.Units;
model Conversions_Prefixes "All prefixes from yocto to yotta, both directions"
  extends TRANSFORM.Icons.Example;
  import C = TRANSFORM.Units.Conversions.Functions;
  parameter SI.Time t_ref=1 "Unit of time";
  Real u=2.5 + time/t_ref "Value to convert, from 2.5 to 3.5";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=21, x={
        C.PrefixMultipliers.to_yotta(u*1e24) + 2*C.PrefixMultipliers.from_yotta(u*1e-24),
        C.PrefixMultipliers.to_zetta(u*1e21) + 2*C.PrefixMultipliers.from_zetta(u*1e-21),
        C.PrefixMultipliers.to_exa(u*1e18) + 2*C.PrefixMultipliers.from_exa(u*1e-18),
        C.PrefixMultipliers.to_peta(u*1e15) + 2*C.PrefixMultipliers.from_peta(u*1e-15),
        C.PrefixMultipliers.to_tera(u*1e12) + 2*C.PrefixMultipliers.from_tera(u*1e-12),
        C.PrefixMultipliers.to_giga(u*1e9) + 2*C.PrefixMultipliers.from_giga(u*1e-9),
        C.PrefixMultipliers.to_mega(u*1e6) + 2*C.PrefixMultipliers.from_mega(u*1e-6),
        C.PrefixMultipliers.to_kilo(u*1e3) + 2*C.PrefixMultipliers.from_kilo(u*1e-3),
        C.PrefixMultipliers.to_hecto(u*1e2) + 2*C.PrefixMultipliers.from_hecto(u*1e-2),
        C.PrefixMultipliers.to_deka(u*1e1) + 2*C.PrefixMultipliers.from_deka(u*1e-1),
        C.PrefixMultipliers.to_none(u) + 2*C.PrefixMultipliers.from_none(u),
        C.PrefixMultipliers.to_deci(u*1e-1) + 2*C.PrefixMultipliers.from_deci(u*1e1),
        C.PrefixMultipliers.to_centi(u*1e-2) + 2*C.PrefixMultipliers.from_centi(u*1e2),
        C.PrefixMultipliers.to_milli(u*1e-3) + 2*C.PrefixMultipliers.from_milli(u*1e3),
        C.PrefixMultipliers.to_micro(u*1e-6) + 2*C.PrefixMultipliers.from_micro(u*1e6),
        C.PrefixMultipliers.to_nano(u*1e-9) + 2*C.PrefixMultipliers.from_nano(u*1e9),
        C.PrefixMultipliers.to_pico(u*1e-12) + 2*C.PrefixMultipliers.from_pico(u*1e12),
        C.PrefixMultipliers.to_femto(u*1e-15) + 2*C.PrefixMultipliers.from_femto(u*1e15),
        C.PrefixMultipliers.to_atto(u*1e-18) + 2*C.PrefixMultipliers.from_atto(u*1e18),
        C.PrefixMultipliers.to_zepto(u*1e-21) + 2*C.PrefixMultipliers.from_zepto(u*1e21),
        C.PrefixMultipliers.to_yocto(u*1e-24) + 2*C.PrefixMultipliers.from_yocto(u*1e24)})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for all functions of <code>TRANSFORM.Units.Conversions.Functions.PrefixMultipliers</code>.</p>
<p>x[1] to x[21]: one prefix each, from yotta to yocto, with none in the middle. The number is scaled by the prefix before the conversion, so each function must give the number
itself; <code>to_X</code> counts once and <code>from_X</code> twice, so x is three times the number. A wrong power of ten in one function or in both cannot cancel.</p>
<p>Status: validated (reference: the definitions of the SI prefixes, by hand).</p>
</html>"));
end Conversions_Prefixes;
