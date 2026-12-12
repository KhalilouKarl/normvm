import NormVM.DeonticCore

-- Public verified interface for the ZPO § 323 Abs. 1 Satz 1–2 and Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS323.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s323_abaenderung_urteilen"
def statutoryCitation : String := "ZPO § 323 Abs. 1 Satz 1–2 und Abs. 2"

/-- Verdict from the four § 323 elements, in the same order as the manifest. -/
def evalVerdict (judgmentRecurringObligation materialChangePleaded groundsAfterHearingClose
    groundsNotAssertableByObjection : Bool) : StatutoryVerdict :=
  if judgmentRecurringObligation then
    (if materialChangePleaded && groundsAfterHearingClose && groundsNotAssertableByObjection
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS323.Export
