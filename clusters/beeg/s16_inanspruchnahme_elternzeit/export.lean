import NormVM.DeonticCore

-- Public verified interface for the BEEG § 16 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BeegS16.Export

open NormVM.DeonticCore

def clusterId : String := "beeg_s16_inanspruchnahme_elternzeit"
def statutoryCitation : String := "BEEG § 16 Abs. 1 Satz 1"

/-- Verdict from the three § 16 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (requestToEmployer requestInTextform requestInTime : Bool) : StatutoryVerdict :=
  if requestToEmployer then
    (if requestInTextform && requestInTime then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BeegS16.Export
