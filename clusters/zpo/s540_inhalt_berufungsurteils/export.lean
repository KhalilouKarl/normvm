import NormVM.DeonticCore

-- Public verified interface for the ZPO § 540 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS540.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s540_inhalt_berufungsurteils"
def statutoryCitation : String := "ZPO § 540 Abs. 1 Satz 1"

/-- Verdict from the three § 540 elements, in the same order as core.lean. -/
def evalVerdict (isBerufungsurteil bezugnahmeFeststellungen kurzeBegruendung : Bool) :
    StatutoryVerdict :=
  if isBerufungsurteil then
    (if bezugnahmeFeststellungen && kurzeBegruendung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS540.Export
