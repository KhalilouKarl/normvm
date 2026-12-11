import NormVM.DeonticCore

-- Public verified interface for the EStG § 34b Abs. 4 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS34b.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s34b_abs4"
def statutoryCitation : String := "EStG § 34b Abs. 4"

/-- Verdict from the four § 34b Abs. 4 elements (trigger first), in the same order as core.lean. -/
def evalVerdict (extraordinaryIncomeClaimed quantityProvenSeparately calamityDamagePresent
    calamityDamageReportedAndQuantified : Bool) : StatutoryVerdict :=
  if extraordinaryIncomeClaimed then
    (if quantityProvenSeparately && (!calamityDamagePresent || calamityDamageReportedAndQuantified)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS34b.Export
