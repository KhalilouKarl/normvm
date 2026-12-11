import NormVM.DeonticCore

-- Public verified interface for the VwVfG § 48 Abs. 4 Satz 1 and 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwvfgS48.Export

open NormVM.DeonticCore

def clusterId : String := "vwvfg_s48_ruecknahme_eines_rechtswidrigen_verwaltungsaktes"
def statutoryCitation : String := "VwVfG § 48 Abs. 4 Satz 1 und 2"

/-- Verdict from the three § 48(4) elements, in the same order as the manifest. -/
def evalVerdict (knowledgeOfWithdrawalFacts withinOneYearOfKnowledge obtainedByFraudThreatOrBribery : Bool) :
    StatutoryVerdict :=
  if knowledgeOfWithdrawalFacts then
    (if withinOneYearOfKnowledge || obtainedByFraudThreatOrBribery
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwvfgS48.Export
