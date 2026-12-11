import NormVM.DeonticCore

-- Public verified interface for the PBefG § 15 Abs. 1 cluster (Entscheidungsfrist und Genehmigungsfiktion).
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.PbefgS15.Export

open NormVM.DeonticCore

def clusterId : String := "pbefg_s15_erteilung_versagung_genehmigung"
def statutoryCitation : String := "PBefG § 15 Abs. 1 Satz 2 bis 5"

/-- Verdict from the three PBefG § 15 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (antragEingegangen entscheidungsfristAbgelaufen nichtInnerhalbFristVersagt : Bool) :
    StatutoryVerdict :=
  if antragEingegangen then
    (if entscheidungsfristAbgelaufen && nichtInnerhalbFristVersagt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.PbefgS15.Export
