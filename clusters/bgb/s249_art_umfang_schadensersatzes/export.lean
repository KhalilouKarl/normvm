import NormVM.DeonticCore

-- Public verified interface for the BGB § 249 Abs. 2 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BgbS249.Export

open NormVM.DeonticCore

def clusterId : String := "bgb_s249_art_umfang_schadensersatzes"
def statutoryCitation : String := "BGB § 249 Abs. 2 Satz 1"

/-- Verdict from the two § 249 Abs. 2 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (damagesOwed injuryOrPropertyDamage : Bool) : StatutoryVerdict :=
  if damagesOwed then
    (if injuryOrPropertyDamage then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BgbS249.Export
