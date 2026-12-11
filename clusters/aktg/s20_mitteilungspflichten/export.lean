import NormVM.DeonticCore

-- Public verified interface for the AktG § 20 Abs. 7 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS20.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s20_mitteilungspflichten"
def statutoryCitation : String := "AktG § 20 Abs. 7"

/-- Verdict from the three § 20 Abs. 7 elements, in the same order as core.lean. -/
def evalVerdict (heldByDisclosureSubject disclosureDutyUnfulfilled exceptionLateDisclosure : Bool) :
    StatutoryVerdict :=
  if heldByDisclosureSubject then
    (if disclosureDutyUnfulfilled && !exceptionLateDisclosure
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS20.Export
