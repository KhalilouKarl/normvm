import NormVM.DeonticCore

-- Public verified interface for the MarkenG § 14 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.MarkengS14.Export

open NormVM.DeonticCore

def clusterId : String := "markeng_s14_ausschliessliches_recht_inhabers_einer"
def statutoryCitation : String := "MarkenG § 14 Abs. 2"

/-- Verdict from the three § 14 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (imGeschaeftlichenVerkehr ohneZustimmung alternativeNr1BisNr3 : Bool) :
    StatutoryVerdict :=
  if imGeschaeftlichenVerkehr then
    (if ohneZustimmung && alternativeNr1BisNr3
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.MarkengS14.Export
