import NormVM.DeonticCore

-- Public verified interface for the StrEG § 2 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StregS2.Export

open NormVM.DeonticCore

def clusterId : String := "streg_s2_entschaedigung_andere_strafverfolgungsmassnahmen"
def statutoryCitation : String := "StrEG § 2 Abs. 1"

/-- Verdict from the four StrEG § 2 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (schadenDurchVollzug freispruch verfahrenseinstellung ablehnungHauptverfahren : Bool) :
    StatutoryVerdict :=
  if schadenDurchVollzug then
    (if freispruch || verfahrenseinstellung || ablehnungHauptverfahren
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StregS2.Export
