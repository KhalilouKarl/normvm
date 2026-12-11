import NormVM.DeonticCore

-- Public verified interface for the EStG § 4c Abs. 1 Satz 1 and Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS4c.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s4c_zuwendungen_an_pensionskassen"
def statutoryCitation : String := "EStG § 4c Abs. 1 Satz 1, Abs. 2"

/-- Verdict from the three § 4c elements, in the same order as core.lean. -/
def evalVerdict (contributionToPensionskasse contributionQualifyingBasis benefitsNotBusinessMotivated : Bool) :
    StatutoryVerdict :=
  if contributionToPensionskasse then
    (if contributionQualifyingBasis && !benefitsNotBusinessMotivated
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

end NormVM.Clusters.EstgS4c.Export
