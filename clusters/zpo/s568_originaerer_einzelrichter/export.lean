import NormVM.DeonticCore

-- Public verified interface for the ZPO § 568 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS568.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s568_originaerer_einzelrichter"
def statutoryCitation : String := "ZPO § 568"

/-- Verdict from the three § 568 elements, in the same order as the manifest. -/
def evalVerdict (singleJudgeAppeal besondereSchwierigkeiten grundsaetzlicheBedeutung : Bool) :
    StatutoryVerdict :=
  if singleJudgeAppeal then
    (if besondereSchwierigkeiten || grundsaetzlicheBedeutung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS568.Export
