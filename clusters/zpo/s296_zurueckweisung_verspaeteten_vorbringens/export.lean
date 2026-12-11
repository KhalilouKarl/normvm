import NormVM.DeonticCore

-- Public verified interface for the ZPO § 296 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS296.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s296_zurueckweisung_verspaeteten_vorbringens"
def statutoryCitation : String := "ZPO § 296 Abs. 2"

/-- Verdict from the three § 296 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (lateUnder282 delaysProceedings grossNegligence : Bool) : StatutoryVerdict :=
  if lateUnder282 then
    (if delaysProceedings && grossNegligence
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS296.Export
