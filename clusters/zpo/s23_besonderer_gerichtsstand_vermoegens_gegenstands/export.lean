import NormVM.DeonticCore

-- Public verified interface for the ZPO § 23 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS23.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s23_besonderer_gerichtsstand_vermoegens_gegenstands"
def statutoryCitation : String := "ZPO § 23"

/-- Verdict from the three § 23 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (vermoegensrechtlicherAnspruch keinInlaendischerWohnsitz
    vermoegenOderGegenstandImBezirk : Bool) : StatutoryVerdict :=
  if vermoegensrechtlicherAnspruch then
    (if keinInlaendischerWohnsitz && vermoegenOderGegenstandImBezirk
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS23.Export
