import NormVM.DeonticCore

-- Public verified interface for the AktG § 182 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS182.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s182_voraussetzungen"
def statutoryCitation : String := "AktG § 182 Abs. 1"

/-- Verdict from the five § 182 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (capitalIncreaseAgainstContributions threeQuarterMajorityRepresented
    executedByNewShares noParValueShares shareCountProportional : Bool) : StatutoryVerdict :=
  if capitalIncreaseAgainstContributions then
    (if threeQuarterMajorityRepresented && executedByNewShares
        && (!noParValueShares || shareCountProportional)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS182.Export
