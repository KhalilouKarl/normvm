import NormVM.DeonticCore

-- Public verified interface for the ZPO § 290 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS290.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s290_widerruf_gestaendnisses"
def statutoryCitation : String := "ZPO § 290"

/-- Verdict from the three ZPO § 290 elements, in the same order as core.lean. -/
def evalVerdict (widerrufErklaert unwahrheitBewiesen irrtumBewiesen : Bool) : StatutoryVerdict :=
  if widerrufErklaert then
    (if unwahrheitBewiesen && irrtumBewiesen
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

end NormVM.Clusters.ZpoS290.Export
