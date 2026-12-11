import NormVM.DeonticCore

-- Public verified interface for the IfSG § 4 Abs. 3 Satz 4 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.IfsgS4.Export

open NormVM.DeonticCore

def clusterId : String := "ifsg_s4_aufgaben_robert_koch_institutes"
def statutoryCitation : String := "IfSG § 4 Abs. 3 Satz 4"

/-- Verdict from the three § 4 Abs. 3 Satz 4 elements, in the same order as core.lean. -/
def evalVerdict (processingForListedPurpose necessaryForPurpose withinTasksOfSentences1To3 : Bool) :
    StatutoryVerdict :=
  if processingForListedPurpose then
    (if necessaryForPurpose && withinTasksOfSentences1To3
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.IfsgS4.Export
