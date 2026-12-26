within TRANSFORMTest.Media;
model SolubilityInMetals "Data of Sieverts' law for hydrogen in metals against published values"
  extends TRANSFORM.Icons.Example;
  package Sieverts = TRANSFORM.Media.ClosureModels.SievertsLawCoefficient.Models;
  parameter SI.Time t_unit=1 "Unit of time";
  SI.Temperature T=620 + 440*time/t_unit "Temperature";
  Sieverts.ArrheniusEquation aluminium(T=298.15, iTable={12}) "Hydrogen in aluminium at room temperature";
  Sieverts.ArrheniusEquation zirconium(T=T, iTable={18}) "Hydrogen in alpha zirconium";
  Sieverts.ArrheniusEquation copper(T=T, iTable={17}) "Hydrogen in copper";
  Sieverts.ArrheniusEquation nickel(T=T, iTable={16}) "Hydrogen in nickel";
  Sieverts.ArrheniusEquation steel(T=T, iTable={15}) "Hydrogen in austenitic stainless steel";
  Sieverts.ArrheniusEquation nickel9(T=T, iTable={9}) "Hydrogen in nickel, second source";
  TRANSFORM.Media.ClosureModels.MassDiffusionCoefficient.Models.ArrheniusEquation D_nickel(T=T, iTable={10}) "Diffusion that belongs to nickel9";
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=6, x={aluminium.kSs[1]/1e-9,zirconium.kSs[1]/1e3,copper.kSs[1]/1e-3,nickel.kSs[1]/1e-3,steel.kSs[1]/1e-3,nickel9.kSs[1]*D_nickel.D_abs[1]/1e-12})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=1, Interval=0.05, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p>Validation test for rows of data of <code>ArrheniusEquation</code> in <code>TRANSFORM.Media.ClosureModels.SievertsLawCoefficient.Models</code>, from 620 to 1060 K.</p>
<p>x[1]: aluminium at 298.15 K [1e-9 mol/(m3.Pa^0.5)]. x[2]: alpha zirconium [1e3 mol/(m3.Pa^0.5)]. x[3], x[4], x[5]: copper, nickel and austenitic stainless steel [1e-3 mol/(m3.Pa^0.5)].
x[6]: permeability of nickel, row 9 times row 10 of the diffusion coefficients [1e-12 mol/(m.s.Pa^0.5)]. All values count moles of H2.</p>
<p>Status: validated (reference: x[1] SAND2007-0458P; x[2] Kearns, J. Nucl. Mater. 22, 1967, abstract; x[3] and x[5] tables 2.1 of codes 4001 and 2101 of the Technical Reference on Hydrogen Compatibility of
Materials of Sandia National Laboratories; x[4] and x[6] Louthan et al., Acta Metall. 23, 1975, abstract).</p>
</html>"));
end SolubilityInMetals;
