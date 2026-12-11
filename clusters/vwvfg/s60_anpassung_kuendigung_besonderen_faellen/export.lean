import NormVM.DeonticCore

-- Public verified interface for the VwVfG § 60 Abs. 1 Satz 1 (termination alternative) cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwvfgS60.Export

open NormVM.DeonticCore

def clusterId : String := "vwvfg_s60_anpassung_kuendigung_besonderen_faellen"
def statutoryCitation : String := "VwVfG § 60 Abs. 1 Satz 1 (Kündigungsalternative)"

/-- Verdict from the three § 60 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (circumstancesChangedMaterially holdingUnreasonable
    adjustmentImpossibleOrUnreasonable : Bool) : StatutoryVerdict :=
  if circumstancesChangedMaterially then
    (if holdingUnreasonable && adjustmentImpossibleOrUnreasonable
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

end NormVM.Clusters.VwvfgS60.Export
