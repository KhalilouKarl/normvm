import NormVM.DeonticCore

-- Public verified interface for the BGB § 611 Absatz 1 cluster (Dienstvertrag).
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BgbS611.Export

open NormVM.DeonticCore

def clusterId : String := "bgb_s611_vertragstypische_pflichten_beim_dienstvertrag"
def statutoryCitation : String := "BGB § 611 Absatz 1"

/-- Verdict from the three § 611 Absatz 1 conditions, in the same order as core.lean. -/
def evalVerdict (dienstvertragGeschlossen diensteZugesagt verguetungVereinbart : Bool) :
    StatutoryVerdict :=
  if dienstvertragGeschlossen then
    (if diensteZugesagt && verguetungVereinbart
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

end NormVM.Clusters.BgbS611.Export
