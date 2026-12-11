import NormVM.DeonticCore

-- Public verified interface for the BetrVG § 103 Abs. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BetrvgS103.Export

open NormVM.DeonticCore

def clusterId : String := "betrvg_s103_ausserordentliche_kuendigung_versetzung_besonderen"
def statutoryCitation : String := "BetrVG § 103 Abs. 3"

/-- Verdict from the four § 103 Abs. 3 elements, in the same order as core.lean. -/
def evalVerdict (versetzung protectedPerson verlustAmtOderWaehlbarkeit einverstanden : Bool) :
    StatutoryVerdict :=
  if versetzung then
    (if protectedPerson && verlustAmtOderWaehlbarkeit && !einverstanden
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BetrvgS103.Export
