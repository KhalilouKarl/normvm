import NormVM.DeonticCore

-- Public verified interface for the SGB 10 § 27 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.Sgb10S27.Export

open NormVM.DeonticCore

def clusterId : String := "sgb_10_s27_wiedereinsetzung_den_vorigen_stand"
def statutoryCitation : String := "SGB 10 § 27 Abs. 1 Satz 1"

/-- Verdict from the three § 27 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (preventedFromDeadline withoutFault onApplication : Bool) : StatutoryVerdict :=
  if preventedFromDeadline then
    (if withoutFault && onApplication then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.Sgb10S27.Export
