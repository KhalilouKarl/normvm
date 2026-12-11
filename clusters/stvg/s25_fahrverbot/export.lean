import NormVM.DeonticCore

-- Public verified interface for the StVG § 25 Abs. 1 Satz 1 Fahrverbot cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StvgS25.Export

open NormVM.DeonticCore

def clusterId : String := "stvg_s25_fahrverbot"
def statutoryCitation : String := "StVG § 25 Abs. 1 Satz 1"

/-- Verdict from the three § 25 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (fineImposed owUnderS24Abs1 grossOrPersistentViolation : Bool) :
    StatutoryVerdict :=
  if fineImposed then
    (if owUnderS24Abs1 && grossOrPersistentViolation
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

end NormVM.Clusters.StvgS25.Export
