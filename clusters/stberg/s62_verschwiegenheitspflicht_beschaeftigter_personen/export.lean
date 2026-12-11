import NormVM.DeonticCore

-- Public verified interface for the StBerG § 62 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StbergS62.Export

open NormVM.DeonticCore

def clusterId : String := "stberg_s62_verschwiegenheitspflicht_beschaeftigter_personen"
def statutoryCitation : String := "StBerG § 62"

/-- Verdict from the three § 62 elements, in the same order as core.lean. -/
def evalVerdict (inScopePerson angestelltePerson sameConfidentialityStandard : Bool) :
    StatutoryVerdict :=
  if inScopePerson then
    (if angestelltePerson && sameConfidentialityStandard
     then StatutoryVerdict.negated else StatutoryVerdict.holds)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StbergS62.Export
