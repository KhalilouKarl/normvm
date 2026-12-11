import NormVM.DeonticCore

-- Public verified interface for the StBerG § 43 Abs. 2 Satz 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StbergS43.Export

open NormVM.DeonticCore

def clusterId : String := "stberg_s43_berufsbezeichnung"
def statutoryCitation : String := "StBerG § 43 Abs. 2 Satz 2"

/-- Verdict from the three § 43 Abs. 2 Satz 2 elements, in the same order as core.lean. -/
def evalVerdict (professionalDealings otherAddition formerCivilServantReference : Bool) :
    StatutoryVerdict :=
  if professionalDealings then
    (if otherAddition || formerCivilServantReference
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

end NormVM.Clusters.StbergS43.Export
