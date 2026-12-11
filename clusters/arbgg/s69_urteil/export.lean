import NormVM.DeonticCore

-- Public verified interface for the ArbGG § 69 Abs. 2 (second half) cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ArbggS69.Export

open NormVM.DeonticCore

def clusterId : String := "arbgg_s69_urteil"
def statutoryCitation : String := "ArbGG § 69 Abs. 2 Satz 1 (zweiter Halbsatz)"

/-- Verdict from the three elements, in the same order as the manifest elements. -/
def evalVerdict (appellateCourtJudgment followsAppealedReasons statedInJudgment : Bool) :
    StatutoryVerdict :=
  if appellateCourtJudgment then
    (if followsAppealedReasons && statedInJudgment
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ArbggS69.Export
