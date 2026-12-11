import NormVM.DeonticCore

-- Public verified interface for the VwGO § 130a Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS130a.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s130a"
def statutoryCitation : String := "VwGO § 130a"

/-- Verdict from the three § 130a Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (appealBeforeOvg unanimousMeritsView oralHearingNotRequired : Bool) : StatutoryVerdict :=
  if appealBeforeOvg then
    (if unanimousMeritsView && oralHearingNotRequired
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS130a.Export
