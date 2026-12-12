import NormVM.DeonticCore

-- Public verified interface for the ZPO § 758a Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS758a.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s758a_richterliche_durchsuchungsanordnung_vollstreckung_unzeit"
def statutoryCitation : String := "ZPO § 758a Abs. 1"

/-- Verdict from the three § 758a Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (searchWithoutConsent judicialOrderObtained orderDelayEndangersSuccess : Bool) :
    StatutoryVerdict :=
  if searchWithoutConsent then
    (if judicialOrderObtained || orderDelayEndangersSuccess
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS758a.Export
