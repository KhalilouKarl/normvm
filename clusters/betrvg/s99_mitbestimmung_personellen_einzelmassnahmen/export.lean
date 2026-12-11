import NormVM.DeonticCore

-- Public verified interface for the BetrVG § 99 Abs. 3 Satz 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BetrvgS99.Export

open NormVM.DeonticCore

def clusterId : String := "betrvg_s99_mitbestimmung_personellen_einzelmassnahmen"
def statutoryCitation : String := "BetrVG § 99 Abs. 3 Satz 2"

/-- Verdict from the two § 99 Abs. 3 elements, in the same order as core.lean. -/
def evalVerdict (unterrichtungErfolgt verweigerungSchriftlichInFrist : Bool) : StatutoryVerdict :=
  if unterrichtungErfolgt then
    (if verweigerungSchriftlichInFrist then StatutoryVerdict.negated else StatutoryVerdict.holds)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BetrvgS99.Export
