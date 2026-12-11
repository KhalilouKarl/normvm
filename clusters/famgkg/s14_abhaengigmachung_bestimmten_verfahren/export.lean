import NormVM.DeonticCore

-- Public verified interface for the FamGKG § 14 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamgkgS14.Export

open NormVM.DeonticCore

def clusterId : String := "famgkg_s14_abhaengigmachung_bestimmten_verfahren"
def statutoryCitation : String := "FamGKG § 14 Abs. 1 Satz 1"

/-- Verdict from the three FamGKG § 14 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (ehesacheOderFamilienstreitsache ausnahmeNachAbsatz2 gebuehrNochNichtGezahlt : Bool) :
    StatutoryVerdict :=
  if ehesacheOderFamilienstreitsache then
    (if !ausnahmeNachAbsatz2 && gebuehrNochNichtGezahlt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamgkgS14.Export
