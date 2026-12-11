import NormVM.DeonticCore

-- UmwRG § 6 Abs. 1 Satz 2 und Satz 4: Zulassung verspäteten Vorbringens.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.
-- Self-contained restatement of core.lean.

namespace NormVM.Clusters.UmwrgS6.Export

open NormVM.DeonticCore

def clusterId : String := "umwrg_s6_fristen_fristversaeumnis"
def statutoryCitation : String := "UmwRG § 6 Abs. 1 Satz 2 und Satz 4"

/-- Verdict from the three elements, in the same order as core.lean and manifest.json. -/
def evalVerdict (submittedAfterDeadline delaySufficientlyExcused factFindingLowEffort : Bool) :
    StatutoryVerdict :=
  if submittedAfterDeadline then
    (if delaySufficientlyExcused || factFindingLowEffort
     then StatutoryVerdict.negated else StatutoryVerdict.holds)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.UmwrgS6.Export
