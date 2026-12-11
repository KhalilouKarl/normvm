import NormVM.DeonticCore

-- Public verified interface for the BGB § 826 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BgbS826.Export

open NormVM.DeonticCore

def clusterId : String := "bgb_s826_sittenwidrige_vorsaetzliche_schaedigung"
def statutoryCitation : String := "BGB § 826"

/-- Verdict from the three § 826 conditions, in the same order as the manifest elements. -/
def evalVerdict (contraryGoodMorals intentional damageToOther : Bool) : StatutoryVerdict :=
  if damageToOther then
    (if contraryGoodMorals && intentional
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict true true false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BgbS826.Export
