import NormVM.DeonticCore

-- Public verified interface for the ArbGG § 97 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ArbggS97.Export

open NormVM.DeonticCore

def clusterId : String := "arbgg_s97_entscheidung_ueber_tariffaehigkeit_oder"
def statutoryCitation : String := "ArbGG § 97 Abs. 1"

/-- Verdict from the four § 97 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (case2a1Nr4 applicantEligible applicantCompetent onApplication : Bool) :
    StatutoryVerdict :=
  if case2a1Nr4 then
    (if applicantEligible && applicantCompetent && onApplication
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ArbggS97.Export
