import NormVM.DeonticCore

-- Public verified interface for the StGB § 63 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StgbS63.Export

open NormVM.DeonticCore

def clusterId : String := "stgb_s63_unterbringung_einem_psychiatrischen_krankenhaus"
def statutoryCitation : String := "StGB § 63 Satz 1"

/-- Verdict from the four § 63 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (unlawfulActDiminishedCapacity seriousOffencesExpected
    offencesHarmVictimsOrEconomy dangerousToPublic : Bool) : StatutoryVerdict :=
  if unlawfulActDiminishedCapacity then
    (if seriousOffencesExpected && offencesHarmVictimsOrEconomy && dangerousToPublic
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

end NormVM.Clusters.StgbS63.Export
